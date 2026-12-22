import 'hand_signature.dart';
import 'sscc.dart';
import 'wms_task_model.dart';

const _eps = 0.000001;

/// Builders of the wire shape of a task result: used by the runners of the
/// app and by the live end-to-end test, so both send exactly the same JSON.
abstract final class TaskResults {
  /// One line of a quality result (contract §4, §11.4). OM keeps ONE
  /// `qcStatus` per ASN line, so it follows from the quantities: nothing
  /// accepted (and something counted) = `failed`, otherwise `passed`; a
  /// partly rejected line stays `passed` (the accepted pieces are booked, the
  /// rejected ones are only recorded with the reason).
  static Map<String, dynamic> qualityLine({
    required String key,
    required double counted,
    double rejected = 0,
    String? rejectionReason,
  }) {
    final accepted = counted - rejected;
    final failed = counted > _eps && accepted <= _eps;
    final reason = rejectionReason?.trim();
    return {
      'key': key,
      'countedQty': counted,
      'acceptedQty': accepted,
      'rejectedQty': rejected,
      'qcStatus': failed ? 'failed' : 'passed',
      if (rejected > _eps && reason != null && reason.isNotEmpty)
        'rejectionReason': reason,
    };
  }
}

/// Business rules of the universal tasks (contract §4, §6, §7), as pure
/// functions of the task `payload` (the plan) and the `result` the operator
/// sends. Shared by the app (checks before queueing `complete`, prediction of
/// "needs approval") and by `FakeWmsServer` (the executable specification of
/// the backend).
abstract final class TaskRules {
  /// Hard validation: a `complete` with any issue is refused
  /// (`VALIDATION_ERROR`). Empty list = acceptable.
  static List<TaskIssue> validateResult(
    String taskType,
    Map<String, dynamic> payload,
    Map<String, dynamic> result,
  ) {
    final plan = TaskPlan(taskType, payload);
    final issues = <TaskIssue>[];
    switch (taskType) {
      case TaskType.receiving:
        _receiving(plan, result, issues);
      case TaskType.quality:
        _quality(plan, result, issues);
      case TaskType.picking:
        _picking(plan, result, issues);
      case TaskType.packing:
        _packing(plan, result, issues);
      case TaskType.dispatch:
        _dispatch(plan, result, issues);
      case TaskType.transfer:
        _transfer(plan, result, issues);
      default:
        issues.add(
          TaskIssue('unsupported_task_type', 'Nieobsługiwany typ zadania.'),
        );
    }
    return issues;
  }

  /// The reason the supervisor has to approve the finished task, or `null`
  /// when it can be completed straight away. Assumes a valid result.
  static String? approvalReason(
    String taskType,
    Map<String, dynamic> payload,
    Map<String, dynamic> result,
  ) {
    final plan = TaskPlan(taskType, payload);
    switch (taskType) {
      case TaskType.receiving:
        final remarks = _maps(result['remarks']);
        if (remarks.any((r) => r['code'] == RemarkCode.damage)) {
          return ApprovalReason.damage;
        }
        if (_map(result['transport'])?['sealIntact'] == false) {
          return ApprovalReason.sealBroken;
        }
        final driver = _signature(result, SignatureRole.driver);
        if (driver != null && driver['refused'] == true) {
          return ApprovalReason.driverRefused;
        }
        return null;
      case TaskType.quality:
        final byKey = {
          for (final l in _maps(result['lines'])) '${l['key']}': l,
        };
        for (final line in plan.lines) {
          final r = byKey[line.key];
          if (r == null) continue;
          if (_n(r['countedQty']) != line.quantity ||
              r['qcStatus'] == 'failed' ||
              _n(r['rejectedQty']) > _eps) {
            return ApprovalReason.discrepancy;
          }
        }
        if (_maps(result['extras']).isNotEmpty) {
          return ApprovalReason.discrepancy;
        }
        return null;
      case TaskType.picking:
        final byKey = {
          for (final l in _maps(result['lines'])) '${l['key']}': l,
        };
        for (final line in plan.lines) {
          final picked = _n(byKey[line.key]?['pickedQty']);
          if (picked < line.quantity - _eps) return ApprovalReason.shortPick;
        }
        return null;
      case TaskType.packing:
        final packed = packedByKey(result['packages']);
        for (final line in plan.lines) {
          if (((packed[line.key] ?? 0) - line.quantity).abs() > _eps) {
            return ApprovalReason.packMismatch;
          }
        }
        return null;
      case TaskType.dispatch:
        final missing = _list(result['missing']);
        if (missing.isNotEmpty) return ApprovalReason.partialShipment;
        // Same name as in receiving (decision of the backend): a refusal of
        // the driver is `driver_refused`; `unsigned` is a missing driver
        // signature or documents not handed over.
        final driver = _signature(result, SignatureRole.driver);
        if (driver != null && driver['refused'] == true) {
          return ApprovalReason.driverRefused;
        }
        final docs = _map(result['checklist'])?['documentsHanded'] == true;
        if ((driver == null && plan.requireDriverSignature) || !docs) {
          return ApprovalReason.unsigned;
        }
        return null;
      case TaskType.transfer:
        return plan.requireApproval ? ApprovalReason.restrictedZone : null;
    }
    return null;
  }

  /// Total packed quantity per plan line key over all `packages`.
  static Map<String, double> packedByKey(Object? packages) {
    final totals = <String, double>{};
    for (final p in _maps(packages)) {
      for (final c in _maps(p['contents'])) {
        final key = '${c['key']}';
        totals[key] = (totals[key] ?? 0) + _n(c['quantity']);
      }
    }
    return totals;
  }

  // ----------------------------------------------------------- receiving --

  static void _receiving(
    TaskPlan plan,
    Map<String, dynamic> result,
    List<TaskIssue> issues,
  ) {
    final transport = _map(result['transport']);
    if (transport == null) {
      issues.add(
        const TaskIssue('transport_required', 'Uzupełnij dane transportu.'),
      );
    } else {
      _requireText(
        transport,
        'driverName',
        'Podaj imię i nazwisko kierowcy.',
        issues,
      );
      _requireText(
        transport,
        'vehiclePlate',
        'Podaj numer rejestracyjny pojazdu.',
        issues,
      );
      _requireText(
        transport,
        'documentNumber',
        'Podaj numer dokumentu (CMR/WZ).',
        issues,
      );
      if (transport['sealIntact'] is! bool) {
        issues.add(
          const TaskIssue(
            'seal_state_required',
            'Zaznacz, czy plomba jest nienaruszona.',
          ),
        );
      }
    }
    final pallets = result['palletsCount'];
    if (pallets != null && (pallets is! int || pallets < 0)) {
      issues.add(
        const TaskIssue(
          'pallets_count_invalid',
          'Liczba palet musi być liczbą całkowitą nieujemną.',
        ),
      );
    }
    for (final r in _maps(result['remarks'])) {
      if (!RemarkCode.all.contains(r['code'])) {
        issues.add(
          const TaskIssue('remark_code_invalid', 'Nieznany rodzaj uwagi.'),
        );
      } else if (_text(r['text']).isEmpty) {
        issues.add(
          const TaskIssue('remark_text_required', 'Opisz uwagę do dostawy.'),
        );
      }
    }
    _signatures(result, issues);
    final receiver = _signature(result, SignatureRole.receiver);
    if (receiver == null || receiver['refused'] == true) {
      issues.add(
        const TaskIssue(
          'receiver_signature_required',
          'Brak podpisu odbiorcy.',
        ),
      );
    }
    if (plan.requireDriverSignature &&
        _signature(result, SignatureRole.driver) == null) {
      issues.add(
        const TaskIssue(
          'driver_signature_required',
          'Brak podpisu kierowcy (albo odmowy z powodem).',
        ),
      );
    }
  }

  // ------------------------------------------------------------- quality --

  static void _quality(
    TaskPlan plan,
    Map<String, dynamic> result,
    List<TaskIssue> issues,
  ) {
    final lines = _maps(result['lines']);
    final byKey = <String, Map<String, dynamic>>{};
    for (final l in lines) {
      final key = '${l['key']}';
      if (plan.lineByKey(key) == null) {
        issues.add(
          TaskIssue('unknown_line', 'Pozycja „$key” nie należy do awizo.'),
        );
      } else if (byKey.containsKey(key)) {
        issues.add(
          TaskIssue('duplicate_line', 'Pozycja „$key” podana dwa razy.'),
        );
      }
      byKey[key] = l;
    }
    for (final line in plan.lines) {
      final r = byKey[line.key];
      final label = line.sku ?? line.key;
      if (r == null) {
        issues.add(
          TaskIssue('line_missing', 'Brak wyniku kontroli dla pozycji $label.'),
        );
        continue;
      }
      final counted = _n(r['countedQty']);
      final accepted = _n(r['acceptedQty']);
      final rejected = _n(r['rejectedQty']);
      if (r['countedQty'] is! num ||
          counted < 0 ||
          accepted < 0 ||
          rejected < 0) {
        issues.add(
          TaskIssue(
            'quantity_invalid',
            'Nieprawidłowa ilość w pozycji $label.',
          ),
        );
        continue;
      }
      if ((accepted + rejected - counted).abs() > _eps) {
        issues.add(
          TaskIssue(
            'quantity_split_invalid',
            'Przyjęte + odrzucone musi dawać policzoną ilość ($label).',
          ),
        );
      }
      final qc = r['qcStatus'];
      if (qc != 'passed' && qc != 'failed') {
        issues.add(
          TaskIssue('qc_status_required', 'Oceń jakość pozycji $label.'),
        );
      } else if (qc == 'failed') {
        // OM keeps one status per line: a failed line accepts nothing.
        if (rejected <= _eps) {
          issues.add(
            TaskIssue(
              'rejected_quantity_required',
              'Pozycja $label oceniona jako odrzucona, ale bez ilości odrzuconej.',
            ),
          );
        } else if (accepted > _eps) {
          issues.add(
            TaskIssue(
              'qc_status_mismatch',
              'Pozycja $label ma przyjęte sztuki, więc nie może być odrzucona w całości.',
            ),
          );
        }
      }
      if (rejected > _eps && _text(r['rejectionReason']).isEmpty) {
        issues.add(
          TaskIssue(
            'rejection_reason_required',
            'Podaj powód odrzucenia ($label).',
          ),
        );
      }
    }
    for (final e in _maps(result['extras'])) {
      if (_n(e['quantity']) <= 0) {
        issues.add(
          const TaskIssue(
            'extra_quantity_invalid',
            'Pozycja spoza awizo wymaga ilości większej od zera.',
          ),
        );
      }
      if (_text(e['variantId']).isEmpty && _text(e['barcode']).isEmpty) {
        issues.add(
          const TaskIssue(
            'extra_item_required',
            'Pozycja spoza awizo wymaga towaru lub kodu kreskowego.',
          ),
        );
      }
    }
  }

  // ------------------------------------------------------------- picking --

  static void _picking(
    TaskPlan plan,
    Map<String, dynamic> result,
    List<TaskIssue> issues,
  ) {
    final byKey = <String, Map<String, dynamic>>{};
    for (final l in _maps(result['lines'])) {
      final key = '${l['key']}';
      if (plan.lineByKey(key) == null) {
        issues.add(
          TaskIssue('unknown_line', 'Pozycja „$key” nie należy do zadania.'),
        );
      }
      byKey[key] = l;
    }
    for (final line in plan.lines) {
      final r = byKey[line.key];
      final label = line.sku ?? line.key;
      if (r == null) {
        issues.add(
          TaskIssue('line_missing', 'Brak wyniku zbierania pozycji $label.'),
        );
        continue;
      }
      final picked = r['pickedQty'];
      if (picked is! num || picked < 0 || picked > line.quantity + _eps) {
        issues.add(
          TaskIssue(
            'picked_quantity_invalid',
            'Zebrana ilość pozycji $label musi być w zakresie 0–${_fmt(line.quantity)}.',
          ),
        );
        continue;
      }
      if (picked < line.quantity - _eps &&
          !ShortReason.all.contains(r['shortReason'])) {
        issues.add(
          TaskIssue(
            'short_reason_required',
            'Niedobór pozycji $label wymaga powodu.',
          ),
        );
      }
      final from = r['fromLocationId'];
      if (from != null &&
          line.fromLocationId != null &&
          from != line.fromLocationId) {
        issues.add(
          TaskIssue(
            'wrong_location',
            'Pozycja $label zebrana z innej lokalizacji niż w planie.',
          ),
        );
      }
    }
  }

  // ------------------------------------------------------------- packing --

  static void _packing(
    TaskPlan plan,
    Map<String, dynamic> result,
    List<TaskIssue> issues,
  ) {
    final packages = _maps(result['packages']);
    if (packages.isEmpty) {
      issues.add(
        const TaskIssue('packages_required', 'Dodaj co najmniej jedną paczkę.'),
      );
      return;
    }
    final seenSscc = <String>{};
    final seenIds = <String>{};
    for (final p in packages) {
      final id = _text(p['packageId']);
      if (id.isEmpty || !seenIds.add(id)) {
        issues.add(
          const TaskIssue(
            'package_id_invalid',
            'Paczka bez unikalnego identyfikatora.',
          ),
        );
      }
      final sscc = p['sscc'];
      if (sscc is! String || !Sscc.isValid(sscc)) {
        issues.add(
          const TaskIssue(
            'sscc_invalid',
            'Nieprawidłowy numer SSCC (18 cyfr z poprawną cyfrą kontrolną).',
          ),
        );
      } else if (!seenSscc.add(sscc)) {
        issues.add(
          TaskIssue(
            'sscc_duplicate',
            'SSCC $sscc powtórzone w dwóch paczkach.',
          ),
        );
      }
      if (!PackageType.all.contains(p['type'])) {
        issues.add(
          const TaskIssue('package_type_invalid', 'Wybierz typ paczki.'),
        );
      }
      final weight = p['weightKg'];
      if (weight != null && (weight is! num || weight <= 0)) {
        issues.add(
          const TaskIssue(
            'weight_invalid',
            'Waga paczki musi być większa od zera.',
          ),
        );
      }
      final contents = _maps(p['contents']);
      if (contents.isEmpty) {
        issues.add(
          const TaskIssue('package_empty', 'Paczka nie może być pusta.'),
        );
      }
      for (final c in contents) {
        final line = plan.lineByKey('${c['key']}');
        if (line == null) {
          issues.add(
            TaskIssue(
              'unknown_line',
              'Pozycja „${c['key']}” nie należy do zadania.',
            ),
          );
        } else if (c['variantId'] != line.variantId) {
          issues.add(
            TaskIssue(
              'variant_mismatch',
              'Towar w paczce nie zgadza się z pozycją ${line.sku ?? line.key}.',
            ),
          );
        }
        if (_n(c['quantity']) <= 0) {
          issues.add(
            const TaskIssue(
              'quantity_invalid',
              'Ilość w paczce musi być większa od zera.',
            ),
          );
        }
      }
    }
    final packed = packedByKey(packages);
    for (final line in plan.lines) {
      if ((packed[line.key] ?? 0) > line.quantity + _eps) {
        issues.add(
          TaskIssue(
            'pack_exceeds_plan',
            'Spakowano więcej niż zebrano (${line.sku ?? line.key}).',
          ),
        );
      }
    }
  }

  // ------------------------------------------------------------ dispatch --

  static void _dispatch(
    TaskPlan plan,
    Map<String, dynamic> result,
    List<TaskIssue> issues,
  ) {
    final expected = {for (final p in plan.expectedPackages) p.packageId};
    final loaded = _list(result['loaded']);
    final missing = _list(result['missing']);
    if (loaded.toSet().length != loaded.length ||
        missing.toSet().length != missing.length ||
        loaded.toSet().intersection(missing.toSet()).isNotEmpty) {
      issues.add(
        const TaskIssue('package_lists_invalid', 'Listy paczek nie są spójne.'),
      );
    }
    if (!expected.containsAll(loaded) || !expected.containsAll(missing)) {
      issues.add(
        const TaskIssue('unknown_package', 'Paczka spoza zlecenia załadunku.'),
      );
    }
    if ({...loaded, ...missing}.length != expected.length) {
      issues.add(
        const TaskIssue(
          'package_lists_incomplete',
          'Każda paczka musi być załadowana albo oznaczona jako brakująca.',
        ),
      );
    }
    final transport = _map(result['transport']);
    if (transport == null) {
      issues.add(
        const TaskIssue('transport_required', 'Uzupełnij dane transportu.'),
      );
    } else {
      _requireText(
        transport,
        'driverName',
        'Podaj imię i nazwisko kierowcy.',
        issues,
      );
      _requireText(
        transport,
        'vehiclePlate',
        'Podaj numer rejestracyjny pojazdu.',
        issues,
      );
      _requireText(transport, 'sealNumber', 'Podaj numer plomby.', issues);
      _requireText(
        transport,
        'documentNumber',
        'Podaj numer dokumentu (WZ/CMR).',
        issues,
      );
    }
    if (_map(result['checklist'])?['documentsHanded'] is! bool) {
      issues.add(
        const TaskIssue(
          'checklist_required',
          'Wypełnij listę kontrolną dokumentów.',
        ),
      );
    }
    _signatures(result, issues);
  }

  // ------------------------------------------------------------ transfer --

  static void _transfer(
    TaskPlan plan,
    Map<String, dynamic> result,
    List<TaskIssue> issues,
  ) {
    final byKey = {for (final l in _maps(result['lines'])) '${l['key']}': l};
    for (final line in plan.lines) {
      final label = line.sku ?? line.key;
      final r = byKey[line.key];
      if (r == null) {
        issues.add(
          TaskIssue(
            'line_missing',
            'Brak przeniesionej ilości dla pozycji $label.',
          ),
        );
        continue;
      }
      final moved = r['movedQty'];
      if (moved is! num || moved <= 0 || moved > line.quantity + _eps) {
        issues.add(
          TaskIssue(
            'moved_quantity_invalid',
            'Przeniesiona ilość pozycji $label musi być w zakresie 0–${_fmt(line.quantity)} (większa od zera).',
          ),
        );
      } else if (plan.unit == 'pallet' &&
          (moved - line.quantity).abs() > _eps) {
        issues.add(
          TaskIssue(
            'pallet_partial',
            'Paletę przenosi się w całości (pozycja $label).',
          ),
        );
      }
    }
    for (final key in byKey.keys) {
      if (plan.lineByKey(key) == null) {
        issues.add(
          TaskIssue('unknown_line', 'Pozycja „$key” nie należy do zadania.'),
        );
      }
    }
    if (plan.unit == 'pallet') {
      final code = _text(result['palletCode']);
      if (code.isEmpty) {
        issues.add(
          const TaskIssue('pallet_code_required', 'Zeskanuj kod palety.'),
        );
      } else if (plan.palletCode != null && code != plan.palletCode) {
        issues.add(
          TaskIssue(
            'pallet_code_mismatch',
            'Kod palety (${plan.palletCode}) nie zgadza się z zeskanowanym.',
          ),
        );
      }
    }
    final actual = result['actualToLocationId'];
    if (actual != null && actual != plan.toLocationId) {
      issues.add(
        const TaskIssue(
          'wrong_location',
          'Lokalizacja docelowa inna niż w planie.',
        ),
      );
    }
  }

  // ------------------------------------------------------------- helpers --

  static void _signatures(Map<String, dynamic> result, List<TaskIssue> issues) {
    final roles = <String>{};
    for (final raw in _list(result['signatures'])) {
      final issue = validateSignatureJson(raw);
      if (issue != null) {
        issues.add(issue);
        continue;
      }
      final role = (raw as Map)['role'] as String;
      if (!roles.add(role)) {
        issues.add(
          const TaskIssue(
            'signature_duplicate',
            'Podpis tej roli podany dwa razy.',
          ),
        );
      }
    }
  }

  static Map<String, dynamic>? _signature(
    Map<String, dynamic> result,
    String role,
  ) {
    for (final s in _maps(result['signatures'])) {
      if (s['role'] == role) return s;
    }
    return null;
  }

  static void _requireText(
    Map<String, dynamic> map,
    String key,
    String message,
    List<TaskIssue> issues,
  ) {
    if (_text(map[key]).isEmpty) {
      issues.add(TaskIssue('${_snake(key)}_required', message));
    }
  }

  static String _snake(String camel) => camel.replaceAllMapped(
    RegExp(r'[A-Z]'),
    (m) => '_${m[0]!.toLowerCase()}',
  );

  static String _text(Object? v) => v is String ? v.trim() : '';
  static double _n(Object? v) => v is num ? v.toDouble() : 0;
  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  static Map<String, dynamic>? _map(Object? v) =>
      v is Map ? v.cast<String, dynamic>() : null;
  static List<Object?> _list(Object? v) =>
      v is List ? v.cast<Object?>() : const [];
  static List<Map<String, dynamic>> _maps(Object? v) => [
    for (final e in _list(v))
      if (e is Map) e.cast<String, dynamic>(),
  ];
}

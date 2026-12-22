import 'dart:convert';

import 'wms_task_model.dart';

/// Limits of a hand-written signature (contract §7).
abstract final class SignatureLimits {
  /// Points are integers: x in 0..[maxX], y in 0..[maxY].
  static const maxX = 1000;
  static const maxY = 400;
  static const maxStrokes = 40;
  static const maxPoints = 4000;

  /// Serialized size limit (bytes of the JSON).
  static const maxBytes = 64 * 1024;
}

/// A problem found while validating a task result or a signature. [code] is
/// stable and English (it is what a server answers); [message] is Polish
/// text for the operator.
class TaskIssue {
  const TaskIssue(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => message;
}

/// A signature of a task (§7): strokes drawn on a 1000 x 400 canvas, or a
/// documented refusal.
class HandSignature {
  const HandSignature({
    required this.role,
    required this.name,
    required this.signedAt,
    this.strokes = const [],
    this.refused = false,
    this.refusalReason,
  });

  factory HandSignature.refusal({
    required String role,
    required String name,
    required DateTime signedAt,
    required String reason,
  }) => HandSignature(
    role: role,
    name: name,
    signedAt: signedAt,
    refused: true,
    refusalReason: reason,
  );

  factory HandSignature.fromJson(Map<String, dynamic> json) => HandSignature(
    role: json['role'] as String? ?? '',
    name: json['name'] as String? ?? '',
    signedAt:
        DateTime.tryParse(json['signedAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    strokes: [
      for (final s in (json['strokes'] as List? ?? const []))
        [
          for (final p in (s as List))
            [for (final v in (p as List)) (v as num).toInt()],
        ],
    ],
    refused: json['refused'] == true,
    refusalReason: json['refusalReason'] as String?,
  );

  final String role;
  final String name;
  final DateTime signedAt;

  /// `[[ [x, y], ... ], ...]`.
  final List<List<List<int>>> strokes;
  final bool refused;
  final String? refusalReason;

  int get pointCount => strokes.fold(0, (n, s) => n + s.length);

  Map<String, dynamic> toJson() => {
    'role': role,
    'name': name,
    'signedAt': signedAt.toUtc().toIso8601String(),
    if (refused) ...{
      'refused': true,
      'refusalReason': refusalReason ?? '',
    } else
      'strokes': strokes,
  };

  /// First problem of this signature, or `null` when it is valid.
  TaskIssue? validate() => validateSignatureJson(toJson());
}

/// Validates the wire form of a signature (§7). Used by the client before
/// queueing `complete` and by the fake server.
TaskIssue? validateSignatureJson(Object? raw) {
  if (raw is! Map) {
    return const TaskIssue('signature_invalid', 'Nieprawidłowy podpis.');
  }
  final role = raw['role'];
  if (role is! String || !SignatureRole.all.contains(role)) {
    return const TaskIssue(
      'signature_role_invalid',
      'Nieznana rola podpisu (kierowca, odbiorca, ładujący).',
    );
  }
  final name = raw['name'];
  if (name is! String || name.trim().isEmpty) {
    return const TaskIssue(
      'signature_name_required',
      'Podpis wymaga imienia i nazwiska.',
    );
  }
  final signedAt = raw['signedAt'];
  if (signedAt is! String || DateTime.tryParse(signedAt) == null) {
    return const TaskIssue(
      'signature_signed_at_invalid',
      'Podpis ma nieprawidłową datę.',
    );
  }
  final strokes = raw['strokes'];
  if (raw['refused'] == true) {
    final reason = raw['refusalReason'];
    if (reason is! String || reason.trim().isEmpty) {
      return const TaskIssue(
        'signature_refusal_reason_required',
        'Podaj powód odmowy podpisu.',
      );
    }
    if (strokes is List && strokes.isNotEmpty) {
      return const TaskIssue(
        'signature_refusal_with_strokes',
        'Odmowa podpisu nie może zawierać kreskowań.',
      );
    }
    return null;
  }
  if (strokes is! List || strokes.isEmpty) {
    return const TaskIssue(
      'signature_strokes_required',
      'Podpis jest pusty. Złóż podpis na ekranie.',
    );
  }
  if (strokes.length > SignatureLimits.maxStrokes) {
    return const TaskIssue(
      'signature_too_many_strokes',
      'Podpis ma za dużo kreskowań (maks. ${SignatureLimits.maxStrokes}).',
    );
  }
  var points = 0;
  for (final stroke in strokes) {
    if (stroke is! List || stroke.isEmpty) {
      return const TaskIssue(
        'signature_invalid',
        'Podpis zawiera puste kreskowanie.',
      );
    }
    for (final p in stroke) {
      if (p is! List || p.length != 2 || p[0] is! int || p[1] is! int) {
        return const TaskIssue(
          'signature_point_invalid',
          'Punkty podpisu muszą być parami liczb całkowitych.',
        );
      }
      final x = p[0] as int;
      final y = p[1] as int;
      if (x < 0 ||
          x > SignatureLimits.maxX ||
          y < 0 ||
          y > SignatureLimits.maxY) {
        return const TaskIssue(
          'signature_point_out_of_range',
          'Punkt podpisu poza polem (0–1000 × 0–400).',
        );
      }
    }
    points += stroke.length;
    if (points > SignatureLimits.maxPoints) {
      return const TaskIssue(
        'signature_too_many_points',
        'Podpis ma za dużo punktów (maks. ${SignatureLimits.maxPoints}).',
      );
    }
  }
  if (utf8.encode(jsonEncode(raw)).length > SignatureLimits.maxBytes) {
    return const TaskIssue(
      'signature_too_large',
      'Podpis jest za duży (maks. 64 KB).',
    );
  }
  return null;
}

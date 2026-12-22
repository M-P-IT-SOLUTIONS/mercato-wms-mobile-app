import 'dart:convert';

import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:test/test.dart';

import 'support/task_fixtures.dart';
import 'support/wms_harness.dart' show locB, skuId;

List<String> codes(
  String type,
  Map<String, dynamic> plan,
  Map<String, dynamic> result,
) => TaskRules.validateResult(type, plan, result).map((i) => i.code).toList();

void main() {
  group('SSCC-18', () {
    test('check digit matches the GS1 specification example', () {
      // 3 7610425 002123456 + check digit 9 (GS1 General Specifications).
      expect(Sscc.checkDigit('37610425002123456'), 9);
      expect(Sscc.isValid('376104250021234569'), isTrue);
      expect(Sscc.isValid('376104250021234568'), isFalse);
    });

    test('generate: extension 0 + 7-digit prefix + 9-digit serial + check', () {
      final code = Sscc.generate(companyPrefix: '5901234', serial: 123);
      expect(code, hasLength(18));
      expect(code.substring(0, 1), '0');
      expect(code.substring(1, 8), '5901234');
      expect(code.substring(8, 17), '000000123');
      expect(Sscc.isValid(code), isTrue);
      // The last digit is the GS1 mod-10 check digit of the first 17.
      expect(code.substring(17), '${Sscc.checkDigit(code.substring(0, 17))}');
    });

    test('every generated code is valid; any single-digit error is caught', () {
      for (var serial = 0; serial < 300; serial += 7) {
        final code = Sscc.generate(companyPrefix: '0000001', serial: serial);
        expect(Sscc.isValid(code), isTrue, reason: code);
        for (var i = 0; i < 18; i++) {
          final wrong = (int.parse(code[i]) + 1) % 10;
          final broken = code.replaceRange(i, i + 1, '$wrong');
          expect(Sscc.isValid(broken), isFalse, reason: '$code -> $broken');
        }
      }
    });

    test('rejects bad prefixes, serials and non-digit codes', () {
      expect(
        () => Sscc.generate(companyPrefix: '590123', serial: 1),
        throwsArgumentError,
      );
      expect(
        () => Sscc.generate(companyPrefix: '59012345', serial: 1),
        throwsArgumentError,
      );
      expect(
        () => Sscc.generate(companyPrefix: '5901234', serial: 1000000000),
        throwsRangeError,
      );
      expect(Sscc.isValid(null), isFalse);
      expect(Sscc.isValid('12345'), isFalse);
      expect(Sscc.isValid('37610425002123456A'), isFalse);
    });

    test('scanned labels are normalized (GS1-128 AI 00, spaces)', () {
      const code = '376104250021234569';
      expect(Sscc.normalize('(00)$code'), code);
      expect(Sscc.normalize('00$code'), code);
      expect(
        Sscc.normalize(' ${Sscc.format(code).replaceAll('(00) ', '')} '),
        code,
      );
      expect(Sscc.format(code), '(00) 3 7610425 002123456 9');
    });
  });

  group('hand-written signature (§7)', () {
    Map<String, dynamic> base() => sig('driver');

    test('a drawn signature is valid', () {
      expect(validateSignatureJson(base()), isNull);
    });

    test('limits: roles, name, date', () {
      expect(
        validateSignatureJson({...base(), 'role': 'boss'})!.code,
        'signature_role_invalid',
      );
      expect(
        validateSignatureJson({...base(), 'name': ' '})!.code,
        'signature_name_required',
      );
      expect(
        validateSignatureJson({...base(), 'signedAt': 'yesterday'})!.code,
        'signature_signed_at_invalid',
      );
    });

    test('limits: strokes, points and coordinate range', () {
      expect(
        validateSignatureJson({...base(), 'strokes': []})!.code,
        'signature_strokes_required',
      );
      final tooMany = List.generate(
        41,
        (_) => [
          [1, 1],
        ],
      );
      expect(
        validateSignatureJson({...base(), 'strokes': tooMany})!.code,
        'signature_too_many_strokes',
      );
      final maxStrokes = List.generate(
        40,
        (_) => [
          [1, 1],
        ],
      );
      expect(validateSignatureJson({...base(), 'strokes': maxStrokes}), isNull);
      final manyPoints = [
        List.generate(4001, (i) => [i % 1001, i % 401]),
      ];
      expect(
        validateSignatureJson({...base(), 'strokes': manyPoints})!.code,
        'signature_too_many_points',
      );
      final maxPoints = [
        List.generate(4000, (i) => [i % 1001, i % 401]),
      ];
      expect(validateSignatureJson({...base(), 'strokes': maxPoints}), isNull);
      for (final bad in [
        [1001, 0],
        [0, 401],
        [-1, 0],
        [0, -1],
      ]) {
        expect(
          validateSignatureJson({
            ...base(),
            'strokes': [
              [bad],
            ],
          })!.code,
          'signature_point_out_of_range',
          reason: '$bad',
        );
      }
      // Corners of the canvas are inside.
      expect(
        validateSignatureJson({
          ...base(),
          'strokes': [
            [
              [0, 0],
              [1000, 400],
            ],
          ],
        }),
        isNull,
      );
    });

    test('points must be integers', () {
      expect(
        validateSignatureJson({
          ...base(),
          'strokes': [
            [
              [1.5, 2],
            ],
          ],
        })!.code,
        'signature_point_invalid',
      );
    });

    test('a refusal needs a reason and carries no strokes', () {
      expect(validateSignatureJson(refusal('driver')), isNull);
      expect(
        validateSignatureJson({
          ...refusal('driver'),
          'refusalReason': ' ',
        })!.code,
        'signature_refusal_reason_required',
      );
      expect(
        validateSignatureJson({
          ...refusal('driver'),
          'strokes': [
            [
              [1, 1],
            ],
          ],
        })!.code,
        'signature_refusal_with_strokes',
      );
    });

    test('serialized size is limited to 64 KB', () {
      final big = {...base(), 'name': 'x' * 70000};
      expect(validateSignatureJson(big)!.code, 'signature_too_large');
    });

    test('round trip through the model keeps the wire form', () {
      final s = HandSignature.fromJson(
        jsonDecode(jsonEncode(base())) as Map<String, dynamic>,
      );
      expect(s.pointCount, 5);
      expect(s.validate(), isNull);
      expect(s.toJson()['strokes'], base()['strokes']);
      final r = HandSignature.refusal(
        role: 'driver',
        name: 'Jan',
        signedAt: DateTime.utc(2026, 12, 22),
        reason: 'brak czasu',
      );
      expect(r.toJson().containsKey('strokes'), isFalse);
      expect(r.validate(), isNull);
    });
  });

  group('receiving', () {
    test('valid result passes and needs no approval', () {
      expect(codes('receiving', receivingPlan(), receivingResult()), isEmpty);
      expect(
        TaskRules.approvalReason(
          'receiving',
          receivingPlan(),
          receivingResult(),
        ),
        isNull,
      );
    });

    test('transport fields and seal state are required', () {
      final result = receivingResult();
      (result['transport'] as Map).remove('driverName');
      (result['transport'] as Map).remove('sealIntact');
      expect(
        codes('receiving', receivingPlan(), result),
        containsAll(['driver_name_required', 'seal_state_required']),
      );
    });

    test(
      'receiver signature is mandatory; driver signature or a documented refusal',
      () {
        expect(
          codes(
            'receiving',
            receivingPlan(),
            receivingResult(signatures: [sig('driver')]),
          ),
          contains('receiver_signature_required'),
        );
        expect(
          codes(
            'receiving',
            receivingPlan(),
            receivingResult(signatures: [sig('receiver')]),
          ),
          contains('driver_signature_required'),
        );
        // Not required by the plan: no driver signature is fine.
        expect(
          codes(
            'receiving',
            receivingPlan(requireDriver: false),
            receivingResult(signatures: [sig('receiver')]),
          ),
          isEmpty,
        );
        final refused = receivingResult(
          signatures: [sig('receiver'), refusal('driver')],
        );
        expect(codes('receiving', receivingPlan(), refused), isEmpty);
        expect(
          TaskRules.approvalReason('receiving', receivingPlan(), refused),
          ApprovalReason.driverRefused,
        );
      },
    );

    test('approval: damage, broken seal, refusing driver (in that order)', () {
      final damage = receivingResult(
        remarks: [
          {'code': 'damage', 'text': 'Pogięta paleta'},
        ],
      );
      expect(
        TaskRules.approvalReason('receiving', receivingPlan(), damage),
        ApprovalReason.damage,
      );
      final seal = receivingResult(sealIntact: false);
      expect(
        TaskRules.approvalReason('receiving', receivingPlan(), seal),
        ApprovalReason.sealBroken,
      );
      final both = receivingResult(
        sealIntact: false,
        remarks: [
          {'code': 'damage', 'text': 'x'},
        ],
      );
      expect(
        TaskRules.approvalReason('receiving', receivingPlan(), both),
        ApprovalReason.damage,
      );
      // Shortage / overage notes alone are only remarks.
      final shortage = receivingResult(
        remarks: [
          {'code': 'shortage', 'text': 'Brak 1 palety'},
        ],
      );
      expect(
        TaskRules.approvalReason('receiving', receivingPlan(), shortage),
        isNull,
      );
    });

    test('a remark needs a known code and a text', () {
      final result = receivingResult(
        remarks: [
          {'code': 'damage', 'text': ' '},
          {'code': 'fire', 'text': 'x'},
        ],
      );
      expect(
        codes('receiving', receivingPlan(), result),
        containsAll(['remark_text_required', 'remark_code_invalid']),
      );
    });
  });

  group('quality', () {
    test('counted = expected and passed: no approval', () {
      expect(codes('quality', qualityPlan(), qualityResult()), isEmpty);
      expect(
        TaskRules.approvalReason('quality', qualityPlan(), qualityResult()),
        isNull,
      );
    });

    test(
      'a different count, a rejection or an extra item is a discrepancy',
      () {
        expect(
          TaskRules.approvalReason(
            'quality',
            qualityPlan(),
            qualityResult(counted: 18),
          ),
          ApprovalReason.discrepancy,
        );
        expect(
          TaskRules.approvalReason(
            'quality',
            qualityPlan(),
            qualityResult(rejected: 2, reason: 'Zgniecione'),
          ),
          ApprovalReason.discrepancy,
        );
        final extra = {
          ...qualityResult(),
          'extras': [
            {'barcode': '5909999', 'quantity': 3},
          ],
        };
        expect(codes('quality', qualityPlan(), extra), isEmpty);
        expect(
          TaskRules.approvalReason('quality', qualityPlan(), extra),
          ApprovalReason.discrepancy,
        );
      },
    );

    test('a partly rejected line stays passed; failed accepts nothing', () {
      // 18 of 20 counted, 2 rejected: passed + reason, accepted pieces booked.
      final partial = {
        'lines': [
          TaskResults.qualityLine(
            key: 'l1',
            counted: 20,
            rejected: 2,
            rejectionReason: 'Zgniecione',
          ),
        ],
      };
      expect(partial['lines'], [
        {
          'key': 'l1',
          'countedQty': 20,
          'acceptedQty': 18,
          'rejectedQty': 2,
          'qcStatus': 'passed',
          'rejectionReason': 'Zgniecione',
        },
      ]);
      expect(codes('quality', qualityPlan(), partial), isEmpty);
      expect(
        TaskRules.approvalReason('quality', qualityPlan(), partial),
        ApprovalReason.discrepancy,
        reason: 'rejected pieces alone need the supervisor',
      );
      // Everything rejected: failed, nothing accepted.
      final failed = {
        'lines': [
          TaskResults.qualityLine(
            key: 'l1',
            counted: 20,
            rejected: 20,
            rejectionReason: 'Zła partia',
          ),
        ],
      };
      expect((failed['lines'] as List).single['qcStatus'], 'failed');
      expect((failed['lines'] as List).single['acceptedQty'], 0);
      expect(codes('quality', qualityPlan(), failed), isEmpty);
      // The same server rule as in the backend: a failed line with accepted
      // pieces is inconsistent.
      final mixed = {
        'lines': [
          {
            ...(failed['lines'] as List).single as Map,
            'acceptedQty': 2,
            'rejectedQty': 18,
          },
        ],
      };
      expect(
        codes('quality', qualityPlan(), mixed),
        contains('qc_status_mismatch'),
      );
    });

    test('hard errors: reason, split, missing line, unknown line', () {
      expect(
        codes('quality', qualityPlan(), qualityResult(rejected: 2)),
        contains('rejection_reason_required'),
      );
      final split = qualityResult();
      (split['lines'] as List).first['acceptedQty'] = 5;
      expect(
        codes('quality', qualityPlan(), split),
        contains('quantity_split_invalid'),
      );
      expect(
        codes('quality', qualityPlan(), {'lines': []}),
        contains('line_missing'),
      );
      final unknown = qualityResult();
      (unknown['lines'] as List).add({
        'key': 'zz',
        'countedQty': 1,
        'acceptedQty': 1,
        'rejectedQty': 0,
        'qcStatus': 'passed',
      });
      expect(
        codes('quality', qualityPlan(), unknown),
        contains('unknown_line'),
      );
      final badExtra = {
        ...qualityResult(),
        'extras': [
          {'quantity': 0},
        ],
      };
      expect(
        codes('quality', qualityPlan(), badExtra),
        containsAll(['extra_quantity_invalid', 'extra_item_required']),
      );
    });
  });

  group('picking', () {
    test('full pick is valid, short pick needs a reason and approval', () {
      expect(codes('picking', pickingPlan(), pickingResult()), isEmpty);
      expect(
        TaskRules.approvalReason('picking', pickingPlan(), pickingResult()),
        isNull,
      );
      expect(
        codes('picking', pickingPlan(), pickingResult(picked: 4)),
        contains('short_reason_required'),
      );
      final short = pickingResult(picked: 4, shortReason: 'missing_stock');
      expect(codes('picking', pickingPlan(), short), isEmpty);
      expect(
        TaskRules.approvalReason('picking', pickingPlan(), short),
        ApprovalReason.shortPick,
      );
      // Nothing found at all: 0 with a reason.
      expect(
        codes(
          'picking',
          pickingPlan(),
          pickingResult(picked: 0, shortReason: 'damaged'),
        ),
        isEmpty,
      );
    });

    test('quantity range and location are checked against the plan', () {
      expect(
        codes('picking', pickingPlan(), pickingResult(picked: 7)),
        contains('picked_quantity_invalid'),
      );
      expect(
        codes('picking', pickingPlan(), pickingResult(picked: -1)),
        contains('picked_quantity_invalid'),
      );
      final wrong = pickingResult();
      (wrong['lines'] as List).first['fromLocationId'] = locB;
      expect(
        codes('picking', pickingPlan(), wrong),
        contains('wrong_location'),
      );
      expect(
        codes('picking', pickingPlan(), {'lines': []}),
        contains('line_missing'),
      );
    });
  });

  group('packing', () {
    test('everything picked is packed: valid and no approval', () {
      expect(codes('packing', packingPlan(), packingResult()), isEmpty);
      expect(
        TaskRules.approvalReason('packing', packingPlan(), packingResult()),
        isNull,
      );
    });

    test(
      'contents are summed over packages; fewer = pack_mismatch, more = error',
      () {
        final two = packingResult(
          packages: [
            {
              'packageId': 'a',
              'sscc': Sscc.generate(companyPrefix: '5901234', serial: 21),
              'type': 'carton',
              'contents': [
                {'key': 'l1', 'variantId': skuId, 'quantity': 3},
              ],
            },
            {
              'packageId': 'b',
              'sscc': Sscc.generate(companyPrefix: '5901234', serial: 22),
              'type': 'pallet',
              'contents': [
                {'key': 'l1', 'variantId': skuId, 'quantity': 1},
              ],
            },
          ],
        );
        expect(codes('packing', packingPlan(), two), isEmpty);
        expect(TaskRules.approvalReason('packing', packingPlan(), two), isNull);
        expect(
          TaskRules.approvalReason(
            'packing',
            packingPlan(),
            packingResult(quantity: 3),
          ),
          ApprovalReason.packMismatch,
        );
        expect(
          codes('packing', packingPlan(), packingResult(quantity: 5)),
          contains('pack_exceeds_plan'),
        );
      },
    );

    test(
      'SSCC must be valid and unique; package needs a type and contents',
      () {
        expect(
          codes('packing', packingPlan(), packingResult(sscc: '123')),
          contains('sscc_invalid'),
        );
        final sscc = Sscc.generate(companyPrefix: '5901234', serial: 5);
        Map<String, dynamic> pkg(String id) => {
          'packageId': id,
          'sscc': sscc,
          'type': 'carton',
          'contents': [
            {'key': 'l1', 'variantId': skuId, 'quantity': 2},
          ],
        };
        expect(
          codes(
            'packing',
            packingPlan(),
            packingResult(packages: [pkg('a'), pkg('b')]),
          ),
          contains('sscc_duplicate'),
        );
        final bad = pkg('a')
          ..['type'] = 'crate'
          ..['contents'] = [];
        expect(
          codes('packing', packingPlan(), packingResult(packages: [bad])),
          containsAll(['package_type_invalid', 'package_empty']),
        );
        expect(
          codes('packing', packingPlan(), {'packages': []}),
          contains('packages_required'),
        );
        final weight = packingResult();
        (weight['packages'] as List).first['weightKg'] = 0;
        expect(
          codes('packing', packingPlan(), weight),
          contains('weight_invalid'),
        );
      },
    );
  });

  group('dispatch', () {
    test('all loaded, signed, documents handed: complete without approval', () {
      expect(codes('dispatch', dispatchPlan(), dispatchResult()), isEmpty);
      expect(
        TaskRules.approvalReason('dispatch', dispatchPlan(), dispatchResult()),
        isNull,
      );
    });

    test(
      'missing packages = partial_shipment; a refusing driver = driver_refused (as in receiving); no signature or documents = unsigned',
      () {
        final partial = dispatchResult(loaded: ['pkg-1'], missing: ['pkg-2']);
        expect(codes('dispatch', dispatchPlan(), partial), isEmpty);
        expect(
          TaskRules.approvalReason('dispatch', dispatchPlan(), partial),
          ApprovalReason.partialShipment,
        );
        final unsigned = dispatchResult(signatures: [sig('loader')]);
        expect(
          TaskRules.approvalReason('dispatch', dispatchPlan(), unsigned),
          ApprovalReason.unsigned,
        );
        final refused = dispatchResult(signatures: [refusal('driver')]);
        expect(codes('dispatch', dispatchPlan(), refused), isEmpty);
        expect(
          TaskRules.approvalReason('dispatch', dispatchPlan(), refused),
          ApprovalReason.driverRefused,
        );
        // A refusal together with missing documents: the refusal is the
        // main reason (order of the backend: partial_shipment,
        // driver_refused, unsigned).
        expect(
          TaskRules.approvalReason(
            'dispatch',
            dispatchPlan(),
            dispatchResult(
              signatures: [refusal('driver')],
              documentsHanded: false,
            ),
          ),
          ApprovalReason.driverRefused,
        );
        expect(
          TaskRules.approvalReason(
            'dispatch',
            dispatchPlan(),
            dispatchResult(documentsHanded: false),
          ),
          ApprovalReason.unsigned,
        );
        // Partial shipment wins over unsigned.
        expect(
          TaskRules.approvalReason(
            'dispatch',
            dispatchPlan(),
            dispatchResult(
              loaded: ['pkg-1'],
              missing: ['pkg-2'],
              signatures: [],
            ),
          ),
          ApprovalReason.partialShipment,
        );
      },
    );

    test('hard errors: lists, transport, seal number, checklist', () {
      expect(
        codes('dispatch', dispatchPlan(), dispatchResult(loaded: ['pkg-1'])),
        contains('package_lists_incomplete'),
      );
      expect(
        codes(
          'dispatch',
          dispatchPlan(),
          dispatchResult(loaded: ['pkg-1', 'pkg-9']),
        ),
        contains('unknown_package'),
      );
      expect(
        codes(
          'dispatch',
          dispatchPlan(),
          dispatchResult(loaded: ['pkg-1', 'pkg-2'], missing: ['pkg-2']),
        ),
        contains('package_lists_invalid'),
      );
      final result = dispatchResult();
      (result['transport'] as Map).remove('sealNumber');
      (result['checklist'] as Map).clear();
      expect(
        codes('dispatch', dispatchPlan(), result),
        containsAll(['seal_number_required', 'checklist_required']),
      );
    });
  });

  group('transfer', () {
    test(
      'item transfer: a partial move is allowed, more than planned is not',
      () {
        expect(codes('transfer', transferPlan(), transferResult()), isEmpty);
        expect(
          codes('transfer', transferPlan(), transferResult(moved: 3)),
          isEmpty,
        );
        expect(
          codes('transfer', transferPlan(), transferResult(moved: 6)),
          contains('moved_quantity_invalid'),
        );
        expect(
          codes('transfer', transferPlan(), transferResult(moved: 0)),
          contains('moved_quantity_invalid'),
        );
        expect(
          TaskRules.approvalReason(
            'transfer',
            transferPlan(),
            transferResult(),
          ),
          isNull,
        );
      },
    );

    test('pallet transfer needs the pallet code and moves everything', () {
      final plan = transferPlan(unit: 'pallet', palletCode: 'PAL-1');
      expect(
        codes('transfer', plan, transferResult(palletCode: 'PAL-1')),
        isEmpty,
      );
      expect(
        codes('transfer', plan, transferResult()),
        contains('pallet_code_required'),
      );
      expect(
        codes('transfer', plan, transferResult(palletCode: 'PAL-2')),
        contains('pallet_code_mismatch'),
      );
      expect(
        codes('transfer', plan, transferResult(moved: 4, palletCode: 'PAL-1')),
        contains('pallet_partial'),
      );
    });

    test('requireApproval sends the finished transfer to a supervisor', () {
      final plan = transferPlan(requireApproval: true);
      expect(
        TaskRules.approvalReason('transfer', plan, transferResult()),
        ApprovalReason.restrictedZone,
      );
    });

    test('the destination must be the planned one', () {
      final result = transferResult()..['actualToLocationId'] = locB;
      expect(
        codes('transfer', transferPlan(), result),
        contains('wrong_location'),
      );
    });
  });

  group('status mapping', () {
    test('segments', () {
      expect(segmentOfStatus('open'), WorkSegment.active);
      expect(segmentOfStatus('in_progress'), WorkSegment.active);
      expect(segmentOfStatus('blocked'), WorkSegment.attention);
      expect(segmentOfStatus('awaiting_approval'), WorkSegment.attention);
      expect(segmentOfStatus('done'), WorkSegment.history);
      expect(segmentOfStatus('cancelled'), WorkSegment.history);
    });
  });
}

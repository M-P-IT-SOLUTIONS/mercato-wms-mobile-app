import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:om_offline_sync/om_offline_sync.dart';
import 'package:wms_mobile/features/tasks/signature_pad.dart';

void main() {
  group('SignatureController', () {
    const size = Size(500, 200);

    test('points are integers on the 1000 x 400 canvas', () {
      final c = SignatureController()
        ..startStroke(const Offset(250, 100), size)
        ..extendStroke(const Offset(500, 200), size)
        ..extendStroke(const Offset(900, -50), size) // outside: clamped
        ..endStroke();
      final p = c.strokes.single;
      expect(p[0], [500, 200]);
      expect(p[1], [1000, 400]);
      expect(p[2], [1000, 0]);
      expect(c.pointCount, 3);
    });

    test('jitter below 2 units adds no point', () {
      final c = SignatureController()
        ..startStroke(const Offset(100, 100), size)
        ..extendStroke(const Offset(100.2, 100.2), size);
      expect(c.pointCount, 1);
    });

    test('at most 40 strokes, then a message instead of a 41st', () {
      final c = SignatureController();
      for (var i = 0; i < 41; i++) {
        c.startStroke(Offset(i.toDouble(), 5), size);
        c.extendStroke(Offset(i.toDouble() + 50, 60), size);
        c.endStroke();
      }
      expect(c.strokeCount, SignatureLimits.maxStrokes);
      expect(c.limitMessage, contains('kreskowań'));
    });

    test('at most 4000 points in total', () {
      final c = SignatureController()..startStroke(Offset.zero, size);
      for (var i = 1; i < 5000; i++) {
        c.extendStroke(Offset(i.isEven ? 0 : 400, i * 0.04), size);
      }
      expect(c.pointCount, lessThanOrEqualTo(SignatureLimits.maxPoints));
      expect(c.limitMessage, isNotNull);
    });

    test('clear empties it', () {
      final c = SignatureController()..dot(const Offset(10, 10), size);
      expect(c.isEmpty, isFalse);
      c.clear();
      expect(c.isEmpty, isTrue);
      expect(c.limitMessage, isNull);
    });
  });

  group('capture screen', () {
    Future<Future<HandSignature?> Function()> open(WidgetTester tester) async {
      HandSignature? result;
      var done = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await captureSignature(
                    context,
                    role: SignatureRole.receiver,
                    name: 'Jan Operator',
                  );
                  done = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      return () async {
        expect(done, isTrue);
        return result;
      };
    }

    testWidgets('empty pad is refused, drawing + Zapisz returns a valid '
        'signature', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final result = await open(tester);
      await tester.pump();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Wyczyść'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('signature-save')));
      await tester.pump();
      expect(find.textContaining('Podpis jest pusty'), findsOneWidget);

      final pad = find.byKey(const ValueKey('signature-pad'));
      await tester.drag(pad, const Offset(120, 40));
      await tester.drag(pad, const Offset(-60, -20));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('signature-save')));
      await tester.pumpAndSettle();

      final signature = (await result())!;
      expect(signature.role, SignatureRole.receiver);
      expect(signature.name, 'Jan Operator');
      expect(signature.strokes.length, 2);
      expect(signature.validate(), isNull);
      for (final stroke in signature.strokes) {
        for (final p in stroke) {
          expect(p[0], inInclusiveRange(0, 1000));
          expect(p[1], inInclusiveRange(0, 400));
        }
      }
      expect(
        utf8.encode(jsonEncode(signature.toJson())).length,
        lessThan(65536),
      );
    });

    testWidgets('Wyczyść erases the drawing', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await open(tester);
      await tester.pump();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('signature-pad')),
        const Offset(100, 30),
      );
      await tester.tap(find.byKey(const ValueKey('signature-clear')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('signature-save')));
      await tester.pump();
      expect(find.textContaining('Podpis jest pusty'), findsOneWidget);
    });

    testWidgets('a signature needs a name', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await open(tester);
      await tester.pump();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('signature-name')), '');
      await tester.drag(
        find.byKey(const ValueKey('signature-pad')),
        const Offset(100, 30),
      );
      await tester.tap(find.byKey(const ValueKey('signature-save')));
      await tester.pump();
      expect(find.textContaining('imienia i nazwiska'), findsOneWidget);
    });
  });

  testWidgets('SignatureTile: sign, preview, refuse with a reason', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    Map<String, dynamic>? value;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: SignatureTile(
              role: SignatureRole.driver,
              defaultName: 'Jan Kierowca',
              signature: value,
              canRefuse: true,
              onChanged: (s) => setState(() => value = s),
            ),
          ),
        ),
      ),
    );
    // Refusal needs a reason.
    await tester.tap(find.byKey(const ValueKey('refuse-driver')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('refusal-confirm')));
    await tester.pump();
    expect(value, isNull);
    await tester.enterText(
      find.byKey(const ValueKey('refusal-reason')),
      'Śpieszy się',
    );
    await tester.tap(find.byKey(const ValueKey('refusal-confirm')));
    await tester.pumpAndSettle();
    expect(value!['refused'], true);
    expect(value!['refusalReason'], 'Śpieszy się');
    expect(value!.containsKey('strokes'), isFalse);
    expect(validateSignatureJson(value), isNull);
    expect(find.textContaining('Odmowa podpisu: Śpieszy się'), findsOneWidget);

    // Signing replaces the refusal and shows a preview.
    await tester.tap(find.byKey(const ValueKey('clear-driver')));
    await tester.pump();
    expect(value, isNull);
    await tester.tap(find.byKey(const ValueKey('sign-driver')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('signature-pad')),
      const Offset(150, 50),
    );
    await tester.tap(find.byKey(const ValueKey('signature-save')));
    await tester.pumpAndSettle();
    expect(value!['role'], 'driver');
    expect(value!['strokes'], isNotEmpty);
    expect(find.byType(SignaturePreview), findsOneWidget);
    expect(find.textContaining('Podpisano'), findsOneWidget);
  });
}

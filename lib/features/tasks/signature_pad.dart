import 'package:flutter/material.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

import '../../ui/formatting.dart';
import '../../ui/task_labels.dart';
import '../../ui/terminal_widgets.dart';

/// Collects the strokes of a hand-written signature as integer points of a
/// 1000 x 400 canvas (contract §7), within the limits of the contract: at
/// most 40 strokes and 4000 points.
class SignatureController extends ChangeNotifier {
  final List<List<List<int>>> _strokes = [];
  String? _limitMessage;
  bool _drawing = false;

  List<List<List<int>>> get strokes => [
    for (final s in _strokes) [for (final p in s) List<int>.of(p)],
  ];
  bool get isEmpty => _strokes.isEmpty;
  int get strokeCount => _strokes.length;
  int get pointCount => _strokes.fold(0, (n, s) => n + s.length);

  /// Set when a limit stopped the input.
  String? get limitMessage => _limitMessage;

  List<int> _point(Offset local, Size size) => [
    (local.dx / size.width * SignatureLimits.maxX).round().clamp(
      0,
      SignatureLimits.maxX,
    ),
    (local.dy / size.height * SignatureLimits.maxY).round().clamp(
      0,
      SignatureLimits.maxY,
    ),
  ];

  bool get _canStartStroke {
    if (_strokes.length >= SignatureLimits.maxStrokes) {
      _limitMessage =
          'Podpis ma za dużo kreskowań (maks. ${SignatureLimits.maxStrokes}). Wyczyść i podpisz prościej.';
      notifyListeners();
      return false;
    }
    if (pointCount >= SignatureLimits.maxPoints) {
      _limitMessage = 'Podpis jest za długi. Wyczyść i podpisz prościej.';
      notifyListeners();
      return false;
    }
    return true;
  }

  void startStroke(Offset local, Size size) {
    _drawing = _canStartStroke;
    if (!_drawing) return;
    _limitMessage = null;
    _strokes.add([_point(local, size)]);
    notifyListeners();
  }

  void extendStroke(Offset local, Size size) {
    if (!_drawing || _strokes.isEmpty) return;
    if (pointCount >= SignatureLimits.maxPoints) {
      _limitMessage = 'Podpis jest za długi. Wyczyść i podpisz prościej.';
      _drawing = false;
      notifyListeners();
      return;
    }
    final p = _point(local, size);
    final last = _strokes.last.last;
    // Skip jitter: points closer than 2 units add nothing to the picture.
    if ((p[0] - last[0]).abs() + (p[1] - last[1]).abs() < 2) return;
    _strokes.last.add(p);
    notifyListeners();
  }

  void endStroke() => _drawing = false;

  /// A tap leaves a dot.
  void dot(Offset local, Size size) {
    if (!_canStartStroke) return;
    _limitMessage = null;
    _strokes.add([_point(local, size)]);
    notifyListeners();
  }

  void clear() {
    _strokes.clear();
    _limitMessage = null;
    _drawing = false;
    notifyListeners();
  }
}

/// Draws strokes of the 1000 x 400 canvas scaled to the widget size.
class SignaturePainter extends CustomPainter {
  SignaturePainter({
    required this.strokesOf,
    required this.color,
    super.repaint,
  });

  final List<List<List<int>>> Function() strokesOf;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / SignatureLimits.maxX;
    final sy = size.height / SignatureLimits.maxY;
    final width = (size.width / 220).clamp(1.5, 4.0);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = color;
    for (final stroke in strokesOf()) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(
          Offset(stroke[0][0] * sx, stroke[0][1] * sy),
          width * 0.8,
          dot,
        );
        continue;
      }
      final path = Path()..moveTo(stroke[0][0] * sx, stroke[0][1] * sy);
      for (final p in stroke.skip(1)) {
        path.lineTo(p[0] * sx, p[1] * sy);
      }
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(SignaturePainter old) => true;
}

/// The writing surface: finger or stylus, 2.5 : 1 like the 1000 x 400
/// canvas. Strokes go to [controller].
class SignaturePad extends StatelessWidget {
  const SignaturePad({super.key, required this.controller});

  final SignatureController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: SignatureLimits.maxX / SignatureLimits.maxY,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: scheme.outline, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final size = Size(box.maxWidth, box.maxHeight);
            return GestureDetector(
              key: const ValueKey('signature-pad'),
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => controller.startStroke(d.localPosition, size),
              onPanUpdate: (d) =>
                  controller.extendStroke(d.localPosition, size),
              onPanEnd: (_) => controller.endStroke(),
              onPanCancel: controller.endStroke,
              onTapUp: (d) => controller.dot(d.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: SignaturePainter(
                  strokesOf: () => controller._strokes,
                  color: Colors.black87,
                  repaint: controller,
                ),
                child: Align(
                  alignment: const Alignment(0, 0.65),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Divider(color: Colors.grey.shade400, height: 1),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Read-only picture of a saved signature (the preview).
class SignaturePreview extends StatelessWidget {
  const SignaturePreview({super.key, required this.strokes, this.height = 90});

  final List<List<List<int>>> strokes;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: height * SignatureLimits.maxX / SignatureLimits.maxY,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(8),
    ),
    child: CustomPaint(
      painter: SignaturePainter(
        strokesOf: () => strokes,
        color: Colors.black87,
      ),
    ),
  );
}

/// Full-screen signing page: name + pad + "Wyczyść" / "Zapisz". Pops with a
/// [HandSignature], or `null` when cancelled.
class SignatureCaptureScreen extends StatefulWidget {
  const SignatureCaptureScreen({
    super.key,
    required this.role,
    required this.name,
  });

  final String role;
  final String name;

  @override
  State<SignatureCaptureScreen> createState() => _SignatureCaptureScreenState();
}

class _SignatureCaptureScreenState extends State<SignatureCaptureScreen> {
  final _controller = SignatureController();
  late final TextEditingController _name;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    _controller.dispose();
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final signature = HandSignature(
      role: widget.role,
      name: _name.text.trim(),
      signedAt: DateTime.now().toUtc(),
      strokes: _controller.strokes,
    );
    final issue = signature.validate();
    if (issue != null) {
      setState(() => _error = issue.message);
      return;
    }
    Navigator.of(context).pop(signature);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Podpis: ${signatureRoleLabel(widget.role)}')),
    body: SafeArea(
      // Not scrollable: a scrolling parent would steal the drawing drags.
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('signature-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Imię i nazwisko'),
            ),
            const SizedBox(height: 16),
            const Text('Złóż podpis palcem w polu poniżej:'),
            const SizedBox(height: 8),
            SignaturePad(controller: _controller),
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _controller.limitMessage == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _controller.limitMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ScanMessage(text: _error!, ok: false),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: BigButton(
                    key: const ValueKey('signature-clear'),
                    icon: Icons.delete_sweep_outlined,
                    label: 'Wyczyść',
                    tonal: true,
                    onPressed: () {
                      _controller.clear();
                      setState(() => _error = null);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BigButton(
                    key: const ValueKey('signature-save'),
                    icon: Icons.check,
                    label: 'Zapisz',
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<HandSignature?> captureSignature(
  BuildContext context, {
  required String role,
  required String name,
}) => Navigator.of(context).push<HandSignature>(
  MaterialPageRoute(
    builder: (_) => SignatureCaptureScreen(role: role, name: name),
  ),
);

/// One signature slot of a task: not signed / signed (with a preview) /
/// refused. [signature] is the wire form (§7); [onChanged] gets the new one
/// (or `null` when cleared).
class SignatureTile extends StatelessWidget {
  const SignatureTile({
    super.key,
    required this.role,
    required this.defaultName,
    required this.signature,
    required this.onChanged,
    this.canRefuse = false,
    this.optional = false,
  });

  final String role;
  final String defaultName;
  final Map<String, dynamic>? signature;
  final ValueChanged<Map<String, dynamic>?> onChanged;

  /// "Kierowca odmówił podpisu" (with a reason).
  final bool canRefuse;
  final bool optional;

  Future<void> _sign(BuildContext context) async {
    final name = (signature?['name'] as String?)?.trim().isNotEmpty == true
        ? signature!['name'] as String
        : defaultName;
    final result = await captureSignature(context, role: role, name: name);
    if (result != null) onChanged(result.toJson());
  }

  Future<void> _refuse(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _RefusalDialog(role: role),
    );
    if (text == null) return;
    onChanged(
      HandSignature.refusal(
        role: role,
        name: defaultName.isEmpty ? signatureRoleLabel(role) : defaultName,
        signedAt: DateTime.now().toUtc(),
        reason: text,
      ).toJson(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = signature;
    final refused = s != null && s['refused'] == true;
    final signed = s != null && !refused;
    final parsed = signed ? HandSignature.fromJson(s) : null;
    return Card(
      key: ValueKey('signature-$role'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  signed
                      ? Icons.check_circle
                      : refused
                      ? Icons.block
                      : Icons.edit_outlined,
                  color: signed
                      ? Colors.green.shade700
                      : refused
                      ? theme.colorScheme.error
                      : theme.colorScheme.outline,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${signatureRoleLabel(role)}${optional ? ' (opcjonalnie)' : ''}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (parsed != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  SignaturePreview(strokes: parsed.strokes),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(parsed.name, style: theme.textTheme.titleMedium),
                        Text(
                          'Podpisano ${formatDateTime(parsed.signedAt)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            if (refused) ...[
              const SizedBox(height: 8),
              Text(
                'Odmowa podpisu: ${s['refusalReason'] ?? ''}',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              const Text('Kierownik zdecyduje o zatwierdzeniu.'),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: ValueKey('sign-$role'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                  onPressed: () => _sign(context),
                  icon: const Icon(Icons.draw_outlined),
                  label: Text(signed ? 'Podpisz ponownie' : 'Podpisz'),
                ),
                if (canRefuse && !refused)
                  OutlinedButton.icon(
                    key: ValueKey('refuse-$role'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 56),
                      textStyle: theme.textTheme.titleMedium,
                    ),
                    onPressed: () => _refuse(context),
                    icon: const Icon(Icons.block),
                    label: Text('${signatureRoleLabel(role)} odmówił'),
                  ),
                if (s != null)
                  TextButton(
                    key: ValueKey('clear-$role'),
                    onPressed: () => onChanged(null),
                    child: const Text('Usuń podpis'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Kierowca odmówił podpisu": asks for the reason (required).
class _RefusalDialog extends StatefulWidget {
  const _RefusalDialog({required this.role});

  final String role;

  @override
  State<_RefusalDialog> createState() => _RefusalDialogState();
}

class _RefusalDialogState extends State<_RefusalDialog> {
  final _reason = TextEditingController();
  bool _empty = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('${signatureRoleLabel(widget.role)} odmówił podpisu'),
    content: TextField(
      key: const ValueKey('refusal-reason'),
      controller: _reason,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: 'Powód odmowy',
        errorText: _empty ? 'Podaj powód odmowy.' : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Anuluj'),
      ),
      FilledButton(
        key: const ValueKey('refusal-confirm'),
        onPressed: () {
          final text = _reason.text.trim();
          if (text.isEmpty) {
            setState(() => _empty = true);
            return;
          }
          Navigator.pop(context, text);
        },
        child: const Text('Zapisz odmowę'),
      ),
    ],
  );
}

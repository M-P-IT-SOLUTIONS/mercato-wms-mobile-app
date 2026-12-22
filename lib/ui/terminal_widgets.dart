import 'package:flutter/material.dart';

import '../features/scan/scanner_page.dart';

/// Big touch target for a warehouse terminal (64 dp high).
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tonal = false,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool tonal;

  /// Red outlined button (e.g. "Zgłoś problem").
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.titleLarge;
    final iconWidget = Icon(icon, size: 28);
    final text = Text(label, textAlign: TextAlign.center);
    if (destructive) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          textStyle: textStyle,
          foregroundColor: scheme.error,
          side: BorderSide(color: scheme.error),
        ),
        onPressed: onPressed,
        icon: iconWidget,
        label: text,
      );
    }
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(64),
      textStyle: textStyle,
    );
    return tonal
        ? FilledButton.tonalIcon(
            style: style,
            onPressed: onPressed,
            icon: iconWidget,
            label: text,
          )
        : FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: iconWidget,
            label: text,
          );
  }
}

/// Unambiguous OK (green, check) / error (red, cross) message.
class ScanMessage extends StatelessWidget {
  const ScanMessage({super.key, required this.text, required this.ok});

  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = ok ? Colors.green.shade100 : scheme.errorContainer;
    final fg = ok ? Colors.green.shade900 : scheme.onErrorContainer;
    return Container(
      key: ValueKey(ok ? 'scan-ok' : 'scan-error'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ok ? Icons.check_circle : Icons.cancel, color: fg, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Neutral / warning note (amber): something the operator should know.
class NoteBox extends StatelessWidget {
  const NoteBox({
    super.key,
    required this.text,
    this.icon = Icons.info_outline,
    this.warning = false,
  });

  final String text;
  final IconData icon;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = warning
        ? Colors.orange.shade100
        : scheme.surfaceContainerHighest;
    final fg = warning ? Colors.orange.shade900 : scheme.onSurface;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: fg)),
          ),
        ],
      ),
    );
  }
}

/// A finished step: "✓ Label: value".
class DoneTile extends StatelessWidget {
  const DoneTile(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Row(
      children: [
        Icon(Icons.check_circle, color: Colors.green.shade700),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    ),
  );
}

/// Numbered step indicator. Finished steps can be tapped to go back.
class StepBar extends StatelessWidget {
  const StepBar({
    super.key,
    required this.labels,
    required this.current,
    this.onTap,
  });

  final List<String> labels;
  final int current;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                key: ValueKey('step-$i'),
                onTap: onTap != null && i < current ? () => onTap!(i) : null,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: i < current
                          ? Colors.green.shade600
                          : i == current
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      foregroundColor: i <= current
                          ? Colors.white
                          : scheme.outline,
                      child: i < current
                          ? const Icon(Icons.check, size: 20)
                          : Text('${i + 1}'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: i == current ? FontWeight.w800 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Scan field of a terminal: a hardware reader types the code and presses
/// Enter; the camera and a "Zatwierdź" button are alternatives. The field is
/// cleared and focused again after every code.
class ScanInput extends StatefulWidget {
  const ScanInput({
    super.key,
    required this.name,
    required this.onCode,
    this.label = 'Kod (czytnik, klawiatura lub kamera)',
    this.cameraTitle = 'Skanuj kod',
    this.autofocus = true,
  });

  /// Field key is `scan-<name>`.
  final String name;
  final ValueChanged<String> onCode;
  final String label;
  final String cameraTitle;
  final bool autofocus;

  @override
  State<ScanInput> createState() => _ScanInputState();
}

class _ScanInputState extends State<ScanInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit(String raw) {
    final code = raw.trim();
    _controller.clear();
    widget.onCode(code);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  Future<void> _camera() async {
    final code = await scanCode(context, title: widget.cameraTitle);
    if (code == null || !mounted) return;
    _submit(code);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        key: ValueKey('scan-${widget.name}'),
        controller: _controller,
        focusNode: _focus,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.done,
        style: Theme.of(context).textTheme.headlineSmall,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: const Icon(Icons.qr_code_2),
        ),
        onSubmitted: _submit,
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: BigButton(
              icon: Icons.photo_camera_outlined,
              label: 'Kamera',
              tonal: true,
              onPressed: _camera,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: BigButton(
              key: ValueKey('scan-${widget.name}-ok'),
              icon: Icons.check,
              label: 'Zatwierdź',
              onPressed: () => _submit(_controller.text),
            ),
          ),
        ],
      ),
    ],
  );
}

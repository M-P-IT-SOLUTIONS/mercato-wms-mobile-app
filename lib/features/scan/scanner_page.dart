import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Full-screen camera scanner. Pops with the first scanned code.
class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key, this.title = 'Skanuj kod'});

  final String title;

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.qrCode,
      BarcodeFormat.dataMatrix,
    ],
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    final code = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    if (code.isEmpty) return;
    _done = true;
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      actions: [
        IconButton(
          icon: const Icon(Icons.flash_on),
          tooltip: 'Latarka',
          onPressed: _controller.toggleTorch,
        ),
      ],
    ),
    body: MobileScanner(
      controller: _controller,
      onDetect: _onDetect,
      errorBuilder: (context, error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Kamera jest niedostępna (${error.errorCode.name}).\n'
            'Wpisz kod ręcznie albo użyj czytnika.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

/// Opens the scanner and returns the code, or `null` when cancelled.
Future<String?> scanCode(BuildContext context, {String title = 'Skanuj kod'}) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ScannerPage(title: title)),
    );

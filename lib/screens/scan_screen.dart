import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/format.dart';
import '../core/pairing.dart';
import '../theme/tokens.dart';

/// Full-screen camera that returns the first valid OxiLytics pairing code.
/// Anything else (a URL, a Wi-Fi code) is ignored with a short hint, so the
/// user can keep pointing at the right screen.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanState();
}

class _ScanState extends State<ScanScreen> {
  final _ctrl = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false, _wrong = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture cap) {
    if (_done) return;
    for (final b in cap.barcodes) {
      final p = parsePairLink(b.rawValue);
      if (p != null) {
        _done = true;
        Navigator.of(context).pop(p);
        return;
      }
    }
    if (!_wrong && cap.barcodes.isNotEmpty) setState(() => _wrong = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(l.scanTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(tooltip: l.scanTorch, icon: const Icon(Icons.flashlight_on_outlined), onPressed: _ctrl.toggleTorch),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(fit: StackFit.expand, children: [
        MobileScanner(
          controller: _ctrl,
          onDetect: _onDetect,
          errorBuilder: (context, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                error.errorCode == MobileScannerErrorCode.permissionDenied ? l.scanNoPermission : l.scanUnavailable,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Brand.magenta, width: 3),
              ),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 48,
          child: SafeArea(
            child: Text(
              _wrong ? l.scanWrongCode : l.scanHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: _wrong ? Brand.amber : Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
        ),
      ]),
    );
  }
}

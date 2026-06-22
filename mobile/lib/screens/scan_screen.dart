import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../widgets/header.dart';
import 'scan_result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _busy = false;
  bool _torchOn = false;
  bool _manualMode = false;
  final _manualCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_manualMode) {
      _controller.start();
    }
  }

  Future<void> _handleCode(String code) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await context.read<AppState>().api.scan(code);
      await context.read<AppState>().refreshUser();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ScanResultScreen(result: result)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message),
        backgroundColor: EuroAquaTheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Scan failed: $e'),
        backgroundColor: EuroAquaTheme.error,
      ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onDetect(BarcodeCapture capture) {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final raw = barcodes.first.rawValue;
    if (raw != null && raw.isNotEmpty) _handleCode(raw);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EuroAquaTheme.bg,
      body: Column(
        children: [
          AppHeader(showBell: false),
          Expanded(
            child: _manualMode ? _buildManual() : _buildScanner(),
          ),
        ],
      ),
    );
  }

  Widget _buildScanner() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Scan QR Code',
              style: TextStyle(fontSize: 24, color: EuroAquaTheme.primary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Point your camera at the Euro Aqua\nQR code to earn rewards.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: EuroAquaTheme.muted, height: 1.5)),
          const SizedBox(height: 24),

          // Camera view
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 280, height: 280,
              child: Stack(
                children: [
                  MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                  ),
                  // Frame corners
                  Positioned.fill(child: CustomPaint(painter: _FramePainter())),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Tools
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _toolButton(
                _torchOn ? Icons.flash_on : Icons.flash_off,
                () async {
                  await _controller.toggleTorch();
                  setState(() => _torchOn = !_torchOn);
                },
              ),
              const SizedBox(width: 16),
              _toolButton(Icons.keyboard, () => setState(() => _manualMode = true)),
            ],
          ),
          const SizedBox(height: 16),

          if (_busy) const CircularProgressIndicator(),

          // Help
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.info_outline, size: 16, color: EuroAquaTheme.muted),
              SizedBox(width: 4),
              Text('Difficulty scanning? ', style: TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
              Text('📞 +91 83404 44913', style: TextStyle(fontSize: 12, color: EuroAquaTheme.primary, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManual() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 32),
          const Text('Manual Entry',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, color: EuroAquaTheme.primary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Enter the code printed on your Euro Aqua product.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: EuroAquaTheme.muted)),
          const SizedBox(height: 24),
          TextField(
            controller: _manualCtrl,
            decoration: const InputDecoration(
              labelText: 'Product Code',
              prefixIcon: Icon(Icons.qr_code),
              hintText: 'EA-RO-1000-XXXXXXXX',
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _busy
                ? null
                : () {
                    final code = _manualCtrl.text.trim();
                    if (code.isNotEmpty) _handleCode(code);
                  },
            child: _busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Submit Code'),
          ),
          TextButton(
            onPressed: () => setState(() => _manualMode = false),
            child: const Text('Back to scanner'),
          ),
        ],
      ),
    );
  }

  Widget _toolButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: EuroAquaTheme.lavenderBorder),
        ),
        child: Icon(icon, color: EuroAquaTheme.primary),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = EuroAquaTheme.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const len = 24.0;
    final w = size.width;
    final h = size.height;

    // Four corners
    canvas.drawLine(const Offset(0, 0), const Offset(len, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(0, len), paint);
    canvas.drawLine(Offset(w, 0), Offset(w - len, 0), paint);
    canvas.drawLine(Offset(w, 0), Offset(w, len), paint);
    canvas.drawLine(Offset(0, h), Offset(len, h), paint);
    canvas.drawLine(Offset(0, h), Offset(0, h - len), paint);
    canvas.drawLine(Offset(w, h), Offset(w - len, h), paint);
    canvas.drawLine(Offset(w, h), Offset(w, h - len), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';

class ScanResultScreen extends StatefulWidget {
  final ScanResult result;
  const ScanResultScreen({super.key, required this.result});

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scale = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: EuroAquaTheme.muted),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ScaleTransition(
                      scale: _scale,
                      child: Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5EE),
                          shape: BoxShape.circle,
                          border: Border.all(color: EuroAquaTheme.success, width: 2),
                        ),
                        child: const Icon(Icons.check, size: 40, color: EuroAquaTheme.success),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('SCAN SUCCESSFUL!',
                        style: TextStyle(color: EuroAquaTheme.success, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                    const SizedBox(height: 8),
                    Text(r.productName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    if (r.modelCode != null) ...[
                      const SizedBox(height: 4),
                      Text('Model: ${r.modelCode}',
                          style: const TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
                    ],
                    const SizedBox(height: 24),

                    FadeTransition(
                      opacity: _fade,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          gradient: EuroAquaTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.stars, color: Colors.white, size: 26),
                            const SizedBox(height: 6),
                            Text('+${r.points}',
                                style: const TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.w800)),
                            const Text('Points Earned', style: TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                            Text('≈ ₹${r.points} value',
                                style: const TextStyle(fontSize: 11, color: Colors.white60)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    FadeTransition(
                      opacity: _fade,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: EuroAquaTheme.lavenderBorder),
                        ),
                        child: Column(
                          children: [
                            _infoRow('Points Earned', '+${r.points}'),
                            const Divider(height: 1, color: EuroAquaTheme.lavenderBorder),
                            _infoRow('Total Points', '${r.user.points}'),
                            const Divider(height: 1, color: EuroAquaTheme.lavenderBorder),
                            _infoRow('Product Verified', '✓ Genuine', valueColor: EuroAquaTheme.success),
                            if (r.warranty != null) ...[
                              const Divider(height: 1, color: EuroAquaTheme.lavenderBorder),
                              _infoRow('Warranty', r.warranty!),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Scan Another'),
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

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: EuroAquaTheme.muted)),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: valueColor ?? EuroAquaTheme.onSurface)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart' hide QrCode;
import '../admin_state.dart';

/// Standalone QR Code Generator — not tied to a product.
/// Admin sets a label + point value, generates single-use QR tokens.
class QrGeneratorPage extends StatefulWidget {
  const QrGeneratorPage({super.key});
  @override
  State<QrGeneratorPage> createState() => _QrGeneratorPageState();
}

class _QrGeneratorPageState extends State<QrGeneratorPage> {
  final _labelCtrl = TextEditingController();
  final _pointsCtrl = TextEditingController(text: '10');
  final _countCtrl = TextEditingController(text: '10');

  List<Map<String, dynamic>> _generated = [];
  List<Map<String, dynamic>> _allQr = [];
  bool _loading = false;
  bool _generating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await context.read<AdminState>().api.adminGetQrCodes();
      _allQr = (data['qrCodes'] as List).cast<Map<String, dynamic>>();
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _generate() async {
    final label = _labelCtrl.text.trim();
    final points = int.tryParse(_pointsCtrl.text) ?? 0;
    final count = int.tryParse(_countCtrl.text) ?? 10;

    if (label.isEmpty) {
      setState(() => _error = 'Please enter a label');
      return;
    }
    if (points < 1) {
      setState(() => _error = 'Points value must be at least 1');
      return;
    }

    setState(() {
      _generating = true;
      _error = null;
    });

    try {
      final result = await context.read<AdminState>().api.adminGenerateStandaloneQr(
            label: label,
            pointsValue: points,
            count: count,
          );
      final codes = (result['qrCodes'] as List).cast<Map<String, dynamic>>();
      setState(() {
        _generated = codes;
      });
      await _loadExisting();
    } catch (e) {
      setState(() => _error = e.toString());
    }
    if (mounted) setState(() => _generating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('QR Code Generator', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text('Generate single-use QR codes. Each scan awards the set point value as cash (1 point = ₹1).',
                      style: TextStyle(fontSize: 13, color: EuroAquaTheme.muted)),
                  const SizedBox(height: 24),
                  // ── Generator form ──
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: EuroAquaTheme.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('New Batch', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _field('Label / Product Name', _labelCtrl, 'e.g. RO-Solution Grand Star')),
                            const SizedBox(width: 12),
                            Expanded(flex: 1, child: _field('Points (₹)', _pointsCtrl, '10', digits: true)),
                            const SizedBox(width: 12),
                            Expanded(flex: 1, child: _field('Count', _countCtrl, '10', digits: true)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_error != null)
                          Container(
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: EuroAquaTheme.error.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(_error!, style: const TextStyle(color: EuroAquaTheme.error, fontSize: 13)),
                          ),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _generating ? null : _generate,
                              icon: _generating
                                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : const Icon(Icons.qr_code_2, size: 18),
                              label: Text(_generating ? 'Generating...' : 'Generate QR Codes'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: EuroAquaTheme.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('${_generated.length} codes in last batch', style: const TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Generated preview ──
                  if (_generated.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text('Latest Generated Codes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _qrGrid(_generated),
                  ],

                  // ── All QR codes ──
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('All QR Codes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      TextButton.icon(
                        onPressed: _loadExisting,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Refresh'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _allQrTable(),
                ],
              ),
            ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint, {bool digits = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: EuroAquaTheme.muted)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: digits ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFB0B8C8)),
            filled: true,
            fillColor: const Color(0xFFF5F6FA),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: EuroAquaTheme.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _qrGrid(List<Map<String, dynamic>> codes) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: EuroAquaTheme.cardShadow,
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: codes.take(12).map((c) => _qrTile(c['token'] as String)).toList(),
      ),
    );
  }

  Widget _qrTile(String token) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE0E4EC)),
          ),
          child: QrImageView(
            data: token,
            version: QrVersions.auto,
            size: 90,
            backgroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 100,
          child: Text(
            token,
            style: const TextStyle(fontSize: 9, color: EuroAquaTheme.muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _allQrTable() {
    if (_allQr.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: EuroAquaTheme.cardShadow,
        ),
        child: const Center(child: Text('No QR codes generated yet.', style: TextStyle(color: EuroAquaTheme.muted))),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: EuroAquaTheme.cardShadow,
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1),
          1: FlexColumnWidth(2.5),
          2: FlexColumnWidth(2),
          3: FlexColumnWidth(1.2),
          4: FlexColumnWidth(1.2),
          5: FlexColumnWidth(1.5),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
            children: [
              _h('Status'), _h('Token'), _h('Label'), _h('Points'), _h('Scanned By'), _h('Created'),
            ],
          ),
          ..._allQr.take(50).map((q) => TableRow(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
                children: [
                  _statusCell(q['status'] as String? ?? 'active'),
                  _d(_short(q['token'] as String? ?? '-')),
                  _d(q['label'] as String? ?? '-'),
                  _d('₹${q['pointsValue'] ?? 0}'),
                  _d(q['scannedByUserId'] as String? ?? '-'),
                  _d(_fmt(q['createdAt'])),
                ],
              )),
        ],
      ),
    );
  }

  Widget _statusCell(String status) {
    final isScanned = status == 'scanned';
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: (isScanned ? EuroAquaTheme.error : EuroAquaTheme.success).withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          isScanned ? 'Scanned' : 'Active',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isScanned ? EuroAquaTheme.error : EuroAquaTheme.success,
          ),
        ),
      ),
    );
  }

  String _short(String t) => t.length > 22 ? '${t.substring(0, 22)}…' : t;

  Widget _h(String t) => Padding(
      padding: const EdgeInsets.all(12),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: EuroAquaTheme.muted)));
  Widget _d(String t) =>
      Padding(padding: const EdgeInsets.all(12), child: Text(t, style: const TextStyle(fontSize: 13)));

  String _fmt(dynamic d) {
    if (d == null) return '-';
    try {
      final dt = d is String ? DateTime.parse(d) : d as DateTime;
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '-';
    }
  }
}

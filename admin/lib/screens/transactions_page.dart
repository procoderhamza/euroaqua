import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../admin_state.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});
  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  List<Map<String, dynamic>> _scans = [];
  List<Map<String, dynamic>> _redemptions = [];
  bool _loading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final type = _filter == 'all' ? null : _filter;
      final data = await context.read<AdminState>().api.adminGetTransactions(type: type);
      _scans = (data['scans'] as List).cast<Map<String, dynamic>>();
      _redemptions = (data['redemptions'] as List).cast<Map<String, dynamic>>();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Widget _card({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: EuroAquaTheme.cardShadow,
      ),
      child: child,
    );
  }

  BoxDecoration get _rowBorder =>
      const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))));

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Transactions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                      Row(children: [
                        _filterChip('all', 'All'),
                        const SizedBox(width: 8),
                        _filterChip('scan', 'Scans'),
                        const SizedBox(width: 8),
                        _filterChip('redemption', 'Redemptions'),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_filter == 'all' || _filter == 'scan') ...[
                    const Text('Scans', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _card(
                      child: _scans.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('No scans yet.', style: TextStyle(color: EuroAquaTheme.muted)))
                          : Table(
                              columnWidths: const {
                                0: FlexColumnWidth(1.5),
                                1: FlexColumnWidth(2),
                                2: FlexColumnWidth(1),
                                3: FlexColumnWidth(1.5),
                              },
                              children: [
                                TableRow(
                                    decoration: BoxDecoration(
                                        border: Border(bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
                                    children: [_h('User'), _h('Product'), _h('Points'), _h('Date')]),
                                ..._scans.map((s) => TableRow(
                                    decoration: _rowBorder,
                                    children: [
                                      _d(s['userName'] ?? s['userPhone'] ?? '-'),
                                      _d(s['productName'] ?? s['qrCode']?['label'] ?? s['qrCode']?['product']?['name'] ?? 'Standalone QR'),
                                      _d('+${s['points']}'),
                                      _d(_fmt(s['createdAt'])),
                                    ])),
                              ],
                            ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (_filter == 'all' || _filter == 'redemption') ...[
                    const Text('Redemptions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _card(
                      child: _redemptions.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('No redemptions yet.', style: TextStyle(color: EuroAquaTheme.muted)))
                          : Table(
                              columnWidths: const {
                                0: FlexColumnWidth(1.5),
                                1: FlexColumnWidth(2),
                                2: FlexColumnWidth(1),
                                3: FlexColumnWidth(1.5),
                                4: FlexColumnWidth(1.5),
                              },
                              children: [
                                TableRow(
                                    decoration: BoxDecoration(
                                        border: Border(bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
                                    children: [
                                      _h('User'),
                                      _h('Reward'),
                                      _h('Points'),
                                      _h('Code'),
                                      _h('Date')
                                    ]),
                                ..._redemptions.map((r) => TableRow(
                                    decoration: _rowBorder,
                                    children: [
                                      _d(r['userName'] ?? r['userPhone'] ?? '-'),
                                      _d(r['rewardName'] ?? '-'),
                                      _d('-${r['pointsCost']}'),
                                      _d(r['code'] ?? '-'),
                                      _d(_fmt(r['createdAt'])),
                                    ])),
                              ],
                            ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _filterChip(String key, String label) {
    final active = _filter == key;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: EuroAquaTheme.primary,
      labelStyle: TextStyle(
          color: active ? Colors.white : EuroAquaTheme.muted, fontWeight: FontWeight.w600),
      onSelected: (_) {
        _filter = key;
        _load();
      },
    );
  }

  Widget _h(String t) => Padding(
      padding: const EdgeInsets.all(12),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: EuroAquaTheme.muted)));
  Widget _d(String t) =>
      Padding(padding: const EdgeInsets.all(12), child: Text(t, style: const TextStyle(fontSize: 13)));

  String _fmt(dynamic d) {
    if (d == null) return '-';
    try {
      final dt = d is String ? DateTime.parse(d) : d as DateTime;
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '-';
    }
  }
}

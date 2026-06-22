import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../admin_state.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _data = await context.read<AdminState>().api.getDashboard();
    } catch (_) {}
    setState(() => _loading = false);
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
                  const Text('Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 20),
                  _data == null
                      ? const Text('Failed to load dashboard data.', style: TextStyle(color: EuroAquaTheme.error))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _statCard('Total Users', '${_data!.stats.totalUsers}', Icons.people_outline, EuroAquaTheme.primary),
                                const SizedBox(width: 16),
                                _statCard('Total Scans', '${_data!.stats.totalScans}', Icons.qr_code_scanner, EuroAquaTheme.teal),
                                const SizedBox(width: 16),
                                _statCard('Parts Given', '${_data!.stats.totalRedemptions}', Icons.card_giftcard, EuroAquaTheme.success),
                                const SizedBox(width: 16),
                                _statCard('Pending', '${_data!.stats.pendingRedemptions}', Icons.pending_actions, EuroAquaTheme.purple),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: EuroAquaTheme.primary.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: EuroAquaTheme.primary.withOpacity(0.15)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.stars, color: EuroAquaTheme.primary, size: 20),
                                  const SizedBox(width: 8),
                                  Text('Points in Circulation: ${_data!.stats.totalPointsInCirculation}',
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: EuroAquaTheme.primary)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: EuroAquaTheme.cardShadow),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('This Week', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      _weekStat('New Users', '${_data!.stats.newUsersThisWeek}'),
                                      _weekStat('Scans', '${_data!.stats.scansThisWeek}'),
                                      _weekStat('Redemptions', '${_data!.stats.redemptionsThisWeek}'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text('Recent Scans', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            _recentScansTable(),
                            const SizedBox(height: 24),
                            const Text('Recent Redemptions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            _recentRedemptionsTable(),
                          ],
                        ),
                ],
              ),
            ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: EuroAquaTheme.cardShadow),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
          ],
        ),
      ),
    );
  }

  Widget _weekStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: EuroAquaTheme.primary)),
          Text(label, style: const TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
        ],
      ),
    );
  }

  Widget _recentScansTable() {
    final scans = _data!.recentTransactions.scans;
    if (scans.isEmpty) return const Text('No scans yet.', style: TextStyle(color: EuroAquaTheme.muted));
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: EuroAquaTheme.cardShadow),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(3), 2: FlexColumnWidth(2), 3: FlexColumnWidth(2)},
        children: [
          TableRow(decoration: BoxDecoration(border: Border(bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
            children: [
              _headerCell('User'), _headerCell('Product'), _headerCell('Points'), _headerCell('Date'),
            ]),
          ...scans.take(10).map((s) => TableRow(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
            children: [
              _dataCell(s['userName']?.toString() ?? s['user']?['phone']?.toString() ?? '-'),
              _dataCell(s['productName']?.toString() ?? '-'),
              _dataCell('+${s['points']}'),
              _dataCell(_fmtDate(s['createdAt'])),
            ],
          )),
        ],
      ),
    );
  }

  Widget _recentRedemptionsTable() {
    final redeems = _data!.recentTransactions.redemptions;
    if (redeems.isEmpty) return const Text('No redemptions yet.', style: TextStyle(color: EuroAquaTheme.muted));
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: EuroAquaTheme.cardShadow),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1.5), 3: FlexColumnWidth(1.5), 4: FlexColumnWidth(1.5)},
        children: [
          TableRow(decoration: BoxDecoration(border: Border(bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
            children: [
              _headerCell('User'), _headerCell('Spare Part'), _headerCell('Points'), _headerCell('Status'), _headerCell('Date'),
            ]),
          ...redeems.take(10).map((r) => TableRow(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
            children: [
              _dataCell(r['userName']?.toString() ?? r['user']?['phone']?.toString() ?? '-'),
              _dataCell(r['reward']?['name']?.toString() ?? '-'),
              _dataCell('-${r['pointsCost']}'),
              _statusCell(r['status']?.toString() ?? 'pending'),
              _dataCell(_fmtDate(r['createdAt'])),
            ],
          )),
        ],
      ),
    );
  }

  Widget _statusCell(String status) {
    final color = EuroAquaTheme.statusColor(status);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          _statusLabel(status),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
        ),
      ),
    );
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'approved': return 'Approved';
      case 'ready': return 'Ready';
      case 'picked_up': return 'Collected';
      case 'rejected': return 'Rejected';
      case 'pending': return 'Pending';
      default: return s;
    }
  }

  Widget _headerCell(String text) => Padding(padding: const EdgeInsets.all(12), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: EuroAquaTheme.muted)));
  Widget _dataCell(String text) => Padding(padding: const EdgeInsets.all(12), child: Text(text, style: const TextStyle(fontSize: 13)));

  String _fmtDate(dynamic d) {
    if (d == null) return '-';
    try {
      final dt = d is String ? DateTime.parse(d) : d as DateTime;
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '-';
    }
  }
}

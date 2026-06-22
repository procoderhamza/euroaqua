import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../admin_state.dart';

/// Admin Redemptions management — view and approve/reject customer spare part requests.
class RedemptionsPage extends StatefulWidget {
  const RedemptionsPage({super.key});
  @override
  State<RedemptionsPage> createState() => _RedemptionsPageState();
}

class _RedemptionsPageState extends State<RedemptionsPage> {
  List<Map<String, dynamic>> _redemptions = [];
  int _total = 0;
  bool _loading = true;
  String _filter = 'all';
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final status = _filter == 'all' ? null : _filter;
      final data = await context.read<AdminState>().api.adminGetRedemptions(status: status, page: _page);
      _redemptions = (data['redemptions'] as List).cast<Map<String, dynamic>>();
      _total = (data['total'] as num?)?.toInt() ?? 0;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _updateStatus(String id, String status, {String? notes}) async {
    try {
      await context.read<AdminState>().api.adminUpdateRedemptionStatus(id, status, notes: notes);
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: EuroAquaTheme.error),
        );
      }
    }
  }

  void _showRejectDialog(Map<String, dynamic> r) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reject Redemption', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reject ${r['rewardName'] ?? 'this request'}? Points will be refunded to the user.'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(r['id'] as String, 'rejected', notes: ctrl.text.isEmpty ? null : ctrl.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: EuroAquaTheme.error),
            child: const Text('Reject', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Spare Part Redemptions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                      Text('$_total total', style: const TextStyle(fontSize: 13, color: EuroAquaTheme.muted)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text('Manage customer spare part requests — approve, prepare, and track collection.',
                      style: TextStyle(fontSize: 13, color: EuroAquaTheme.muted)),
                  const SizedBox(height: 16),
                  // ── Filter chips ──
                  Wrap(
                    spacing: 8,
                    children: [
                      _chip('all', 'All'),
                      _chip('pending', 'Pending'),
                      _chip('approved', 'Approved'),
                      _chip('ready', 'Ready'),
                      _chip('picked_up', 'Collected'),
                      _chip('rejected', 'Rejected'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // ── Table ──
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: EuroAquaTheme.cardShadow,
                    ),
                    child: _redemptions.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: Text('No redemption requests found.', style: TextStyle(color: EuroAquaTheme.muted))),
                          )
                        : Table(
                            columnWidths: const {
                              0: FlexColumnWidth(1.5),
                              1: FlexColumnWidth(1.8),
                              2: FlexColumnWidth(1),
                              3: FlexColumnWidth(1),
                              4: FlexColumnWidth(1.2),
                              5: FlexColumnWidth(1.5),
                              6: FlexColumnWidth(2),
                            },
                            children: [
                              TableRow(
                                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
                                children: [
                                  _h('User'), _h('Spare Part'), _h('Points'), _h('Status'), _h('Code'), _h('Date'), _h('Actions'),
                                ],
                              ),
                              ..._redemptions.map((r) => TableRow(
                                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
                                    children: [
                                      _userCell(r),
                                      _d(r['rewardName']?.toString() ?? '-'),
                                      _d('-${r['pointsCost']}'),
                                      _statusCell(r['status']?.toString() ?? 'pending'),
                                      _d(r['code']?.toString() ?? '-'),
                                      _d(_fmt(r['createdAt'])),
                                      _actionsCell(r),
                                    ],
                                  )),
                            ],
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _chip(String key, String label) {
    final active = _filter == key;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: EuroAquaTheme.primary,
      labelStyle: TextStyle(color: active ? Colors.white : EuroAquaTheme.muted, fontWeight: FontWeight.w600),
      onSelected: (_) {
        _filter = key;
        _page = 1;
        _load();
      },
    );
  }

  Widget _userCell(Map<String, dynamic> r) {
    final name = r['userName'] as String? ?? r['userPhone'] as String? ?? 'Unknown';
    final phone = r['userPhone'] as String?;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          if (phone != null && phone != name)
            Text(phone, style: const TextStyle(fontSize: 11, color: EuroAquaTheme.muted)),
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

  Widget _actionsCell(Map<String, dynamic> r) {
    final status = r['status'] as String? ?? 'pending';
    return Padding(
      padding: const EdgeInsets.all(8),
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert, size: 18, color: EuroAquaTheme.muted),
        itemBuilder: (_) {
          final items = <PopupMenuItem<String>>[];
          if (status == 'pending') {
            items.add(const PopupMenuItem(value: 'approved', child: Text('✅ Approve')));
            items.add(const PopupMenuItem(value: 'rejected', child: Text('❌ Reject (Refund)')));
          }
          if (status == 'approved') {
            items.add(const PopupMenuItem(value: 'ready', child: Text('📦 Mark Ready for Pickup')));
          }
          if (status == 'ready') {
            items.add(const PopupMenuItem(value: 'picked_up', child: Text('✅ Mark Collected')));
          }
          if (status == 'rejected' || status == 'picked_up') {
            items.add(const PopupMenuItem(value: 'pending', child: Text('🔄 Reset to Pending')));
          }
          return items;
        },
        onSelected: (v) {
          if (v == 'rejected') {
            _showRejectDialog(r);
          } else {
            _updateStatus(r['id'] as String, v);
          }
        },
      ),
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

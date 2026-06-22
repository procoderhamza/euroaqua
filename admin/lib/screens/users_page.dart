import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../admin_state.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<User> _users = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  String _search = '';

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _load({String? search}) async {
    try { _users = await context.read<AdminState>().api.adminGetUsers(search: search ?? _search); } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _toggleBlock(String id) async {
    try { await context.read<AdminState>().api.adminToggleBlockUser(id); await _load(); } catch (e) { _showSnack('$e'); }
  }

  void _showAdjustPoints(String userId, String userName, int currentPoints) {
    final ctrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Adjust points for $userName\n(Current: $currentPoints)'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (+/-)', hintText: 'e.g. 500 or -200')),
          const SizedBox(height: 12),
          TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () async {
            final amt = int.tryParse(ctrl.text) ?? 0;
            final reason = reasonCtrl.text.trim();
            if (reason.isEmpty) return;
            try { await context.read<AdminState>().api.adminAdjustPoints(userId, amt, reason); Navigator.pop(ctx); await _load(); _showSnack('Points adjusted by $amt'); } catch (e) { _showSnack('$e'); }
          }, child: const Text('Apply')),
        ],
      ),
    );
  }

  void _showSnack(String msg) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating)); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: _loading ? const Center(child: CircularProgressIndicator()) : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Users', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          SizedBox(width: 300, child: TextField(
            controller: _searchCtrl,
            decoration: const InputDecoration(labelText: 'Search by phone or name', prefixIcon: Icon(Icons.search), suffixIcon: Icon(Icons.clear)),
            onSubmitted: (v) { _search = v; _load(search: v); },
          )),
          const SizedBox(height: 8),
          Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: EuroAquaTheme.cardShadow), child: Table(
            columnWidths: const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(1.5), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1), 4: IntrinsicColumnWidth(), 5: IntrinsicColumnWidth(), 6: IntrinsicColumnWidth()},
            children: [
              TableRow(decoration: BoxDecoration(border: Border(bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
                children: [_h('Phone'), _h('Name'), _h('Points'), _h('Scans'), _h(''), _h('Block'), _h('Adjust')]),
              ..._users.map((u) => TableRow(
                decoration: BoxDecoration(color: u.blocked ? const Color(0xFFFFF5F5) : Colors.white, border: Border(bottom: BorderSide(color: const Color(0xFFF0F0F0)))),
                children: [
                  _d(u.phone),
                  _d(u.name ?? '-'),
                  _d('${u.points}', bold: true),
                  _d('${u.totalScans}'),
                  _d(u.blocked ? '🚫' : '✅'),
                  Padding(padding: const EdgeInsets.all(8), child: InkWell(
                    onTap: () => _toggleBlock(u.id),
                    child: Icon(u.blocked ? Icons.lock_open : Icons.block, size: 18, color: u.blocked ? EuroAquaTheme.success : EuroAquaTheme.error),
                  )),
                  Padding(padding: const EdgeInsets.all(8), child: InkWell(
                    onTap: () => _showAdjustPoints(u.id, u.name ?? u.phone, u.points),
                    child: const Icon(Icons.tune, size: 18, color: EuroAquaTheme.primary),
                  )),
                ])),
            ],
          )),
        ]),
      ),
    );
  }

  Widget _h(String t) => Padding(padding: const EdgeInsets.all(12), child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: EuroAquaTheme.muted)));
  Widget _d(String t, {bool bold = false}) => Padding(padding: const EdgeInsets.all(12), child: Text(t, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w700 : FontWeight.normal, color: bold ? EuroAquaTheme.primary : null)));
}

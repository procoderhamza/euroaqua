import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../admin_state.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<User> _users = [];
  bool _usersLoaded = false;
  String? _selectedUserId;
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  bool _busy = false;
  bool _targetAll = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      _users = await context.read<AdminState>().api.adminGetNotifyUsers();
    } catch (_) {}
    if (mounted) setState(() => _usersLoaded = true);
  }

  Future<void> _send() async {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    if (title.isEmpty || body.isEmpty) return;
    setState(() => _busy = true);
    try {
      await context.read<AdminState>().api.adminSendNotification(
            title: title,
            body: body,
            userId: _targetAll ? null : _selectedUserId,
          );
      _titleCtrl.clear();
      _bodyCtrl.clear();
      _showSnack(_targetAll
          ? 'Broadcast sent to ${_users.length} users'
          : 'Notification sent to user');
    } catch (e) {
      _showSnack('$e');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifications', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Send offers and messages to customers via the app.',
                style: TextStyle(fontSize: 14, color: EuroAquaTheme.muted)),
            const SizedBox(height: 24),
            _card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Compose Notification',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),
                    Row(children: [
                      ChoiceChip(
                          label: const Text('Broadcast to all users'),
                          selected: _targetAll,
                          onSelected: (_) => setState(() => _targetAll = true)),
                      const SizedBox(width: 12),
                      ChoiceChip(
                          label: const Text('Specific user'),
                          selected: !_targetAll,
                          onSelected: (_) => setState(() => _targetAll = false)),
                    ]),
                    const SizedBox(height: 16),
                    if (!_targetAll) ...[
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Select user'),
                        initialValue: _selectedUserId,
                        items: _users
                            .map((u) => DropdownMenuItem(
                                  value: u.id,
                                  child: Text('${u.name ?? u.phone} (${u.phone})'),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedUserId = v),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(labelText: 'Title')),
                    const SizedBox(height: 12),
                    TextField(
                        controller: _bodyCtrl,
                        decoration: const InputDecoration(labelText: 'Message'),
                        maxLines: 3),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _send,
                        child: _busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Send Notification'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Customer Directory',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _card(
              child: !_usersLoaded
                  ? const Padding(
                      padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()))
                  : _users.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No customers yet.',
                              style: TextStyle(color: EuroAquaTheme.muted)))
                      : Table(
                          columnWidths: const {
                            0: FlexColumnWidth(1),
                            1: FlexColumnWidth(1),
                            2: FlexColumnWidth(1),
                          },
                          children: [
                            TableRow(
                                decoration: BoxDecoration(
                                    border: Border(
                                        bottom: BorderSide(color: EuroAquaTheme.lavenderBorder))),
                                children: [_h('Name'), _h('Phone'), _h('Joined')]),
                            ..._users.map((u) => TableRow(
                                decoration: const BoxDecoration(
                                    border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
                                children: [
                                  _d(u.name ?? '-'),
                                  _d(u.phone),
                                  _d(
                                      '${u.createdAt.day}/${u.createdAt.month}/${u.createdAt.year}'),
                                ])),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _h(String t) => Padding(
      padding: const EdgeInsets.all(12),
      child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: EuroAquaTheme.muted)));
  Widget _d(String t) =>
      Padding(padding: const EdgeInsets.all(12), child: Text(t, style: const TextStyle(fontSize: 13)));
}

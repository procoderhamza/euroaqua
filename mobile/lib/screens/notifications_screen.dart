import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../widgets/header.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final n = await context.read<AppState>().api.getNotifications();
      setState(() { _items = n; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EuroAquaTheme.bg,
      body: Column(
        children: [
          AppHeader(showBell: false),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await _load();
                await context.read<AppState>().refreshNotifications();
              },
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 200),
                          Icon(Icons.notifications_off_outlined, size: 64, color: EuroAquaTheme.muted),
                          SizedBox(height: 16),
                          Text('No notifications yet', textAlign: TextAlign.center, style: TextStyle(color: EuroAquaTheme.muted, fontSize: 16)),
                        ])
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final n = _items[i];
                            return GestureDetector(
                              onTap: () {
                                if (!n.isRead) {
                                  context.read<AppState>().api.markNotificationRead(n.id);
                                  setState(() => _items[i] = AppNotification(
                                    id: n.id, userId: n.userId, title: n.title, body: n.body,
                                    createdAt: n.createdAt, readAt: DateTime.now(),
                                  ));
                                  context.read<AppState>().refreshNotifications();
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: n.isRead ? Colors.white : EuroAquaTheme.lavender,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: EuroAquaTheme.lavenderBorder),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40, height: 40,
                                      decoration: BoxDecoration(color: EuroAquaTheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                      child: const Icon(Icons.campaign_outlined, color: EuroAquaTheme.primary, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(n.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                                          const SizedBox(height: 2),
                                          Text(n.body, style: const TextStyle(fontSize: 13, color: EuroAquaTheme.muted, height: 1.4)),
                                          const SizedBox(height: 6),
                                          Text(_timeAgo(n.createdAt), style: const TextStyle(fontSize: 11, color: EuroAquaTheme.outline)),
                                        ],
                                      ),
                                    ),
                                    if (!n.isRead)
                                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: EuroAquaTheme.primary, shape: BoxShape.circle)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

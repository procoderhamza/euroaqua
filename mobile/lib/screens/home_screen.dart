import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../widgets/header.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onScanTap;
  final VoidCallback onRewardsTap;
  final VoidCallback onNotificationsTap;
  const HomeScreen({super.key, required this.onScanTap, required this.onRewardsTap, required this.onNotificationsTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ActivityItem> _activity = [];
  bool _loadingActivity = true;

  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  Future<void> _loadActivity() async {
    try {
      final a = await context.read<AppState>().api.getActivity();
      if (mounted) setState(() { _activity = a; _loadingActivity = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingActivity = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;
    final points = user?.points ?? 0;
    return Scaffold(
      backgroundColor: EuroAquaTheme.bg,
      body: Column(
        children: [
          AppHeader(
            unreadCount: context.watch<AppState>().unreadCount,
            onBellTap: widget.onNotificationsTap,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await context.read<AppState>().refreshUser();
                await _loadActivity();
              },
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  // ── Hero balance card ──
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                    decoration: BoxDecoration(
                      gradient: EuroAquaTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: EuroAquaTheme.primary.withOpacity(0.35),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: const [
                                  Icon(Icons.stars, color: Colors.white, size: 14),
                                  SizedBox(width: 5),
                                  Text('Loyalty Points', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                                ],
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: widget.onRewardsTap,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: const [
                                    Icon(Icons.card_giftcard_outlined, color: EuroAquaTheme.primary, size: 13),
                                    SizedBox(width: 4),
                                    Text('Redeem', style: TextStyle(color: EuroAquaTheme.primary, fontSize: 12, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text('$points',
                            style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: Colors.white, height: 1)),
                        const SizedBox(height: 4),
                        Text('points available (1 pt = ₹1 value)',
                            style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.trending_up, color: Color(0xFFA8FFCC), size: 16),
                              const SizedBox(width: 6),
                              Text('+${user?.monthlyEarned ?? 0} points earned this month',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Scan CTA ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: GestureDetector(
                      onTap: widget.onScanTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: EuroAquaTheme.lavenderBorder),
                          boxShadow: EuroAquaTheme.cardShadow,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46, height: 46,
                              decoration: BoxDecoration(
                                gradient: EuroAquaTheme.tealGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Scan Product QR', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: EuroAquaTheme.onSurface)),
                                  SizedBox(height: 2),
                                  Text('Earn points & redeem for spare parts', style: TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, color: EuroAquaTheme.primary, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Stats row ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        _statCard('${user?.totalScans ?? 0}', 'Total Scans', Icons.qr_code_scanner_outlined),
                        const SizedBox(width: 10),
                        _statCard('$points', 'Points', Icons.stars_outlined),
                        const SizedBox(width: 10),
                        _statCard('₹$points', 'Value', Icons.card_giftcard_outlined),
                      ],
                    ),
                  ),

                  // ── Redeem spare parts banner ──
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEEF2FF), Color(0xFFF5F3FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: EuroAquaTheme.lavenderBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: EuroAquaTheme.purple.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.build, color: EuroAquaTheme.purple, size: 22),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Redeem for Spare Parts', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: EuroAquaTheme.onSurface)),
                              SizedBox(height: 2),
                              Text('Use your points to get water filter parts from our shop!', style: TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: EuroAquaTheme.purple, size: 16),
                      ],
                    ),
                  ),

                  // ── Recent activity ──
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                    child: Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: EuroAquaTheme.onSurface)),
                  ),
                  if (_loadingActivity)
                    const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: EuroAquaTheme.primary)))
                  else if (_activity.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(Icons.history, size: 40, color: EuroAquaTheme.outline.withOpacity(0.5)),
                          const SizedBox(height: 8),
                          const Text('No activity yet.\nScan a product to earn points!',
                              textAlign: TextAlign.center, style: TextStyle(color: EuroAquaTheme.muted, height: 1.5)),
                        ],
                      ),
                    )
                  else
                    ..._activity.take(6).map((a) => _activityRow(a)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: EuroAquaTheme.lavenderBorder),
        ),
        child: Column(
          children: [
            Icon(icon, color: EuroAquaTheme.primary, size: 18),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 17, color: EuroAquaTheme.primary, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: EuroAquaTheme.muted, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _activityRow(ActivityItem a) {
    final isEarn = a.points >= 0;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EuroAquaTheme.lavenderBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: (isEarn ? EuroAquaTheme.success : EuroAquaTheme.error).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(a.type == 'scan' ? Icons.qr_code_scanner : Icons.card_giftcard,
                color: isEarn ? EuroAquaTheme.success : EuroAquaTheme.error, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(_timeAgo(a.createdAt), style: const TextStyle(fontSize: 11, color: EuroAquaTheme.muted)),
              ],
            ),
          ),
          Text('${isEarn ? '+' : ''}${a.points.abs()} pts',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isEarn ? EuroAquaTheme.success : EuroAquaTheme.error)),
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

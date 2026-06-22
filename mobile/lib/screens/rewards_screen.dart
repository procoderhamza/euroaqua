import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../widgets/header.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  List<Reward> _rewards = [];
  bool _loading = true;
  bool _busy = false;
  String _selectedCategory = 'All';

  final _categories = ['All', 'Filters', 'Accessories', 'Services', 'Merchandise'];

  @override
  void initState() {
    super.initState();
    _loadRewards();
  }

  Future<void> _loadRewards() async {
    setState(() => _loading = true);
    try {
      final cat = _selectedCategory == 'All' ? null : _selectedCategory;
      final r = await context.read<AppState>().api.getRewards(category: cat);
      if (mounted) setState(() { _rewards = r; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _requestReward(Reward reward) async {
    final user = context.read<AppState>().user;
    if (user == null) return;

    if (user.points < reward.pointsCost) {
      _showSnackBar('You need ${reward.pointsCost} points. You have ${user.points}.', isError: true);
      return;
    }

    // Confirm dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Request Spare Part', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${reward.icon} ${reward.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            if (reward.description != null) ...[
              const SizedBox(height: 4),
              Text(reward.description!, style: const TextStyle(fontSize: 13, color: EuroAquaTheme.muted)),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EuroAquaTheme.lavender,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars, color: EuroAquaTheme.primary, size: 16),
                  const SizedBox(width: 8),
                  Text('${reward.pointsCost} points will be deducted', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text('The admin will review your request. Once approved, you can collect the spare part from the EuroAqua shop.',
                style: TextStyle(fontSize: 12, color: EuroAquaTheme.muted)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: EuroAquaTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Request', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      final result = await context.read<AppState>().api.redeem(reward.id);
      await context.read<AppState>().refreshUser();
      if (mounted) {
        setState(() => _busy = false);
        _showSuccessSheet(reward, result);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _showSnackBar(e.toString(), isError: true);
      }
    }
  }

  void _showSuccessSheet(Reward reward, RedeemResult result) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                gradient: EuroAquaTheme.tealGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text('Request Submitted!', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: EuroAquaTheme.onSurface)),
            const SizedBox(height: 8),
            Text('${reward.icon} ${reward.name}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: EuroAquaTheme.primary)),
            const SizedBox(height: 4),
            Text('Code: ${result.code}', style: const TextStyle(fontSize: 13, color: EuroAquaTheme.muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: EuroAquaTheme.lavender,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.info_outline, color: EuroAquaTheme.primary, size: 16),
                      SizedBox(width: 8),
                      Text('What happens next?', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('1. The admin will review your request.\n2. Once approved, you will get a notification.\n3. Visit the EuroAqua shop with your code to collect the spare part.',
                      style: TextStyle(fontSize: 12, color: EuroAquaTheme.muted, height: 1.6)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: EuroAquaTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? EuroAquaTheme.error : EuroAquaTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().user;
    final points = user?.points ?? 0;

    return Scaffold(
      backgroundColor: EuroAquaTheme.bg,
      body: Column(
        children: [
          AppHeader(showBell: false),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await context.read<AppState>().refreshUser();
                await _loadRewards();
              },
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  // ── Points balance card ──
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: EuroAquaTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(color: EuroAquaTheme.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('YOUR POINTS',
                            style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                        const SizedBox(height: 8),
                        Text('$points',
                            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 6),
                        Row(
                          children: const [
                            Icon(Icons.card_giftcard, color: Color(0xFFFCD34D), size: 14),
                            SizedBox(width: 4),
                            Text('Redeem for spare parts at EuroAqua shop',
                                style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Category filter ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _categories.map((cat) {
                          final active = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () {
                                _selectedCategory = cat;
                                _loadRewards();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: active ? EuroAquaTheme.primary : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: active ? EuroAquaTheme.primary : EuroAquaTheme.lavenderBorder),
                                ),
                                child: Text(cat,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: active ? Colors.white : EuroAquaTheme.muted,
                                    )),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── Rewards grid ──
                  if (_loading)
                    const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator(color: EuroAquaTheme.primary)))
                  else if (_rewards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 48, color: EuroAquaTheme.outline.withOpacity(0.4)),
                          const SizedBox(height: 12),
                          const Text('No spare parts available right now.', style: TextStyle(color: EuroAquaTheme.muted, fontSize: 14)),
                          const SizedBox(height: 4),
                          const Text('Check back soon!', style: TextStyle(color: EuroAquaTheme.muted, fontSize: 12)),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: _rewards.length,
                        itemBuilder: (context, index) => _rewardCard(_rewards[index]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardCard(Reward reward) {
    final canAfford = (context.read<AppState>().user?.points ?? 0) >= reward.pointsCost;
    final busy = _busy;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EuroAquaTheme.lavenderBorder),
        boxShadow: EuroAquaTheme.cardShadow,
      ),
      child: Column(
        children: [
          // Icon area
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: EuroAquaTheme.lavender.withOpacity(0.6),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(reward.icon, style: const TextStyle(fontSize: 36)),
                  const SizedBox(height: 4),
                  if (reward.popular)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: EuroAquaTheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Popular', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: EuroAquaTheme.primary)),
                    ),
                ],
              ),
            ),
          ),
          // Details
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reward.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: EuroAquaTheme.onSurface), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  if (reward.description != null)
                    Text(reward.description!, style: const TextStyle(fontSize: 10, color: EuroAquaTheme.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${reward.pointsCost} pts', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: EuroAquaTheme.primary)),
                          Text('≈ ₹${reward.pointsCost}', style: const TextStyle(fontSize: 10, color: EuroAquaTheme.muted)),
                        ],
                      ),
                      GestureDetector(
                        onTap: canAfford && !busy ? () => _requestReward(reward) : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: canAfford && !busy ? EuroAquaTheme.buttonGradient : null,
                            color: canAfford && !busy ? null : EuroAquaTheme.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('Request', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: canAfford && !busy ? Colors.white : EuroAquaTheme.outline)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

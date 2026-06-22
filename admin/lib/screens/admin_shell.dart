import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:provider/provider.dart';
import '../admin_state.dart';
import 'dashboard_page.dart';
import 'qr_generator_page.dart';
import 'users_page.dart';
import 'transactions_page.dart';
import 'redemptions_page.dart';
import 'notifications_page.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    final page = context.select<AdminState, String>((s) => s.selectedPage);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Row(
        children: [
          _Sidebar(onSelect: (p) => context.read<AdminState>().selectPage(p), selected: page),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(12)),
              child: _buildPage(page),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(String page) {
    switch (page) {
      case 'dashboard': return const DashboardPage();
      case 'qr': return const QrGeneratorPage();
      case 'users': return const UsersPage();
      case 'transactions': return const TransactionsPage();
      case 'redemptions': return const RedemptionsPage();
      case 'notifications': return const NotificationsPage();
      default: return const DashboardPage();
    }
  }
}

class _Sidebar extends StatelessWidget {
  final ValueChanged<String> onSelect;
  final String selected;

  const _Sidebar({required this.onSelect, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F1E47), Color(0xFF1E3A8A)],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                EuroAquaTheme.logo(size: 40),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EURO AQUA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.5)),
                    Text('Admin Panel', style: TextStyle(fontSize: 11, color: Color(0xFF9DB4D6))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          ..._menuItems.map((m) => _menuItem(m.icon, m.label, m.key, m.key == selected, onSelect)),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: OutlinedButton.icon(
              onPressed: () => context.read<AdminState>().logout(),
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF93C5FD),
                side: const BorderSide(color: Color(0xFF93C5FD)),
                minimumSize: const Size.fromHeight(44),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, String key, bool active, ValueChanged<String> onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        onTap: () => onTap(key),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: active ? const Color(0xFF1E3A8A) : const Color(0xFF9DB4D6)),
              const SizedBox(width: 12),
              Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: active ? const Color(0xFF1E3A8A) : Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String key;
  const _MenuItem(this.icon, this.label, this.key);
}

const _menuItems = [
  _MenuItem(Icons.dashboard_outlined, 'Dashboard', 'dashboard'),
  _MenuItem(Icons.people_outline, 'User Management', 'users'),
  _MenuItem(Icons.qr_code_2, 'QR Generator', 'qr'),
  _MenuItem(Icons.receipt_long_outlined, 'Transactions', 'transactions'),
  _MenuItem(Icons.card_giftcard_outlined, 'Redemptions', 'redemptions'),
  _MenuItem(Icons.campaign_outlined, 'Notifications', 'notifications'),
];

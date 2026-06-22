import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'app_state.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/rewards_screen.dart';
import 'screens/about_screen.dart';
import 'screens/notifications_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EuroAquaApp());
}

class EuroAquaApp extends StatelessWidget {
  const EuroAquaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Euro Aqua',
        debugShowCheckedModeBanner: false,
        theme: EuroAquaTheme.light.copyWith(
          textTheme: GoogleFonts.hankenGroteskTextTheme(Theme.of(context).textTheme),
        ),
        home: const _AppShell(),
      ),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Show login if not authenticated
    if (!appState.isLoggedIn && !appState.loading) {
      return const LoginScreen();
    }

    // Loading splash
    if (appState.loading) {
      return Scaffold(
        backgroundColor: EuroAquaTheme.bg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EuroAquaTheme.logo(size: 80),
              const SizedBox(height: 16),
              const CircularProgressIndicator(color: EuroAquaTheme.primary),
            ],
          ),
        ),
      );
    }

    // Build screens
    final screens = <Widget>[
      HomeScreen(
        onScanTap: () => _goTo(1),
        onRewardsTap: () => _goTo(2),
        onNotificationsTap: _openNotifications,
      ),
      const ScanScreen(),
      const RewardsScreen(),
      const AboutScreen(),
    ];

    return Scaffold(
      backgroundColor: EuroAquaTheme.bg,
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: EuroAquaTheme.primary.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _tabItem(Icons.home_outlined, Icons.home, 'Home', 0),
                _tabItem(Icons.qr_code_scanner_outlined, Icons.qr_code_scanner, 'Scan', 1, elevated: true),
                _tabItem(Icons.card_giftcard_outlined, Icons.card_giftcard, 'Rewards', 2),
                _tabItem(Icons.info_outline, Icons.info, 'About', 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabItem(IconData icon, IconData activeIcon, String label, int index, {bool elevated = false}) {
    final active = _tab == index;
    if (elevated) {
      return GestureDetector(
        onTap: () => _goTo(index),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 64,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: EuroAquaTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: EuroAquaTheme.primary.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(active ? activeIcon : icon, size: 24, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: active ? EuroAquaTheme.primary : EuroAquaTheme.muted)),
            ],
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: () => _goTo(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, size: 22, color: active ? EuroAquaTheme.primary : EuroAquaTheme.muted),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: active ? EuroAquaTheme.primary : EuroAquaTheme.muted)),
          ],
        ),
      ),
    );
  }

  void _goTo(int tab) => setState(() => _tab = tab);

  void _openNotifications() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
  }
}

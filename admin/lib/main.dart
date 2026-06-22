import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'admin_state.dart';
import 'screens/admin_login.dart';
import 'screens/admin_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EuroAquaAdminApp());
}

class EuroAquaAdminApp extends StatelessWidget {
  const EuroAquaAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AdminState(),
      child: MaterialApp(
        title: 'EuroAqua Admin',
        debugShowCheckedModeBanner: false,
        theme: EuroAquaTheme.light.copyWith(
          textTheme: GoogleFonts.hankenGroteskTextTheme(Theme.of(context).textTheme),
        ),
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();

    if (state.loading) {
      return Scaffold(
        backgroundColor: EuroAquaTheme.bg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EuroAquaTheme.logo(size: 64),
              const SizedBox(height: 16),
              const CircularProgressIndicator(color: EuroAquaTheme.primary),
            ],
          ),
        ),
      );
    }

    if (!state.isLoggedIn) {
      return const AdminLogin();
    }

    return const AdminShell();
  }
}

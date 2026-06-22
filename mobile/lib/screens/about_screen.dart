import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EuroAquaTheme.bg,
      body: Column(
        children: [
          AppHeader(showBell: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                // Hero
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: EuroAquaTheme.lavender,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EuroAquaTheme.lavenderBorder),
                  ),
                  child: Column(
                    children: const [
                      Text('HIGH-PRECISION HYDRATION',
                          style: TextStyle(fontSize: 11, color: EuroAquaTheme.primary, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                      SizedBox(height: 8),
                      Text('Engineering Pure\nClarity',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 28, color: EuroAquaTheme.primaryDark, fontWeight: FontWeight.w700, height: 1.4)),
                      SizedBox(height: 8),
                      Text('Setting clinical standards for residential and industrial water filtration through scientific rigor.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: EuroAquaTheme.muted, height: 1.5)),
                    ],
                  ),
                ),

                _infoCard(
                  icon: Icons.flag_outlined,
                  title: 'Our Mission',
                  body: 'To deliver uncompromised water purity through advanced engineering and transparent filtration technology, ensuring every drop meets the highest hydration standards.',
                ),
                _infoCard(
                  icon: Icons.visibility_outlined,
                  title: 'Our Vision',
                  body: 'Pioneering a global standard where technical excellence in water management is accessible, reliable, and fundamentally essential for human health and industrial growth.',
                ),

                // Scientific rigor
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text('Scientific Rigor', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EuroAquaTheme.lavenderBorder),
                  ),
                  child: Column(
                    children: [
                      _rigorItem(Icons.science_outlined, 'Filtration Technology',
                          'Multi-stage reverse osmosis and carbon filtration units engineered for total dissolved solids (TDS) precision.'),
                      const Divider(height: 1, color: EuroAquaTheme.lavenderBorder),
                      _rigorItem(Icons.verified_outlined, 'Hydration Standards',
                          'Every system complies with ISO 9001 and international safety protocols for crystalline water quality.'),
                    ],
                  ),
                ),

                // Stats
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _stat('10+', 'Years Experience'),
                      const SizedBox(width: 10),
                      _stat('50K+', 'Happy Customers'),
                      const SizedBox(width: 10),
                      _stat('ISO\n9001', 'Certified'),
                    ],
                  ),
                ),

                // Contact
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [EuroAquaTheme.primary, EuroAquaTheme.primaryDark]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Get In Touch', style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      const Text('Expert consultation for your residential or industrial filtration needs.',
                          style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.4)),
                      const SizedBox(height: 16),
                      _contactRow(Icons.phone, '+91 83404 44913', () => launchUrl(Uri.parse('tel:+918340444913'))),
                      const SizedBox(height: 8),
                      _contactRow(Icons.email_outlined, 'support@euroaqua.com', () => launchUrl(Uri.parse('mailto:support@euroaqua.com'))),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => launchUrl(Uri.parse('https://euroaquawatersolutions.com')),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Text('Visit Our Website →'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({required IconData icon, required String title, required String body}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EuroAquaTheme.lavenderBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: EuroAquaTheme.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(body, style: const TextStyle(fontSize: 14, color: EuroAquaTheme.muted, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rigorItem(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: EuroAquaTheme.lavender,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: EuroAquaTheme.lavenderBorder),
            ),
            child: Icon(icon, color: EuroAquaTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, color: EuroAquaTheme.primary, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(fontSize: 13, color: EuroAquaTheme.muted, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EuroAquaTheme.lavenderBorder),
        ),
        child: Column(
          children: [
            Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, color: EuroAquaTheme.primary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: EuroAquaTheme.muted)),
          ],
        ),
      ),
    );
  }

  Widget _contactRow(IconData icon, String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

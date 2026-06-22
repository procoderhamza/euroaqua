import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Shared EuroAqua brand theme — used by both mobile and admin apps.
/// Colors extracted from the real euroaquawatersolutions.com website.
class EuroAquaTheme {
  // ── Brand colors (from real website) ─────────────────────────
  static const Color primary = Color(0xFF1E3A8A);          // deep blue — "EURO" text, logo icon
  static const Color primaryDark = Color(0xFF0F2755);     // darker navy
  static const Color primaryLight = Color(0xFF2563EB);    // vibrant blue — "AQUA" text
  static const Color accentBlue = Color(0xFF60A5FA);      // light sky blue — gradient end
  static const Color teal = Color(0xFF005A7A);            // teal from banners
  static const Color tealDark = Color(0xFF003D52);        // dark teal
  static const Color purple = Color(0xFF4C1D95);           // dark purple — tagline "Health Comes First"
  static const Color purpleLight = Color(0xFF7C3AED);      // lighter purple accent

  // ── Surface colors ─────────────────────────────────────────
  static const Color lavender = Color(0xFFF0F4FF);
  static const Color lavenderBorder = Color(0xFFD0D8F0);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color bgLow = Color(0xFFF1F5F9);
  static const Color surface = Color(0xFFE2E8F0);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);
  static const Color outline = Color(0xFF94A3B8);
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);

  // ── Gradients ──────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, primaryLight],
  );

  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [tealDark, teal],
  );

  static const LinearGradient purpleBlueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [purple, primaryLight],
  );

  static LinearGradient buttonGradient = const LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, primaryLight],
  );

  // ── ThemeData ────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          secondary: primaryLight,
          surface: Colors.white,
          error: error,
          onSurface: onSurface,
        ),
        scaffoldBackgroundColor: bg,
        fontFamily: 'HankenGrotesk',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: onSurface,
          elevation: 0,
          centerTitle: false,
          scrolledUnderElevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: lavenderBorder),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: lavender,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: lavenderBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: lavenderBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryLight, width: 1.5),
          ),
        ),
      );

  // ── Shadows ─────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.06),
          offset: const Offset(0, 4),
          blurRadius: 16,
        ),
        BoxShadow(
          color: const Color(0xFF1E3A8A).withValues(alpha: 0.03),
          offset: const Offset(0, 8),
          blurRadius: 32,
        ),
      ];

  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.12),
          offset: const Offset(0, 8),
          blurRadius: 24,
        ),
        BoxShadow(
          color: primaryLight.withValues(alpha: 0.06),
          offset: const Offset(0, 16),
          blurRadius: 48,
        ),
      ];

  // ── Glassmorphism helpers ──────────────────────────────────
  static BoxDecoration glassBox({Color? color, double radius = 16}) {
    return BoxDecoration(
      color: color ?? Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
      boxShadow: cardShadow,
    );
  }

  static BoxDecoration glassBoxDark({double radius = 16}) {
    return BoxDecoration(
      color: primary.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.3),
          offset: const Offset(0, 8),
          blurRadius: 24,
        ),
      ],
    );
  }

  // ── Water Droplet Logo ────────────────────────────────────
  /// Reusable logo widget — water droplet icon inside a rounded square,
  /// matching the real euroaquawatersolutions.com logo design:
  /// deep blue rounded square with a stylised water/triangle + wave icon.
  static Widget logo({double size = 40, Color? color}) {
    final c = color ?? primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c, c == primary ? primaryLight : c],
        ),
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.3),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _WaterDropPainter(color: Colors.white),
      ),
    );
  }

  /// Full logo with text: icon + "EURO AQUA" + optional tagline.
  static Widget logoFull({
    double iconSize = 42,
    double? fontSize,
    bool showTagline = true,
    Color? textColor,
    MainAxisAlignment alignment = MainAxisAlignment.start,
  }) {
    final tc = textColor ?? primary;
    return Row(
      mainAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        logo(size: iconSize),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: fontSize ?? (iconSize * 0.38),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: tc,
                ),
                children: const [
                  TextSpan(text: 'EURO '),
                  TextSpan(
                    text: 'AQUA',
                    style: TextStyle(
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ),
            if (showTagline)
              Text(
                'Health Comes First',
                style: TextStyle(
                  fontSize: (fontSize ?? (iconSize * 0.38)) * 0.6,
                  fontWeight: FontWeight.w500,
                  color: purple,
                  letterSpacing: 0.3,
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ── Decorative helpers ─────────────────────────────────────
  /// Creates a circular shimmer decoration for premium card headers.
  static BoxDecoration gradientDecoration({
    required LinearGradient gradient,
    double radius = 16,
  }) {
    return BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: elevatedShadow,
    );
  }

  /// Status badge colors for redemption / scan states.
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'success':
      case 'approved':
      case 'picked_up':
        return success;
      case 'pending':
      case 'processing':
        return warning;
      case 'failed':
      case 'rejected':
        return error;
      case 'ready':
        return primary;
      default:
        return muted;
    }
  }
}

// ── Water Drop Custom Painter ─────────────────────────────────
/// Draws a stylised water droplet with a wave line inside,
/// inspired by the euroaquawatersolutions.com logo icon.
class _WaterDropPainter extends CustomPainter {
  final Color color;
  _WaterDropPainter({this.color = Colors.white});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final r = size.width * 0.18;

    // Water droplet shape using bezier curves
    final dropPath = Path();
    dropPath.moveTo(cx, size.height * 0.18); // top of droplet
    dropPath.cubicTo(
      cx + r * 1.4, size.height * 0.35,
      cx + r * 1.5, size.height * 0.55,
      cx, size.height * 0.78, // bottom of droplet
    );
    dropPath.cubicTo(
      cx - r * 1.5, size.height * 0.55,
      cx - r * 1.4, size.height * 0.35,
      cx, size.height * 0.18,
    );
    dropPath.close();
    canvas.drawPath(dropPath, paint);

    // Three small wave lines inside the droplet (from the real logo)
    final wavePaint = Paint()
      ..color = color == Colors.white
          ? const Color(0xFF1E3A8A).withValues(alpha: 0.35)
          : Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, size.width * 0.035)
      ..strokeCap = StrokeCap.round;

    final waveY = size.height * 0.50;
    final waveW = size.width * 0.14;
    for (int i = 0; i < 3; i++) {
      final y = waveY + i * (size.width * 0.10);
      final path = Path();
      path.moveTo(cx - waveW, y);
      path.quadraticBezierTo(cx - waveW * 0.4, y - waveW * 0.5, cx, y);
      path.quadraticBezierTo(cx + waveW * 0.4, y - waveW * 0.5, cx + waveW, y);
      canvas.drawPath(path, wavePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaterDropPainter oldDelegate) => color != oldDelegate.color;
}

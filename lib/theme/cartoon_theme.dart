import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CartoonTheme {
  // ── Colors ────────────────────────────────────────────────────────────────
  static const Color feltGreen = Color(0xFF1B5E20);
  static const Color feltGreenLight = Color(0xFF2E7D32);
  static const Color feltGreenDark = Color(0xFF0A3D12);

  static const Color tableBorder = Color(0xFF8B6914);
  static const Color tableGold = Color(0xFFFFC107);
  static const Color tableGoldLight = Color(0xFFFFD54F);

  static const Color cardWhite = Color(0xFFFFFDE7);
  static const Color cardRed = Color(0xFFD32F2F);
  static const Color cardBlack = Color(0xFF212121);
  static const Color cardOutline = Color(0xFF000000);

  static const Color buttonHit = Color(0xFF43A047);
  static const Color buttonStand = Color(0xFFE53935);
  static const Color buttonDouble = Color(0xFF1E88E5);
  static const Color buttonSplit = Color(0xFF8E24AA);
  static const Color buttonSurrender = Color(0xFF757575);
  static const Color buttonInsurance = Color(0xFFFF8F00);

  static const Color chipRed = Color(0xFFD32F2F);
  static const Color chipBlue = Color(0xFF1565C0);
  static const Color chipGreen = Color(0xFF2E7D32);
  static const Color chipBlack = Color(0xFF212121);
  static const Color chipPurple = Color(0xFF6A1B9A);
  static const Color chipYellow = Color(0xFFF57F17);

  static const Color dealerSkin = Color(0xFFFFCCBC);
  static const Color dealerShirt = Color(0xFF1A237E);
  static const Color dealerHat = Color(0xFF212121);
  static const Color dealerBowTie = Color(0xFFD32F2F);
  static const Color speechBubble = Color(0xFFFFF9C4);

  static const Color positiveGreen = Color(0xFF00C853);
  static const Color negativeRed = Color(0xFFFF1744);
  static const Color neutralGray = Color(0xFF9E9E9E);
  static const Color warningOrange = Color(0xFFFF6D00);
  static const Color deviationPurple = Color(0xFFAA00FF);

  // ── Shadows ───────────────────────────────────────────────────────────────
  static List<BoxShadow> cartoonShadow({
    Color color = Colors.black,
    double offset = 4,
    double blur = 0,
  }) =>
      [
        BoxShadow(
          color: color.withOpacity(0.8),
          offset: Offset(offset, offset),
          blurRadius: blur,
        ),
      ];

  static List<BoxShadow> cardShadow() => [
        const BoxShadow(
          color: Colors.black54,
          offset: Offset(3, 3),
          blurRadius: 6,
        ),
      ];

  static List<BoxShadow> buttonShadow(Color color) => [
        BoxShadow(
          color: color.withOpacity(0.6),
          offset: const Offset(0, 6),
          blurRadius: 0,
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.4),
          offset: const Offset(2, 8),
          blurRadius: 4,
        ),
      ];

  // ── Text Styles ───────────────────────────────────────────────────────────
  static TextStyle cartoonTitle({double size = 28, Color color = Colors.white}) =>
      GoogleFonts.bangers(
        fontSize: size,
        color: color,
        letterSpacing: 2,
        shadows: [
          Shadow(
            color: Colors.black.withOpacity(0.8),
            offset: const Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      );

  static TextStyle cartoonBody({double size = 16, Color color = Colors.white}) =>
      GoogleFonts.fredoka(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w500,
      );

  static TextStyle cartoonLabel({double size = 14, Color color = Colors.white}) =>
      GoogleFonts.fredoka(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w600,
      );

  static TextStyle cardRankStyle({required bool isRed, double size = 22}) =>
      TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: isRed ? cardRed : cardBlack,
        height: 1.0,
      );

  // ── Decorations ───────────────────────────────────────────────────────────
  static BoxDecoration feltDecoration() => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [feltGreenLight, feltGreen, feltGreenDark],
        ),
      );

  static BoxDecoration tableDecoration() => BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [feltGreenLight, feltGreen, feltGreenDark],
        ),
        border: Border.all(color: tableBorder, width: 4),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          const BoxShadow(
            color: Colors.black54,
            offset: Offset(4, 8),
            blurRadius: 12,
          ),
        ],
      );

  static BoxDecoration cartoonButton({required Color color}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: buttonShadow(color),
      );

  static BoxDecoration chipDecoration(Color color) => BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: cartoonShadow(color: Colors.black, offset: 3),
      );

  // ── Theme data ────────────────────────────────────────────────────────────
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.dark(
          primary: tableGold,
          secondary: buttonHit,
          surface: feltGreenDark,
          onPrimary: Colors.black,
          onSecondary: Colors.white,
        ),
        scaffoldBackgroundColor: feltGreenDark,
        textTheme: GoogleFonts.fredokaTextTheme(
          ThemeData.dark().textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: feltGreenDark,
          foregroundColor: tableGold,
          titleTextStyle: cartoonTitle(size: 22, color: tableGold),
          elevation: 0,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: feltGreenDark,
          selectedItemColor: tableGold,
          unselectedItemColor: Colors.white54,
        ),
      );
}

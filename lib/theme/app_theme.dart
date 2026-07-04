import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Core Brand Colors ──────────────────────────────────────────────────
  static const Color gold = Color(0xFFE8A020);
  static const Color goldDark = Color(0xFFCC8A10);
  static const Color goldLight = Color(0xFFF5B830);
  static const Color green = Color(0xFF2E7D32);
  static const Color success = Color(0xFF4CAF50);
  static const Color danger = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFF9800);

  // ── Light Theme ────────────────────────────────────────────────────────
  static const Color bgLight = Color(0xFFFAFAFA);
  static const Color bgWhite = Color(0xFFFFFFFF);
  static const Color bgInput = Color(0xFFF5F5F5);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textMed = Color(0xFF444444);
  static const Color textMuted = Color(0xFF888888);
  static const Color textLight = Color(0xFFBBBBBB);

  // ── Dark Theme ─────────────────────────────────────────────────────────
  static const Color darkBg = Color(0xFF0D3B47);
  static const Color darkBg2 = Color(0xFF092D38);
  static const Color darkCard = Color(0xFF0F4455);
  static const Color darkCard2 = Color(0xFF134F63);
  static const Color darkMuted = Color(0xFF88A0A8);
  static const Color darkDivider = Color(0xFF1E3A45);

  // ── Gradients ──────────────────────────────────────────────────────────
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF5B830), Color(0xFFE8A020)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A5068), Color(0xFF092D38)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static const RadialGradient darkRadial = RadialGradient(
    center: Alignment(0, -0.3),
    radius: 1.4,
    colors: [Color(0xFF1A5068), Color(0xFF092D38)],
  );
  static const LinearGradient promoBg = LinearGradient(
    colors: [Color(0xFFFFF8E1), Color(0xFFFFF3CC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Text Styles ────────────────────────────────────────────────────────
  static TextStyle heading1({Color color = textDark}) => GoogleFonts.poppins(
      fontSize: 28, fontWeight: FontWeight.w900, color: color);
  static TextStyle heading2({Color color = textDark}) => GoogleFonts.poppins(
      fontSize: 22, fontWeight: FontWeight.w800, color: color);
  static TextStyle heading3({Color color = textDark}) => GoogleFonts.poppins(
      fontSize: 18, fontWeight: FontWeight.w700, color: color);
  static TextStyle body({Color color = textMed, double size = 14}) =>
      GoogleFonts.poppins(fontSize: size, color: color);
  static TextStyle bodyBold({Color color = textDark, double size = 14}) =>
      GoogleFonts.poppins(
          fontSize: size, fontWeight: FontWeight.w700, color: color);
  static TextStyle caption({Color color = textMuted}) =>
      GoogleFonts.poppins(fontSize: 12, color: color);
  static TextStyle price({Color color = gold, double size = 15}) =>
      GoogleFonts.poppins(
          fontSize: size, fontWeight: FontWeight.w900, color: color);
  static TextStyle btnLabel({Color color = Colors.white}) =>
      GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w700, color: color);

  // ── Box Shadows ────────────────────────────────────────────────────────
  static List<BoxShadow> cardShadow = [
    BoxShadow(
        color: Colors.black.withOpacity(0.06),
        blurRadius: 10,
        offset: const Offset(0, 4)),
  ];
  static List<BoxShadow> goldShadow = [
    BoxShadow(
        color: gold.withOpacity(0.35),
        blurRadius: 14,
        offset: const Offset(0, 5)),
  ];
  static List<BoxShadow> elevatedShadow = [
    BoxShadow(
        color: Colors.black.withOpacity(0.10),
        blurRadius: 20,
        offset: const Offset(0, 8)),
  ];

  // ── Border Radius ──────────────────────────────────────────────────────
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(16));
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(20));
  static const BorderRadius radiusBtn = BorderRadius.all(Radius.circular(14));
  static const BorderRadius radiusFull = BorderRadius.all(Radius.circular(999));

  // ── Light Material Theme ───────────────────────────────────────────────
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: bgLight,
        colorScheme: const ColorScheme.light(
          primary: gold,
          secondary: green,
          surface: bgWhite,
          error: danger,
        ),
        textTheme: GoogleFonts.poppinsTextTheme()
            .apply(bodyColor: textDark, displayColor: textDark),
        appBarTheme: AppBarTheme(
          backgroundColor: bgWhite,
          elevation: 0,
          iconTheme: const IconThemeData(color: textDark),
          titleTextStyle: GoogleFonts.poppins(
              color: textDark, fontSize: 18, fontWeight: FontWeight.w700),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(borderRadius: radiusBtn),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
            elevation: 2,
            shadowColor: gold.withOpacity(0.3),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: gold,
            side: const BorderSide(color: gold),
            shape: const RoundedRectangleBorder(borderRadius: radiusBtn),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: bgInput,
          border: OutlineInputBorder(
              borderRadius: radiusMd, borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: radiusMd, borderSide: BorderSide(color: divider)),
          focusedBorder: OutlineInputBorder(
              borderRadius: radiusMd,
              borderSide: BorderSide(color: gold, width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: radiusMd, borderSide: BorderSide(color: danger)),
          hintStyle: TextStyle(color: textMuted, fontSize: 14),
          prefixIconColor: textMuted,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        cardTheme: const CardThemeData(
          color: bgWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: radiusLg, side: BorderSide(color: divider)),
        ),
        dividerColor: divider,
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: bgWhite,
          selectedItemColor: gold,
          unselectedItemColor: textMuted,
          elevation: 12,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle:
              GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 10),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: textDark,
          contentTextStyle:
              GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          shape: const RoundedRectangleBorder(borderRadius: radiusMd),
          behavior: SnackBarBehavior.floating,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? gold : Colors.white),
          trackColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? gold.withOpacity(0.5)
                  : Colors.grey.shade300),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected) ? gold : Colors.transparent),
          checkColor: WidgetStateProperty.all(Colors.white),
          side: const BorderSide(color: textMuted),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      );

  // ── Dark Material Theme ────────────────────────────────────────────────
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: green,
          surface: darkCard,
          error: danger,
        ),
        textTheme: GoogleFonts.poppinsTextTheme()
            .apply(bodyColor: Colors.white, displayColor: Colors.white),
        appBarTheme: AppBarTheme(
          backgroundColor: darkBg2,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: GoogleFonts.poppins(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: Colors.white,
            shape: const RoundedRectangleBorder(borderRadius: radiusBtn),
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: darkCard,
          border: OutlineInputBorder(
              borderRadius: radiusMd, borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: radiusMd,
              borderSide: BorderSide(color: darkDivider)),
          focusedBorder: OutlineInputBorder(
              borderRadius: radiusMd,
              borderSide: BorderSide(color: gold, width: 1.5)),
          hintStyle: TextStyle(color: darkMuted, fontSize: 14),
          prefixIconColor: darkMuted,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        cardTheme: const CardThemeData(
          color: darkCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: radiusLg, side: BorderSide(color: darkDivider)),
        ),
        dividerColor: darkDivider,
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: darkBg2,
          selectedItemColor: gold,
          unselectedItemColor: darkMuted,
          elevation: 12,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle:
              GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 10),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? gold : Colors.white),
          trackColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? gold.withOpacity(0.5)
                  : Colors.white24),
        ),
      );
}

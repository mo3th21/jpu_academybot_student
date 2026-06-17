import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ═══════════════════════════════════════════════════════════
  // 🎨 COLOR PALETTE - Extracted from JPU Academy Bot Logo
  // ═══════════════════════════════════════════════════════════

  // Primary Colors
  static const Color deepNavy = Color(0xFF0A1929); // خلفية داكنة عميقة
  static const Color primaryNavy = Color(0xFF1A344A); // الأزرق الأساسي
  static const Color accentNavy = Color(0xFF2A4A63); // أزرق متوسط

  // Gold Colors
  static const Color richGold = Color(0xFFD4AF37); // الذهبي الأساسي
  static const Color brightGold = Color(0xFFE8C547); // ذهبي فاتح
  static const Color mutedGold = Color(0xFFB8941F); // ذهبي داكن

  // Accent Colors
  static const Color electricBlue = Color(0xFF4A9FE7); // أزرق الروبوت
  static const Color skyBlue = Color(0xFF6BB6FF); // أزرق سماوي
  static const Color techCyan = Color(0xFF3CBED8); // سماوي تقني
  static const Color lavender = Color(0xFF6C5CE7);
  static const Color lavenderLight = Color(0xFFA29BFE);
  static const Color heroIndigo = Color(0xFF1A237E); // تدرجات الهيرو
  static const Color heroPurple = Color(0xFF4A148C);
  static const Color homeBackground = Color(
    0xFF0A0E27,
  ); // خلفية الصفحة الرئيسية
  static const Color footerTop = Color(0xFF0B1129);
  static const Color footerBottom = Color(0xFF141B3A);
  static const Color platformCardTop = Color(0xFF1F2A48);
  static const Color platformCardBottom = Color(0xFF10162C);
  static const Color aquaGreen = Color(0xFF00B894);
  static const Color aquaCyan = Color(0xFF00CEC9);
  static const Color coral = Color(0xFFFF7675);
  static const Color deepCoral = Color(0xFFD63031);
  static const Color footerAccentGold = Color(0xFFFFB347);
  static const Color newsGold = Color(0xFFFDCB6E);
  static const Color newsPink = Color(0xFFFD79A8);

  // Neutral Colors
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF8FAFB);
  static const Color lightGray = Color(0xFFE8EAED);
  static const Color mediumGray = Color(0xFFB0B8C1);
  static const Color darkGray = Color(0xFF4A5568);
  static const Color transparent = Colors.transparent;

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Legacy aliases for backwards compatibility
  static const Color primary = Color(0xFF0A0E27); // Dark navy
  static const Color secondary = Color(0xFF00BCD4); // Cyan accent
  static const Color accent = Color(0xFF448AFF); // Blue accent
  static const Color background = offWhite;
  static const Color surface = pureWhite;
  static const Color darkNavy = deepNavy;
  static const Color lightGold = brightGold;
  static const Color techBlue = skyBlue;
  static const Color silverGray = lightGray;
  static const Color homeSurface = homeBackground;

  // ═══════════════════════════════════════════════════════════
  // 🌟 LIGHT THEME - Professional & Modern
  // ═══════════════════════════════════════════════════════════

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    // Color Scheme
    colorScheme: const ColorScheme.light(
      primary: primaryNavy,
      secondary: richGold,
      tertiary: electricBlue,
      surface: pureWhite,
      error: error,
      onPrimary: pureWhite,
      onSecondary: deepNavy,
      onSurface: deepNavy,
      outline: lightGray,
    ),

    scaffoldBackgroundColor: offWhite,

    // ─────────────────────────────────────────────────────────
    // 📝 Typography - Professional Font System with Cairo
    // ─────────────────────────────────────────────────────────
    textTheme: GoogleFonts.cairoTextTheme(
      const TextTheme(
        // Display Styles
        displayLarge: TextStyle(
          fontSize: 57,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
          color: deepNavy,
          height: 1.12,
        ),
        displayMedium: TextStyle(
          fontSize: 45,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          color: deepNavy,
          height: 1.16,
        ),
        displaySmall: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: deepNavy,
          height: 1.22,
        ),

        // Headline Styles
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: deepNavy,
          height: 1.25,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: deepNavy,
          height: 1.29,
        ),
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: primaryNavy,
          height: 1.33,
        ),

        // Title Styles
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: primaryNavy,
          height: 1.27,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
          color: primaryNavy,
          height: 1.5,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: primaryNavy,
          height: 1.43,
        ),

        // Body Styles
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.5,
          color: deepNavy,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.25,
          color: darkGray,
          height: 1.43,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.4,
          color: mediumGray,
          height: 1.33,
        ),

        // Label Styles
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: primaryNavy,
          height: 1.43,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: primaryNavy,
          height: 1.33,
        ),
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
          color: mediumGray,
          height: 1.45,
        ),
      ),
    ),

    // ─────────────────────────────────────────────────────────
    // 📱 AppBar - Premium Design
    // ─────────────────────────────────────────────────────────
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 2,
      backgroundColor: pureWhite,
      surfaceTintColor: Colors.transparent,
      foregroundColor: deepNavy,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: primaryNavy,
        letterSpacing: 0.15,
      ),
      iconTheme: IconThemeData(color: primaryNavy, size: 24),
      actionsIconTheme: IconThemeData(color: richGold, size: 24),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),

    // ─────────────────────────────────────────────────────────
    // 🎴 Card - Professional Design
    // ─────────────────────────────────────────────────────────
    cardTheme: CardThemeData(
      elevation: 2,
      shadowColor: deepNavy.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: pureWhite,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
    ),

    // ─────────────────────────────────────────────────────────
    // 🔘 Elevated Button - Gold Accent
    // ─────────────────────────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style:
          ElevatedButton.styleFrom(
            backgroundColor: richGold,
            foregroundColor: pureWhite,
            elevation: 2,
            shadowColor: richGold.withValues(alpha: 0.3),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ).copyWith(
            elevation: WidgetStateProperty.resolveWith<double>((states) {
              if (states.contains(WidgetState.pressed)) return 6;
              if (states.contains(WidgetState.hovered)) return 4;
              return 2;
            }),
          ),
    ),

    // ─────────────────────────────────────────────────────────
    // 🔳 Outlined Button
    // ─────────────────────────────────────────────────────────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryNavy,
        side: const BorderSide(color: richGold, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),

    // ─────────────────────────────────────────────────────────
    // 🔲 Text Button
    // ─────────────────────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF1A344A),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: GoogleFonts.cairo(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    ),

    // ─────────────────────────────────────────────────────────
    // 🔘 Floating Action Button
    // ─────────────────────────────────────────────────────────
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: electricBlue,
      foregroundColor: pureWhite,
      elevation: 6,
      highlightElevation: 12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      iconSize: 28,
    ),

    // ─────────────────────────────────────────────────────────
    // 📝 Input Fields - Premium Design
    // ─────────────────────────────────────────────────────────
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: offWhite,
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),

      // Borders
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: lightGray, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: lightGray, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: richGold, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: error, width: 2),
      ),

      // Text Styles
      labelStyle: TextStyle(
        color: darkGray,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(
        color: mediumGray,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      errorStyle: TextStyle(
        color: error,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),

      // Icons
      prefixIconColor: mediumGray,
      suffixIconColor: mediumGray,
    ),

    // ─────────────────────────────────────────────────────────
    // 🎚️ Other Components
    // ─────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: lightGray,
      selectedColor: richGold.withValues(alpha: 0.2),
      labelStyle: const TextStyle(
        color: deepNavy,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),

    dividerTheme: const DividerThemeData(
      color: lightGray,
      thickness: 1,
      space: 1,
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return richGold;
        return mediumGray;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return richGold.withValues(alpha: 0.5);
        }
        return lightGray;
      }),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: richGold,
      linearTrackColor: lightGray,
      circularTrackColor: lightGray,
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: pureWhite,
      selectedItemColor: richGold,
      unselectedItemColor: mediumGray,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════
  // 🌙 DARK THEME - Premium Dark Mode
  // ═══════════════════════════════════════════════════════════

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    colorScheme: const ColorScheme.dark(
      primary: electricBlue,
      secondary: brightGold,
      tertiary: skyBlue,
      surface: Color(0xFF1A344A),
      error: error,
      onPrimary: Color(0xFF0A1929),
      onSecondary: deepNavy,
      onSurface: offWhite,
      outline: accentNavy,
    ),

    scaffoldBackgroundColor: deepNavy,

    textTheme: GoogleFonts.cairoTextTheme(
      ThemeData.dark().textTheme.copyWith(
        displayLarge: const TextStyle(color: offWhite),
        displayMedium: const TextStyle(color: offWhite),
        displaySmall: const TextStyle(color: offWhite),
        headlineLarge: const TextStyle(color: offWhite),
        headlineMedium: const TextStyle(color: offWhite),
        headlineSmall: const TextStyle(color: brightGold),
        titleLarge: const TextStyle(color: brightGold),
        titleMedium: const TextStyle(color: brightGold),
        titleSmall: const TextStyle(color: brightGold),
        bodyLarge: const TextStyle(color: offWhite),
        bodyMedium: const TextStyle(color: lightGray),
        bodySmall: const TextStyle(color: mediumGray),
        labelLarge: const TextStyle(color: brightGold),
        labelMedium: const TextStyle(color: brightGold),
        labelSmall: const TextStyle(color: mediumGray),
      ),
    ),

    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: primaryNavy,
      foregroundColor: brightGold,
      centerTitle: true,
      titleTextStyle: GoogleFonts.cairo(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: brightGold,
        letterSpacing: 0.15,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),

    cardTheme: CardThemeData(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accentNavy.withValues(alpha: 0.3), width: 1),
      ),
      color: primaryNavy,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: brightGold,
        foregroundColor: deepNavy,
        elevation: 4,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: brightGold,
        side: const BorderSide(color: brightGold, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: brightGold,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: GoogleFonts.cairo(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: electricBlue,
      foregroundColor: pureWhite,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════
  // 🎨 GRADIENTS - Professional Gradients
  // ═══════════════════════════════════════════════════════════

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0A0E27), // Dark navy
      Color(0xFF1A1F3A), // Medium dark
    ],
    stops: [0.0, 1.0],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brightGold, richGold, mutedGold],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.cyanAccent, Colors.blueAccent, Color(0xFF00BCD4)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient homeHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0A0E27), // Dark navy
      Color(0xFF1A1F3A), // Medium dark
      Color(0xFF2A344A), // Accent navy
    ],
  );

  static const LinearGradient homeFooterGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A0E27), // Dark navy
      Color(0xFF1A1F3A), // Medium dark
    ],
  );

  static const LinearGradient homeSectionAccentGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF00BCD4), // Cyan accent with opacity
      Color(0xFF448AFF), // Blue accent with opacity
    ],
  );

  static const LinearGradient homeChatGeneralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Colors.cyanAccent, Colors.blueAccent],
  );

  static const LinearGradient homeChatCourseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF00BCD4), // Cyan accent with opacity
      Color(0xFF448AFF), // Blue accent with opacity
    ],
  );

  static const LinearGradient homeAcademicGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Colors.cyanAccent, Colors.blueAccent],
  );

  static LinearGradient shimmerGradient = LinearGradient(
    begin: const Alignment(-1.0, -0.3),
    end: const Alignment(1.0, 0.3),
    colors: [
      Colors.cyanAccent.withValues(alpha: 0.1),
      Colors.cyanAccent.withValues(alpha: 0.3),
      Colors.cyanAccent.withValues(alpha: 0.1),
    ],
    stops: const [0.0, 0.5, 1.0],
  );

  // Legacy gradients for backwards compatibility
  static LinearGradient get logoGradient => primaryGradient;
  static LinearGradient get techGradient => accentGradient;
  static LinearGradient get footerGradient => homeFooterGradient;

  static const List<Color> homeNewsPalette = [
    Colors.cyanAccent,
    Colors.blueAccent,
    Color(0xFF00BCD4), // Cyan accent
    Color(0xFF448AFF), // Blue accent
    newsGold,
  ];

  static final TextStyle arabicSectionTitleStyle = GoogleFonts.notoKufiArabic(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: pureWhite,
    height: 1.5,
  );

  static final TextStyle arabicLinkStyle = GoogleFonts.notoKufiArabic(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: pureWhite.withValues(alpha: 0.85),
  );

  static final TextStyle arabicCaptionStyle = GoogleFonts.notoKufiArabic(
    fontSize: 12,
    color: pureWhite.withValues(alpha: 0.8),
  );

  // ═══════════════════════════════════════════════════════════
  // 🎭 SHADOWS - Professional Shadows
  // ═══════════════════════════════════════════════════════════

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: deepNavy.withValues(alpha: 0.08),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> mediumShadow = [
    BoxShadow(
      color: deepNavy.withValues(alpha: 0.12),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> hardShadow = [
    BoxShadow(
      color: deepNavy.withValues(alpha: 0.16),
      blurRadius: 30,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> goldGlow = [
    BoxShadow(
      color: richGold.withValues(alpha: 0.3),
      blurRadius: 20,
      spreadRadius: 2,
      offset: const Offset(0, 4),
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 📐 SPACING & SIZING - Design System
  // ═══════════════════════════════════════════════════════════

  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;

  static const double radius4 = 4.0;
  static const double radius8 = 8.0;
  static const double radius12 = 12.0;
  static const double radius16 = 16.0;
  static const double radius24 = 24.0;
  static const double radiusFull = 999.0;

  // ═══════════════════════════════════════════════════════════
  // 🎯 UTILITY METHODS
  // ═══════════════════════════════════════════════════════════

  static BoxDecoration goldBorderDecoration({double radius = 12}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: richGold, width: 2),
    );
  }

  static BoxDecoration gradientCard({List<BoxShadow>? shadows}) {
    return BoxDecoration(
      gradient: primaryGradient,
      borderRadius: BorderRadius.circular(16),
      boxShadow: shadows ?? mediumShadow,
    );
  }

  static BoxDecoration glassEffect({double opacity = 0.1}) {
    return BoxDecoration(
      color: pureWhite.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: pureWhite.withValues(alpha: 0.2), width: 1),
      boxShadow: softShadow,
    );
  }
}

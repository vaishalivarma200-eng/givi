import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class VeyraColors {
  VeyraColors._();

  // Light palette (editorial alabaster & pearl-lavender)
  static const Color offWhite = Color(0xFFFAF9FD);
  static const Color pearlWhite = Color(0xFFFFFFFF);
  static const Color softMist = Color(0xFFF3EFFB);
  static const Color softLavender = Color(0xFFEBE3FA);
  static const Color lightViolet = Color(0xFFCBB6F8);
  static const Color pastelPurple = Color(0xFFB394F2);
  static const Color irisAccent = Color(0xFF7050DC);
  static const Color irisSoft = Color(0xFF8A6CEB);
  static const Color blushPink = Color(0xFFF7D6E4);
  static const Color rosePetal = Color(0xFFE996BC);
  static const Color champagneGlow = Color(0xFFFDF5EE);

  // Vibrant Indian craft & fashion-editorial color accents
  static const Color jaipurCobalt = Color(0xFF235CE0);
  static const Color jaipurSky = Color(0xFFDCE7FF);
  static const Color terracottaCoral = Color(0xFFE4573D);
  static const Color coralSoft = Color(0xFFFFE4DE);
  static const Color saffronMarigold = Color(0xFFEA8C15);
  static const Color marigoldSoft = Color(0xFFFFF0D4);
  static const Color emeraldJade = Color(0xFF129472);
  static const Color jadeSoft = Color(0xFFD8F5EC);
  static const Color roseberryPink = Color(0xFFD83576);
  static const Color berrySoft = Color(0xFFFFDFEC);
  static const Color peacockTeal = Color(0xFF0D8894);
  static const Color tealSoft = Color(0xFFD5F4F7);
  static const Color plumBerry = Color(0xFF8B35B8);
  static const Color plumSoft = Color(0xFFF2DEFC);

  // Full 7-color VIBGYOR rainbow spectrum
  static const Color rainbowViolet = Color(0xFF7C3AED);
  static const Color rainbowIndigo = Color(0xFF235CE0);
  static const Color rainbowBlue = Color(0xFF0EA5E9);
  static const Color rainbowGreen = Color(0xFF10B981);
  static const Color rainbowYellow = Color(0xFFF59E0B);
  static const Color rainbowOrange = Color(0xFFF97316);
  static const Color rainbowRed = Color(0xFFE11D48);
  static const Color raniRose = Color(0xFFEC4899);

  static const List<Color> rainbow7 = [
    rainbowViolet,
    rainbowIndigo,
    rainbowBlue,
    rainbowGreen,
    rainbowYellow,
    rainbowOrange,
    rainbowRed,
  ];

  static const LinearGradient rainbowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: rainbow7,
  );

  static String colorName(Color c) {
    final hex = c.toARGB32();
    const names = {
      0xFF7C3AED: 'Rainbow Violet',
      0xFF235CE0: 'Jaipur Indigo',
      0xFF0EA5E9: 'Peacock Sky Blue',
      0xFF10B981: 'Emerald Green',
      0xFFF59E0B: 'Haldi Yellow',
      0xFFF97316: 'Marigold Orange',
      0xFFE11D48: 'Crimson Red',
      0xFFEC4899: 'Rani Magenta',
      0xFFD83576: 'Rani Pink',
      0xFFE4573D: 'Terracotta Coral',
      0xFFEA8C15: 'Saffron Marigold',
      0xFF129472: 'Mehndi Green',
      0xFF0D8894: 'Peacock Teal',
      0xFF7050DC: 'Royal Violet',
      0xFFB9293D: 'Sindoor Crimson',
      0xFF62B89A: 'Mint Sage',
      0xFFF3D8A8: 'Champagne Zari',
      0xFFCBB6F8: 'Lilac Mist',
      0xFFF6D2E4: 'Blush Rose',
      0xFFFAF6F0: 'Ivory Cream',
      0xFF2B2735: 'Longpi Charcoal',
      0xFFD5C4F7: 'Lavender Haze',
      0xFFF3E4CE: 'Raw Linen',
    };
    return names[hex] ?? '#${hex.toRadixString(16).substring(2).toUpperCase()}';
  }

  // Light editorial inks
  static const Color inkPrimary = Color(0xFF19132B);
  static const Color inkSecondary = Color(0xFF564D70);
  static const Color inkMuted = Color(0xFF857B9E);
  static const Color borderSoft = Color(0xFFE7DFF6);

  // Dark editorial palette (deep obsidian-plum & luminous violet)
  static const Color darkBg = Color(0xFF110D1D);
  static const Color darkSurface = Color(0xFF1A142B);
  static const Color darkElevated = Color(0xFF241C3B);
  static const Color darkBorder = Color(0xFF31264D);
  static const Color darkInkPrimary = Color(0xFFF5F2FC);
  static const Color darkInkSecondary = Color(0xFFC8BEDE);
  static const Color darkInkMuted = Color(0xFF9387B0);
  static const Color darkIrisAccent = Color(0xFFA78BFA);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color pageBgOf(BuildContext context) =>
      isDark(context) ? darkBg : offWhite;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? darkSurface : pearlWhite;

  static Color softSurfaceOf(BuildContext context) =>
      isDark(context) ? darkElevated : softMist;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? darkBorder : borderSoft;

  static Color inkOf(BuildContext context) =>
      isDark(context) ? darkInkPrimary : inkPrimary;

  static Color secondaryInkOf(BuildContext context) =>
      isDark(context) ? darkInkSecondary : inkSecondary;

  static Color mutedInkOf(BuildContext context) =>
      isDark(context) ? darkInkMuted : inkMuted;

  static Color accentOf(BuildContext context) =>
      isDark(context) ? darkIrisAccent : irisAccent;

  static LinearGradient pageGradientOf(BuildContext context) =>
      isDark(context) ? darkPageGradient : airyPageGradient;

  static LinearGradient softWashOf(BuildContext context) =>
      isDark(context) ? darkSoftWash : softLavenderWash;

  static const LinearGradient airyPageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFF8FB),
      Color(0xFFF6F0FD),
      Color(0xFFF2F7FF),
      Color(0xFFFFFBF4),
    ],
  );

  static const LinearGradient darkPageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF110C1E),
      Color(0xFF17112B),
      Color(0xFF12182C),
    ],
  );

  static const LinearGradient flashDealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD83576),
      Color(0xFF7050DC),
      Color(0xFF235CE0),
    ],
  );

  static const LinearGradient bagDropGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF129472),
      Color(0xFF0D8894),
    ],
  );

  static const LinearGradient softLavenderWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF2ECFC),
      Color(0xFFFBEEF5),
    ],
  );

  static const LinearGradient darkSoftWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1F1835),
      Color(0xFF281D3D),
    ],
  );

  static const LinearGradient createAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF7050DC),
      Color(0xFF9E7CF2),
      Color(0xFFD5A6F6),
    ],
  );

  static const LinearGradient madeForYouDarkWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1D1535),
      Color(0xFF2B204B),
      Color(0xFF3A2963),
    ],
  );
}

class VeyraShadows {
  VeyraShadows._();

  static List<BoxShadow> get softFloat => [
        BoxShadow(
          color: const Color(0xFF6B53B3).withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get pillGlow => [
        BoxShadow(
          color: const Color(0xFF7050DC).withValues(alpha: 0.25),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ];
}

class VeyraTheme {
  VeyraTheme._();

  static ThemeData build() {
    final baseText = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: VeyraColors.offWhite,
      colorScheme: const ColorScheme.light(
        primary: VeyraColors.irisAccent,
        onPrimary: Colors.white,
        secondary: VeyraColors.rosePetal,
        onSecondary: VeyraColors.inkPrimary,
        surface: VeyraColors.pearlWhite,
        onSurface: VeyraColors.inkPrimary,
        surfaceContainerHighest: VeyraColors.softMist,
      ),
      textTheme: _textTheme(baseText, VeyraColors.inkPrimary, VeyraColors.inkSecondary),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: VeyraColors.inkPrimary,
      ),
    );
  }

  static ThemeData buildDark() {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: VeyraColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: VeyraColors.darkIrisAccent,
        onPrimary: VeyraColors.darkBg,
        secondary: VeyraColors.rosePetal,
        onSecondary: VeyraColors.darkInkPrimary,
        surface: VeyraColors.darkSurface,
        onSurface: VeyraColors.darkInkPrimary,
        surfaceContainerHighest: VeyraColors.darkElevated,
      ),
      textTheme: _textTheme(
        baseText,
        VeyraColors.darkInkPrimary,
        VeyraColors.darkInkSecondary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: VeyraColors.darkInkPrimary,
      ),
    );
  }

  static TextTheme _textTheme(TextTheme baseText, Color ink, Color secondaryInk) {
    return baseText.copyWith(
      displayLarge: GoogleFonts.cormorantGaramond(
        fontSize: 50,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: -1.0,
        color: ink,
      ),
      displayMedium: GoogleFonts.cormorantGaramond(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 1.05,
        letterSpacing: -0.5,
        color: ink,
      ),
      headlineMedium: GoogleFonts.cormorantGaramond(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.12,
        color: ink,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: ink,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: secondaryInk,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondaryInk,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: ink,
      ),
    );
  }
}

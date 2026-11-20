import 'package:material_ui/material_ui.dart';

const latinFont = 'GoogleSansFlex';
const urduFont = 'NotoNastaliqUrdu';

// App colours: royal blue. Change these three lines to re-colour the app
// (and the splash colour in pubspec.yaml).
const brandColor = Color(0xFF1E4FA3);
const brandColorDark = Color(0xFF143A7B);
const pageBackground = Color(0xFFF3F5FA);

/// Font for a language: Google Sans Flex for English, Nastaliq for Urdu.
String fontFor(String lang) => lang == 'ur' ? urduFont : latinFont;

/// Big, clear styling for people who are not used to smartphones.
ThemeData buildTheme(String lang) {
  final isUrdu = lang == 'ur';
  final colors = ColorScheme.fromSeed(
    seedColor: brandColor,
    primary: brandColor,
    surface: Colors.white,
  );

  final base = ThemeData(
    colorScheme: colors,
    fontFamily: fontFor(lang),
    // Missing letters come from the other font (Latin in Urdu screens, and
    // Urdu words like "اردو" in English screens).
    fontFamilyFallback: const [latinFont, urduFont],
    scaffoldBackgroundColor: pageBackground,
  );

  const radius12 = BorderRadius.all(Radius.circular(12));
  const radius16 = BorderRadius.all(Radius.circular(16));
  final buttonText = TextStyle(
    fontFamily: fontFor(lang),
    fontFamilyFallback: const [latinFont, urduFont],
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  return base.copyWith(
    // Slightly bigger than Android's defaults, for easier reading.
    // Each style is copied from the base so it keeps its font and colour.
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall!.copyWith(fontSize: 26, fontWeight: FontWeight.w700),
      titleLarge: base.textTheme.titleLarge!.copyWith(fontSize: 22, fontWeight: FontWeight.w600),
      titleMedium: base.textTheme.titleMedium!.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      bodyLarge: base.textTheme.bodyLarge!.copyWith(fontSize: 18),
      bodyMedium: base.textTheme.bodyMedium!.copyWith(fontSize: 16),
      labelLarge: base.textTheme.labelLarge!.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: pageBackground,
      foregroundColor: const Color(0xFF1B1D1B),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: fontFor(lang),
        fontSize: isUrdu ? 20 : 21,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1B1D1B),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 60),
        shape: const RoundedRectangleBorder(borderRadius: radius16),
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 60),
        shape: const RoundedRectangleBorder(borderRadius: radius16),
        side: BorderSide(color: colors.outlineVariant, width: 1.5),
        textStyle: buttonText,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: const OutlineInputBorder(borderRadius: radius12),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius12,
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: radius12,
        borderSide: BorderSide(color: brandColor, width: 2),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius16,
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius12),
    ),
  );
}

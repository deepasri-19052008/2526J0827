import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFF176B5B);
  static const primaryDark = Color(0xFF8DD6C3);
  static const secondary = Color(0xFFFFB85C);
  static const tertiary = Color(0xFF667BEA);
  static const canvas = Color(0xFFF6F8F5);
  static const ink = Color(0xFF172923);
  static const mutedInk = Color(0xFF5F716A);
  static const darkCanvas = Color(0xFF101A17);
  static const darkSurface = Color(0xFF192520);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 26;
  static const double pill = 100;
}

abstract final class AppTheme {
  static const seed = AppColors.primary;

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colors: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFD8EEE7),
          onPrimaryContainer: const Color(0xFF123F35),
          secondary: AppColors.secondary,
          onSecondary: const Color(0xFF33220C),
          tertiary: AppColors.tertiary,
          surface: Colors.white,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.mutedInk,
          outline: const Color(0xFFD8E2DC),
        ),
        canvas: AppColors.canvas,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colors: ColorScheme.fromSeed(
          seedColor: AppColors.primaryDark,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primaryDark,
          onPrimary: const Color(0xFF073A30),
          secondary: AppColors.secondary,
          tertiary: const Color(0xFFAAB5FF),
          surface: AppColors.darkSurface,
          onSurface: const Color(0xFFE7F0EA),
          onSurfaceVariant: const Color(0xFFB2C2B9),
          outline: const Color(0xFF3B4D45),
        ),
        canvas: AppColors.darkCanvas,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colors,
    required Color canvas,
  }) {
    final baseTextTheme = Typography.material2021().black;
    final textTheme = baseTextTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    ).copyWith(
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        height: 1.1,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.15,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colors,
      scaffoldBackgroundColor: canvas,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: colors.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.55)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          side: BorderSide(color: colors.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
      ),
    );
  }
}

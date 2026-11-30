// import 'package:flutter/material.dart';
// import 'app_colors.dart';
//
// class AppTheme {
//   AppTheme._();
//
//   static ThemeData get light => _build(
//         brightness: Brightness.light,
//         background: AppColors.background,
//         surface: AppColors.surface,
//         text: AppColors.text,
//         muted: AppColors.textMuted,
//         border: AppColors.border,
//       );
//
//   static ThemeData get dark => _build(
//         brightness: Brightness.dark,
//         background: AppColors.darkBackground,
//         surface: AppColors.darkSurface,
//         text: AppColors.darkText,
//         muted: AppColors.darkTextMuted,
//         border: AppColors.darkBorder,
//       );
//
//   static ThemeData _build({
//     required Brightness brightness,
//     required Color background,
//     required Color surface,
//     required Color text,
//     required Color muted,
//     required Color border,
//   }) {
//     final base = ThemeData(useMaterial3: true, brightness: brightness);
//     final isDark = brightness == Brightness.dark;
//     return base.copyWith(
//       colorScheme: ColorScheme(
//         brightness: brightness,
//         primary: isDark ? AppColors.bhagwa : AppColors.primary,
//         onPrimary: Colors.white,
//         secondary: AppColors.secondary,
//         onSecondary: Colors.white,
//         error: AppColors.danger,
//         onError: Colors.white,
//         surface: surface,
//         onSurface: text,
//       ),
//       scaffoldBackgroundColor: background,
//       textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
//       appBarTheme: AppBarTheme(
//         backgroundColor: background,
//         foregroundColor: text,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         centerTitle: true,
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: surface,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//         hintStyle: TextStyle(color: muted),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: BorderSide(color: border),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: BorderSide(color: border),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
//         ),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primary,
//           foregroundColor: Colors.white,
//           minimumSize: const Size.fromHeight(52),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//           textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
//         ),
//       ),
//       outlinedButtonTheme: OutlinedButtonThemeData(
//         style: OutlinedButton.styleFrom(
//           foregroundColor: AppColors.primary,
//           side: BorderSide(color: border),
//           minimumSize: const Size.fromHeight(48),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         ),
//       ),
//       cardTheme: CardThemeData(
//         color: surface,
//         elevation: 0,
//         margin: EdgeInsets.zero,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(18),
//           side: BorderSide(color: border),
//         ),
//       ),
//       navigationBarTheme: NavigationBarThemeData(
//         backgroundColor: surface,
//         indicatorColor: AppColors.primary.withValues(alpha: isDark ? 0.22 : 0.12),
//         iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
//           color: states.contains(WidgetState.selected) ? AppColors.primary : muted,
//         ),),
//         labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
//           color: states.contains(WidgetState.selected) ? AppColors.primary : muted,
//           fontSize: 12,
//           fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
//         ),),
//       ),
//       dividerColor: border,
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceContainer: AppColors.surfaceContainer,
    surfaceContainerHigh: AppColors.surfaceContainerHigh,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textMuted,
    outline: AppColors.border,
    outlineVariant: AppColors.divider,
    error: AppColors.danger,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.onDarkPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.onDarkPrimaryContainer,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.onDarkSecondary,
    secondaryContainer: AppColors.darkSecondaryContainer,
    onSecondaryContainer: AppColors.onDarkSecondaryContainer,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    onSurface: AppColors.darkText,
    onSurfaceVariant: AppColors.darkTextMuted,
    outline: AppColors.darkBorder,
    outlineVariant: AppColors.darkDivider,
    error: AppColors.darkDanger,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color primaryContainer,
    required Color onPrimaryContainer,
    required Color secondary,
    required Color onSecondary,
    required Color secondaryContainer,
    required Color onSecondaryContainer,
    required Color background,
    required Color surface,
    required Color surfaceContainer,
    required Color surfaceContainerHigh,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color outline,
    required Color outlineVariant,
    required Color error,
  }) {
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        error: error,
        onError: Colors.white,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        surfaceContainerHighest: surfaceContainerHigh,
        surfaceContainerHigh: surfaceContainer,
        surfaceContainer: surfaceContainer,
        surfaceContainerLow: surface,
        surfaceContainerLowest: background,
      ),
      textTheme: ThemeData(brightness: brightness).textTheme
          .apply(bodyColor: onSurface, displayColor: onSurface)
          .copyWith(
            headlineLarge: TextStyle(
              color: onSurface,
              fontSize: 34,
              height: 1.08,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.1,
            ),
            headlineMedium: TextStyle(
              color: onSurface,
              fontSize: 28,
              height: 1.12,
              fontWeight: FontWeight.w800,
              letterSpacing: -.7,
            ),
            headlineSmall: TextStyle(
              color: onSurface,
              fontSize: 23,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: -.45,
            ),
            titleLarge: TextStyle(
              color: onSurface,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -.25,
            ),
            titleMedium: TextStyle(
              color: onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
            bodyMedium: TextStyle(color: onSurface, fontSize: 14, height: 1.5),
          ),
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: TextStyle(color: onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: outline),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: isDark ? 0.22 : 0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? primary
                : onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? primary
                : onSurfaceVariant,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          );
        }),
      ),
      dividerColor: outlineVariant,
      dividerTheme: DividerThemeData(color: outlineVariant, thickness: 1),
    );
  }
}

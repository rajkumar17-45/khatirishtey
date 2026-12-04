// import 'package:flutter/material.dart';
// import 'app_colors.dart';
//
// class AppTheme {
//   AppTheme._();
//
//   static ThemeData get light => _build(
//     brightness: Brightness.light,
//     primary: AppColors.primary,
//     onPrimary: AppColors.onPrimary,
//     primaryContainer: AppColors.primaryContainer,
//     onPrimaryContainer: AppColors.onPrimaryContainer,
//     secondary: AppColors.secondary,
//     onSecondary: AppColors.onSecondary,
//     secondaryContainer: AppColors.secondaryContainer,
//     onSecondaryContainer: AppColors.onSecondaryContainer,
//     background: AppColors.background,
//     surface: AppColors.surface,
//     surfaceContainer: AppColors.surfaceContainer,
//     surfaceContainerHigh: AppColors.surfaceContainerHigh,
//     onSurface: AppColors.text,
//     onSurfaceVariant: AppColors.textMuted,
//     outline: AppColors.border,
//     outlineVariant: AppColors.divider,
//     error: AppColors.danger,
//   );
//
//   static ThemeData get dark => _build(
//     brightness: Brightness.dark,
//     primary: AppColors.darkPrimary,
//     onPrimary: AppColors.onDarkPrimary,
//     primaryContainer: AppColors.darkPrimaryContainer,
//     onPrimaryContainer: AppColors.onDarkPrimaryContainer,
//     secondary: AppColors.darkSecondary,
//     onSecondary: AppColors.onDarkSecondary,
//     secondaryContainer: AppColors.darkSecondaryContainer,
//     onSecondaryContainer: AppColors.onDarkSecondaryContainer,
//     background: AppColors.darkBackground,
//     surface: AppColors.darkSurface,
//     surfaceContainer: AppColors.darkSurfaceContainer,
//     surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
//     onSurface: AppColors.darkText,
//     onSurfaceVariant: AppColors.darkTextMuted,
//     outline: AppColors.darkBorder,
//     outlineVariant: AppColors.darkDivider,
//     error: AppColors.darkDanger,
//   );
//
//   static ThemeData _build({
//     required Brightness brightness,
//     required Color primary,
//     required Color onPrimary,
//     required Color primaryContainer,
//     required Color onPrimaryContainer,
//     required Color secondary,
//     required Color onSecondary,
//     required Color secondaryContainer,
//     required Color onSecondaryContainer,
//     required Color background,
//     required Color surface,
//     required Color surfaceContainer,
//     required Color surfaceContainerHigh,
//     required Color onSurface,
//     required Color onSurfaceVariant,
//     required Color outline,
//     required Color outlineVariant,
//     required Color error,
//   }) {
//     final isDark = brightness == Brightness.dark;
//
//     return ThemeData(
//       useMaterial3: true,
//       brightness: brightness,
//       colorScheme: ColorScheme(
//         brightness: brightness,
//         primary: primary,
//         onPrimary: onPrimary,
//         primaryContainer: primaryContainer,
//         onPrimaryContainer: onPrimaryContainer,
//         secondary: secondary,
//         onSecondary: onSecondary,
//         secondaryContainer: secondaryContainer,
//         onSecondaryContainer: onSecondaryContainer,
//         error: error,
//         onError: Colors.white,
//         surface: surface,
//         onSurface: onSurface,
//         onSurfaceVariant: onSurfaceVariant,
//         outline: outline,
//         outlineVariant: outlineVariant,
//         surfaceContainerHighest: surfaceContainerHigh,
//         surfaceContainerHigh: surfaceContainer,
//         surfaceContainer: surfaceContainer,
//         surfaceContainerLow: surface,
//         surfaceContainerLowest: background,
//       ),
//       textTheme: ThemeData(brightness: brightness).textTheme
//           .apply(bodyColor: onSurface, displayColor: onSurface)
//           .copyWith(
//             headlineLarge: TextStyle(
//               color: onSurface,
//               fontSize: 34,
//               height: 1.08,
//               fontWeight: FontWeight.w800,
//               letterSpacing: -1.1,
//             ),
//             headlineMedium: TextStyle(
//               color: onSurface,
//               fontSize: 28,
//               height: 1.12,
//               fontWeight: FontWeight.w800,
//               letterSpacing: -.7,
//             ),
//             headlineSmall: TextStyle(
//               color: onSurface,
//               fontSize: 23,
//               height: 1.2,
//               fontWeight: FontWeight.w700,
//               letterSpacing: -.45,
//             ),
//             titleLarge: TextStyle(
//               color: onSurface,
//               fontSize: 19,
//               fontWeight: FontWeight.w700,
//               letterSpacing: -.25,
//             ),
//             titleMedium: TextStyle(
//               color: onSurface,
//               fontSize: 16,
//               fontWeight: FontWeight.w700,
//             ),
//             bodyMedium: TextStyle(color: onSurface, fontSize: 14, height: 1.5),
//           ),
//       scaffoldBackgroundColor: background,
//       appBarTheme: AppBarTheme(
//         backgroundColor: background,
//         foregroundColor: onSurface,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         centerTitle: false,
//         titleTextStyle: TextStyle(
//           color: onSurface,
//           fontSize: 18,
//           fontWeight: FontWeight.w700,
//         ),
//       ),
//       cardTheme: CardThemeData(
//         color: surface,
//         elevation: 0,
//         margin: EdgeInsets.zero,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: surfaceContainer,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 15,
//         ),
//         hintStyle: TextStyle(color: onSurfaceVariant),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide.none,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(16),
//           borderSide: BorderSide(color: primary, width: 1.5),
//         ),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: primary,
//           foregroundColor: onPrimary,
//           minimumSize: const Size.fromHeight(52),
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
//         ),
//       ),
//       outlinedButtonTheme: OutlinedButtonThemeData(
//         style: OutlinedButton.styleFrom(
//           foregroundColor: primary,
//           side: BorderSide(color: outline),
//           minimumSize: const Size.fromHeight(52),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//         ),
//       ),
//       navigationBarTheme: NavigationBarThemeData(
//         backgroundColor: surface,
//         indicatorColor: primary.withValues(alpha: isDark ? 0.22 : 0.12),
//         iconTheme: WidgetStateProperty.resolveWith((states) {
//           return IconThemeData(
//             color: states.contains(WidgetState.selected)
//                 ? primary
//                 : onSurfaceVariant,
//           );
//         }),
//         labelTextStyle: WidgetStateProperty.resolveWith((states) {
//           return TextStyle(
//             color: states.contains(WidgetState.selected)
//                 ? primary
//                 : onSurfaceVariant,
//             fontSize: 12,
//             fontWeight: states.contains(WidgetState.selected)
//                 ? FontWeight.w700
//                 : FontWeight.w500,
//           );
//         }),
//       ),
//       dialogTheme: DialogThemeData(
//         backgroundColor: surface,
//         surfaceTintColor: Colors.transparent,
//         elevation: 12,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(28),
//         ),
//       ),
//       bottomSheetTheme: BottomSheetThemeData(
//         backgroundColor: surface,
//         surfaceTintColor: Colors.transparent,
//         modalBackgroundColor: surface,
//         showDragHandle: true,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
//         ),
//       ),
//       snackBarTheme: SnackBarThemeData(
//         behavior: SnackBarBehavior.floating,
//         backgroundColor: isDark ? const Color(0xFF34282A) : const Color(0xFF302526),
//         contentTextStyle: const TextStyle(
//           color: Colors.white,
//           fontWeight: FontWeight.w600,
//         ),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//         ),
//       ),
//       dividerColor: outlineVariant,
//       dividerTheme: DividerThemeData(color: outlineVariant, thickness: 1),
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
    tertiary: AppColors.tertiary,
    onTertiary: AppColors.onTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceContainerLow: AppColors.surfaceContainerLow,
    surfaceContainer: AppColors.surfaceContainer,
    surfaceContainerHigh: AppColors.surfaceContainerHigh,
    surfaceContainerHighest: AppColors.surfaceContainerHighest,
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
    tertiary: AppColors.darkTertiary,
    onTertiary: AppColors.onDarkTertiary,
    tertiaryContainer: AppColors.darkTertiaryContainer,
    onTertiaryContainer: AppColors.onDarkTertiaryContainer,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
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
    required Color tertiary,
    required Color onTertiary,
    required Color tertiaryContainer,
    required Color onTertiaryContainer,
    required Color background,
    required Color surface,
    required Color surfaceContainerLow,
    required Color surfaceContainer,
    required Color surfaceContainerHigh,
    required Color surfaceContainerHighest,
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
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: Colors.white,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        surfaceContainerLowest: background,
        surfaceContainerLow: surfaceContainerLow,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        surfaceContainerHighest: surfaceContainerHighest,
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
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: outlineVariant.withValues(alpha: 0.65)),
        ),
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
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: outline),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceContainer,
        selectedColor: primary,
        labelStyle: TextStyle(color: onSurface, fontWeight: FontWeight.w600),
        secondaryLabelStyle: TextStyle(
          color: onPrimary,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: outlineVariant),
        shape: const StadiumBorder(),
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
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFF33261F)
            : const Color(0xFF2B1D17),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      dividerColor: outlineVariant,
      dividerTheme: DividerThemeData(color: outlineVariant, thickness: 1),
    );
  }
}
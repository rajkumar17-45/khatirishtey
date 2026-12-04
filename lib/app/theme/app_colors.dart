// import 'package:flutter/material.dart';
//
// class AppColors {
//   AppColors._();
//
//   // ─────────────────────────────────────────────
//   // BRAND COLORS — DEEP BHAGWA
//   // ─────────────────────────────────────────────
//
//   static const bhagwa = Color(0xFF873006);
//   static const bhagwaLight = Color(0xFFB8450B);
//   static const bhagwaHighlight = Color(0xFFE86B27);
//   static const bhagwaDeep = Color(0xFF632204);
//
//   // Premium Gold
//   static const gold = Color(0xFFC9A45C);
//   static const goldLight = Color(0xFFE3C98F);
//   static const goldDark = Color(0xFF9D793C);
//
//   // ─────────────────────────────────────────────
//   // LIGHT THEME
//   // ─────────────────────────────────────────────
//
//   static const primary = bhagwa;
//   static const primaryDark = bhagwaDeep;
//   static const onPrimary = Color(0xFFFFFFFF);
//
//   static const primaryContainer = Color(0xFFF8E5D8);
//   static const onPrimaryContainer = Color(0xFF592108);
//
//   static const secondary = gold;
//   static const onSecondary = Color(0xFF2D2108);
//
//   static const secondaryContainer = Color(0xFFF3E9CF);
//   static const onSecondaryContainer = Color(0xFF594318);
//
//   static const background = Color(0xFFFDFBF7);
//   static const surface = Color(0xFFFFFFFF);
//
//   static const surfaceContainer = Color(0xFFFAF6EF);
//   static const surfaceContainerHigh = Color(0xFFF6EFE3);
//   static const surfaceContainerHighest = Color(0xFFEFE6D9);
//
//   static const text = Color(0xFF241B1C);
//   static const textMuted = Color(0xFF75686A);
//
//   static const border = Color(0xFFE7DDD2);
//   static const divider = Color(0xFFF0E8DE);
//
//   // ─────────────────────────────────────────────
//   // STATUS COLORS — LIGHT
//   // ─────────────────────────────────────────────
//
//   static const success = Color(0xFF2E7D32);
//   static const successContainer = Color(0xFFE5F3E6);
//
//   static const warning = Color(0xFFED8A00);
//   static const warningContainer = Color(0xFFFFF2D9);
//
//   static const danger = Color(0xFFC62828);
//   static const dangerContainer = Color(0xFFFCE8E8);
//
//   static const info = Color(0xFF1565C0);
//   static const infoContainer = Color(0xFFE5F0FC);
//
//   // ─────────────────────────────────────────────
//   // DARK THEME
//   // ─────────────────────────────────────────────
//
//   static const darkPrimary = Color(0xFFFFB27A);
//   static const onDarkPrimary = Color(0xFF3B1708);
//
//   static const darkPrimaryContainer = Color(0xFF6B2E12);
//   static const onDarkPrimaryContainer = Color(0xFFFFDCC5);
//
//   static const darkSecondary = Color(0xFFD9B86F);
//   static const onDarkSecondary = Color(0xFF302300);
//
//   static const darkSecondaryContainer = Color(0xFF59451B);
//   static const onDarkSecondaryContainer = Color(0xFFF4E3B5);
//
//   static const darkBackground = Color(0xFF141010);
//   static const darkSurface = Color(0xFF1C1617);
//
//   static const darkSurfaceContainer = Color(0xFF251E20);
//   static const darkSurfaceContainerHigh = Color(0xFF2F2628);
//   static const darkSurfaceContainerHighest = Color(0xFF3A3032);
//
//   static const darkText = Color(0xFFF8F2EF);
//   static const darkTextMuted = Color(0xFFC4B5B0);
//
//   static const darkBorder = Color(0xFF3A3133);
//   static const darkDivider = Color(0xFF2A2224);
//
//   // ─────────────────────────────────────────────
//   // STATUS COLORS — DARK
//   // ─────────────────────────────────────────────
//
//   static const darkSuccess = Color(0xFF81C784);
//   static const darkSuccessContainer = Color(0xFF1C3825);
//
//   static const darkWarning = Color(0xFFFFC46B);
//   static const darkWarningContainer = Color(0xFF49330F);
//
//   static const darkDanger = Color(0xFFEF9A9A);
//   static const darkDangerContainer = Color(0xFF492020);
//
//   static const darkInfo = Color(0xFF90CAF9);
//   static const darkInfoContainer = Color(0xFF193653);
//
//   // ─────────────────────────────────────────────
//   // COMMON
//   // ─────────────────────────────────────────────
//
//   static const white = Color(0xFFFFFFFF);
//   static const black = Color(0xFF000000);
//   static const transparent = Colors.transparent;
// }
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─────────────────────────────────────────────
  // BRAND CORE — DEEP BHAGWA, ANTIQUE GOLD & SINDOOR
  // ─────────────────────────────────────────────

  static const bhagwa = Color(0xFF873006); // Signature Deep Bhagwa
  static const bhagwaLight = Color(0xFFB8450B); // Warm Terracotta Bhagwa
  static const bhagwaHighlight = Color(0xFFE06324); // Luminous Saffron Glow
  static const bhagwaDeep = Color(0xFF5A1E03); // Rich Heritage Rust

  // Antique Heritage Gold (Auspicious Accents & Borders)
  static const gold = Color(0xFFC59B48);
  static const goldLight = Color(0xFFE6CE94);
  static const goldDark = Color(0xFF8F6B24);

  // Royal Sindoor Maroon (Tertiary Cultural Accent)
  static const sindoor = Color(0xFF7D1E28);
  static const sindoorContainer = Color(0xFFF9E4E6);
  static const onSindoorContainer = Color(0xFF4D0D14);

  // ─────────────────────────────────────────────
  // LIGHT THEME — WARM IVORY & SANDSTONE
  // ─────────────────────────────────────────────

  static const primary = bhagwa;
  static const primaryDark = bhagwaDeep;
  static const onPrimary = Color(0xFFFFFFFF);

  static const primaryContainer = Color(0xFFF9E5D8);
  static const onPrimaryContainer = Color(0xFF521B03);

  static const secondary = gold;
  static const onSecondary = Color(0xFF2B1F06);

  static const secondaryContainer = Color(0xFFF5EBD2);
  static const onSecondaryContainer = Color(0xFF543F14);

  static const tertiary = sindoor;
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = sindoorContainer;
  static const onTertiaryContainer = onSindoorContainer;

  static const background = Color(0xFFFDFBF7);
  static const surface = Color(0xFFFFFFFF);

  static const surfaceContainerLow = Color(0xFFFAF6EF);
  static const surfaceContainer = Color(0xFFF6EFE3);
  static const surfaceContainerHigh = Color(0xFFEFE6D8);
  static const surfaceContainerHighest = Color(0xFFE7DDD0);

  static const text = Color(0xFF231A17);
  static const textMuted = Color(0xFF736560);

  static const border = Color(0xFFE4D8CA);
  static const divider = Color(0xFFEDE3D7);

  // ─────────────────────────────────────────────
  // STATUS COLORS — LIGHT
  // ─────────────────────────────────────────────

  static const success = Color(0xFF2E7D32);
  static const successContainer = Color(0xFFE5F3E6);

  static const warning = Color(0xFFED8A00);
  static const warningContainer = Color(0xFFFFF2D9);

  static const danger = Color(0xFFC62828);
  static const dangerContainer = Color(0xFFFCE8E8);

  static const info = Color(0xFF1565C0);
  static const infoContainer = Color(0xFFE5F0FC);

  // ─────────────────────────────────────────────
  // DARK THEME — WARM ESPRESSO & LUMINOUS BHAGWA
  // ─────────────────────────────────────────────

  static const darkPrimary = Color(0xFFEA6D2F); // Rich Luminous Bhagwa
  static const onDarkPrimary = Color(0xFF2B0E02);

  static const darkPrimaryContainer = Color(0xFF5E2105); // Deep Bhagwa Fill
  static const onDarkPrimaryContainer = Color(0xFFFFDEC9);

  static const darkSecondary = Color(0xFFD8B66C); // Warm Champagne Gold
  static const onDarkSecondary = Color(0xFF2E2104);

  static const darkSecondaryContainer = Color(0xFF4F3D16);
  static const onDarkSecondaryContainer = Color(0xFFF5E5BC);

  static const darkTertiary = Color(0xFFE58C95); // Soft Rose Sindoor
  static const onDarkTertiary = Color(0xFF440B12);
  static const darkTertiaryContainer = Color(0xFF5E1720);
  static const onDarkTertiaryContainer = Color(0xFFFFD9DC);

  static const darkBackground = Color(0xFF120D0A); // Deep Sandalwood Espresso
  static const darkSurface = Color(0xFF1A1410);

  static const darkSurfaceContainerLow = Color(0xFF211915);
  static const darkSurfaceContainer = Color(0xFF29201B);
  static const darkSurfaceContainerHigh = Color(0xFF332822);
  static const darkSurfaceContainerHighest = Color(0xFF3E312A);

  static const darkText = Color(0xFFF8F1EC);
  static const darkTextMuted = Color(0xFFC2B3AB);

  static const darkBorder = Color(0xFF3D312B);
  static const darkDivider = Color(0xFF2B221D);

  // ─────────────────────────────────────────────
  // STATUS COLORS — DARK
  // ─────────────────────────────────────────────

  static const darkSuccess = Color(0xFF81C784);
  static const darkSuccessContainer = Color(0xFF1C3825);

  static const darkWarning = Color(0xFFFFC46B);
  static const darkWarningContainer = Color(0xFF49330F);

  static const darkDanger = Color(0xFFEF9A9A);
  static const darkDangerContainer = Color(0xFF492020);

  static const darkInfo = Color(0xFF90CAF9);
  static const darkInfoContainer = Color(0xFF193653);

  // ─────────────────────────────────────────────
  // COMMON
  // ─────────────────────────────────────────────

  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Colors.transparent;
}
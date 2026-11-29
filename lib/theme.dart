import 'package:flutter/material.dart';

class AppColors {
  // Primary - deep navy blue
  static const Color primary = Color(0xFF12345A);
  static const Color primaryLight = Color(0xFF1E4D7E);
  static const Color primaryDark = Color(0xFF0A2240);
  // Secondary - teal green
  static const Color secondary = Color(0xFF159A91);
  static const Color secondaryLight = Color(0xFF1DBEB4);
  static const Color secondaryDark = Color(0xFF0D7A73);
  // Accent - muted gold
  static const Color accent = Color(0xFFD9A441);
  static const Color accentLight = Color(0xFFE8C07A);
  // Backgrounds
  static const Color backgroundLight = Color(0xFFF7F9FC);
  static const Color backgroundWhite = Colors.white;
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1E293B);
  // Text
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMedium = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color textWhite = Colors.white;
  // Status colors
  static const Color pending = Color(0xFFF59E0B);
  static const Color accepted = Color(0xFF10B981);
  static const Color completed = Color(0xFF6366F1);
  static const Color cancelled = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  // Borders
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFF374151);
}

class AppGradients {
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.primary, AppColors.primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [AppColors.secondary, AppColors.secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [AppColors.accent, AppColors.accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [AppColors.primary, AppColors.secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFFAFBFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  primaryColor: AppColors.primary,
  scaffoldBackgroundColor: AppColors.backgroundLight,
  fontFamily: 'Inter',
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    tertiary: AppColors.accent,
    surface: AppColors.backgroundWhite,
    background: AppColors.backgroundLight,
    error: AppColors.error,
    onPrimary: AppColors.textWhite,
    onSecondary: AppColors.textWhite,
    onSurface: AppColors.textDark,
    onBackground: AppColors.textDark,
    onError: AppColors.textWhite,
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textDark, letterSpacing: -0.5),
    displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textDark, letterSpacing: -0.3),
    displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textDark),
    headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark),
    headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textDark),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textDark),
    titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textDark),
    titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textDark),
    titleSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMedium),
    bodyLarge: TextStyle(fontSize: 16, color: AppColors.textDark, height: 1.5),
    bodyMedium: TextStyle(fontSize: 14, color: AppColors.textDark, height: 1.5),
    bodySmall: TextStyle(fontSize: 12, color: AppColors.textMedium, height: 1.4),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textWhite),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textWhite),
    labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textLight),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.textWhite,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textWhite),
    iconTheme: const IconThemeData(color: AppColors.textWhite),
    actionsIconTheme: const IconThemeData(color: AppColors.textWhite),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
    ),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    selectedItemColor: AppColors.primary,
    unselectedItemColor: AppColors.textLight,
    backgroundColor: AppColors.backgroundWhite,
    type: BottomNavigationBarType.fixed,
    elevation: 8,
    selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
    unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
    showSelectedLabels: true,
    showUnselectedLabels: true,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textWhite,
      elevation: 0,
      shadowColor: AppColors.primary.withOpacity(0.3),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ).copyWith(
      overlayColor: WidgetStateProperty.resolveWith<Color?>(
        (states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.primaryDark;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.primaryLight;
          }
          return null;
        },
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      side: const BorderSide(color: AppColors.primary, width: 1.5),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.backgroundWhite,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.borderLight),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.borderLight),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 2),
    ),
    labelStyle: const TextStyle(color: AppColors.textMedium, fontSize: 14),
    floatingLabelStyle: const TextStyle(color: AppColors.primary, fontSize: 14),
    hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
    errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
    prefixIconColor: AppColors.textLight,
    suffixIconColor: AppColors.textLight,
  ),
  cardTheme: CardThemeData(
    color: AppColors.backgroundWhite,
    elevation: 2,
    shadowColor: AppColors.textDark.withOpacity(0.08),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: AppColors.primary.withOpacity(0.1),
    selectedColor: AppColors.primary.withOpacity(0.2),
    disabledColor: AppColors.borderLight,
    labelStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500),
    secondaryLabelStyle: const TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.w500),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    side: BorderSide.none,
  ),
  dividerTheme: const DividerThemeData(
    color: AppColors.borderLight,
    thickness: 1,
    space: 24,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: AppColors.backgroundWhite,
    elevation: 8,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
    contentTextStyle: const TextStyle(fontSize: 14, color: AppColors.textDark),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: AppColors.textDark,
    contentTextStyle: const TextStyle(color: AppColors.textWhite, fontSize: 14),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    actionTextColor: AppColors.accent,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: AppColors.backgroundWhite,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    modalBackgroundColor: AppColors.backgroundWhite,
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: AppColors.backgroundWhite,
    indicatorColor: AppColors.primary.withOpacity(0.15),
    labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
      (states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary);
        }
        return const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textLight);
      },
    ),
    iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
      (states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.primary, size: 24);
        }
        return const IconThemeData(color: AppColors.textLight, size: 24);
      },
    ),
    height: 70,
  ),
);

// Custom extensions for easy access
extension AppThemeExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

// Custom container decorations
class AppDecorations {
  static BoxDecoration get primaryCard => BoxDecoration(
    gradient: AppGradients.cardGradient,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: AppColors.textDark.withOpacity(0.06),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration get primaryGradientCard => BoxDecoration(
    gradient: AppGradients.heroGradient,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withOpacity(0.3),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration get secondaryGradientCard => BoxDecoration(
    gradient: AppGradients.secondaryGradient,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: AppColors.secondary.withOpacity(0.3),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration get accentGradientCard => BoxDecoration(
    gradient: AppGradients.accentGradient,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: AppColors.accent.withOpacity(0.3),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static BoxDecoration get glassCard => BoxDecoration(
    color: AppColors.backgroundWhite.withOpacity(0.9),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.borderLight.withOpacity(0.5)),
    boxShadow: [
      BoxShadow(
        color: AppColors.textDark.withOpacity(0.04),
        blurRadius: 12,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static BoxDecoration get inputField => BoxDecoration(
    color: AppColors.backgroundWhite,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.borderLight),
    boxShadow: [
      BoxShadow(
        color: AppColors.textDark.withOpacity(0.02),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static BoxDecoration statusBadge(Color color) => BoxDecoration(
    color: color.withOpacity(0.12),
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: color.withOpacity(0.3)),
  );
}
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF4A90E2);
  static const Color primaryLight = Color(0xFF7BB5F0);
  static const Color primaryDark = Color(0xFF2E6CB5);

  // Secondary Colors
  static const Color secondary = Color(0xFF7ED321);
  static const Color secondaryLight = Color(0xFFA8E854);
  static const Color secondaryDark = Color(0xFF5BA916);

  // Status Colors
  static const Color success = Color(0xFF7ED321);
  static const Color error = Color(0xFFFF6B6B);
  static const Color warning = Color(0xFFF5A623);
  static const Color info = Color(0xFF17A2B8);

  // Neutral Colors
  static const Color surface = Color(0xFFF8F9FA);
  static const Color surfaceVariant = Color(0xFFE9ECEF);
  static const Color outline = Color(0xFFDEE2E6);
  static const Color onSurface = Color(0xFF2C3E50);
  static const Color onSurfaceVariant = Color(0xFF6C757D);

  // Background Colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color scaffoldBackground = Color(0xFFF8F9FA);

  // Parrot-specific Colors
  static const Color parrotGreen = Color(0xFF32CD32);
  static const Color parrotBlue = Color(0xFF00BFFF);
  static const Color parrotRed = Color(0xFFFF4500);
  static const Color parrotYellow = Color(0xFFFFD700);

  // Audio Visualization
  static const Color waveformActive = Color(0xFF4A90E2);
  static const Color waveformInactive = Color(0xFFE9ECEF);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [success, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppSizes {
  AppSizes._();

  // Border Radius
  static const double borderRadiusXS = 4.0;
  static const double borderRadiusS = 8.0;
  static const double borderRadiusM = 12.0;
  static const double borderRadiusL = 16.0;
  static const double borderRadiusXL = 20.0;
  static const double borderRadiusXXL = 24.0;

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0;
  static const double spacingL = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;
  static const double spacingXXXL = 32.0;

  // Padding
  static const EdgeInsets paddingXS = EdgeInsets.all(spacingXS);
  static const EdgeInsets paddingS = EdgeInsets.all(spacingS);
  static const EdgeInsets paddingM = EdgeInsets.all(spacingM);
  static const EdgeInsets paddingL = EdgeInsets.all(spacingL);
  static const EdgeInsets paddingXL = EdgeInsets.all(spacingXL);
  static const EdgeInsets paddingXXL = EdgeInsets.all(spacingXXL);
  static const EdgeInsets paddingXXXL = EdgeInsets.all(spacingXXXL);

  // Horizontal Padding
  static const EdgeInsets paddingHorizontalS = EdgeInsets.symmetric(horizontal: spacingS);
  static const EdgeInsets paddingHorizontalM = EdgeInsets.symmetric(horizontal: spacingM);
  static const EdgeInsets paddingHorizontalL = EdgeInsets.symmetric(horizontal: spacingL);
  static const EdgeInsets paddingHorizontalXL = EdgeInsets.symmetric(horizontal: spacingXL);

  // Vertical Padding
  static const EdgeInsets paddingVerticalS = EdgeInsets.symmetric(vertical: spacingS);
  static const EdgeInsets paddingVerticalM = EdgeInsets.symmetric(vertical: spacingM);
  static const EdgeInsets paddingVerticalL = EdgeInsets.symmetric(vertical: spacingL);
  static const EdgeInsets paddingVerticalXL = EdgeInsets.symmetric(vertical: spacingXL);

  // Icon Sizes
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
  static const double iconXXL = 64.0;

  // Button Heights
  static const double buttonHeightS = 36.0;
  static const double buttonHeightM = 44.0;
  static const double buttonHeightL = 52.0;

  // Parrot Character
  static const double parrotCharacterSize = 120.0;
  static const double parrotCharacterSizeLarge = 200.0;
}

class AppShadows {
  AppShadows._();

  static BoxShadow get cardShadow => BoxShadow(
        color: Colors.black.withValues(alpha: 0.08),
        blurRadius: 12.0,
        offset: const Offset(0, 4),
        spreadRadius: 0,
      );

  static BoxShadow get buttonShadow => BoxShadow(
        color: Colors.black.withValues(alpha: 0.15),
        blurRadius: 8.0,
        offset: const Offset(0, 2),
        spreadRadius: 0,
      );

  static BoxShadow get floatingActionButtonShadow => BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.3),
        blurRadius: 16.0,
        offset: const Offset(0, 8),
        spreadRadius: 0,
      );

  static List<BoxShadow> get elevatedCard => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 16.0,
          offset: const Offset(0, 8),
          spreadRadius: 0,
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 4.0,
          offset: const Offset(0, 2),
          spreadRadius: 0,
        ),
      ];
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle _baseStyle = TextStyle(
    fontFamily: 'Roboto',
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  // Display Styles
  static TextStyle get displayLarge => _baseStyle.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle get displayMedium => _baseStyle.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle get displaySmall => _baseStyle.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  // Headline Styles
  static TextStyle get headlineLarge => _baseStyle.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get headlineMedium => _baseStyle.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static TextStyle get headlineSmall => _baseStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  // Title Styles
  static TextStyle get titleLarge => _baseStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get titleMedium => _baseStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get titleSmall => _baseStyle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  // Body Styles
  static TextStyle get bodyLarge => _baseStyle.copyWith(
        fontSize: 16,
        height: 1.5,
      );

  static TextStyle get bodyMedium => _baseStyle.copyWith(
        fontSize: 14,
        height: 1.5,
      );

  static TextStyle get bodySmall => _baseStyle.copyWith(
        fontSize: 12,
        height: 1.4,
      );

  // Label Styles
  static TextStyle get labelLarge => _baseStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get labelMedium => _baseStyle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get labelSmall => _baseStyle.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  // Button Styles
  static TextStyle get button => _baseStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
      );

  // Utility Styles
  static TextStyle get caption => _baseStyle.copyWith(
        fontSize: 12,
        color: AppColors.onSurfaceVariant,
        height: 1.3,
      );

  static TextStyle get overline => _baseStyle.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.5,
        color: AppColors.onSurfaceVariant,
      );
}
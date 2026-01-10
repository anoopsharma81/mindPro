import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design System for Metanoia App
/// 
/// This file contains all design tokens extracted from Figma.
/// Update these values to match your Figma design specifications.
/// 
/// To extract from Figma:
/// 1. Open your Figma file
/// 2. Select any element and check the right sidebar for:
///    - Colors: Copy hex values
///    - Typography: Note font family, size, weight, line height
///    - Spacing: Check padding/margin values
///    - Border radius: Check corner radius values
/// 3. Update the values below accordingly

class MetanoiaDesignSystem {
  MetanoiaDesignSystem._();

  // ============================================================================
  // COLORS
  // ============================================================================
  
  /// Primary Colors
  /// Update these with your Figma primary color palette
  static const Color primary = Color(0xFF008b8b); // Teal - update from Figma
  static const Color primaryDark = Color(0xFF004d73); // Deep ocean blue - update from Figma
  static const Color primaryLight = Color(0xFF00b8b8); // Light teal - update from Figma
  
  /// Background Colors
  static const Color background = Color(0xFF0C2F37); // Dark teal background
  static const Color backgroundLight = Color(0xFF004d73); // Gradient start
  static const Color backgroundGradientEnd = Color(0xFF008b8b); // Gradient end
  
  /// Surface Colors
  static const Color surface = Color(0xFFFFFFFF); // White surface
  static const Color surfaceDark = Color(0xFF1A3A42); // Dark surface - update from Figma
  
  /// Text Colors
  static const Color textPrimary = Color(0xFFF5F3F0); // Pearl white
  static const Color textSecondary = Color(0xFFB8C5C9); // Light gray - update from Figma
  static const Color textTertiary = Color(0xFF8A9BA0); // Muted gray - update from Figma
  static const Color textOnDark = Color(0xFFF5F3F0);
  static const Color textOnLight = Color(0xFF0C2F37);
  
  /// Accent Colors
  static const Color accent = Color(0xFF008b8b); // Teal accent
  static const Color accentTeal = Color(0xFF20B2AA); // Light Sea Green - Teal accent
  static const Color accentBlue = Color(0xFF4A90E2); // Blue accent
  static const Color accentSecondary = Color(0xFF9C27B0); // Purple for AI features
  static const Color accentTertiary = Color(0xFF2196F3); // Blue for AI features
  
  /// Semantic Colors
  static const Color success = Color(0xFF059669); // Green
  static const Color warning = Color(0xFFD97706); // Amber
  static const Color error = Color(0xFFDC2626); // Red
  static const Color semanticError = Color(0xFFDC2626); // Red (alias for consistency)
  static const Color semanticSuccess = Color(0xFF059669); // Green (alias)
  static const Color semanticWarning = Color(0xFFD97706); // Amber (alias)
  static const Color info = Color(0xFF2196F3); // Blue
  
  /// Border Colors
  static const Color border = Color(0x33F5F3F0); // 20% opacity white
  static const Color borderLight = Color(0x1AF5F3F0); // 10% opacity white
  static const Color borderDark = Color(0x4DF5F3F0); // 30% opacity white
  
  // ============================================================================
  // TYPOGRAPHY
  // ============================================================================
  
  /// Font Family
  /// Update with your Figma font family
  static const String fontFamily = 'Inter'; // Update from Figma
  static const List<String> fontFamilyFallback = ['Noto Sans', 'sans-serif'];
  
  /// Font Weights
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  
  /// Text Styles
  /// Update sizes, weights, and line heights from Figma
  static TextStyle get displayLarge => GoogleFonts.inter(
    fontSize: 57, // Update from Figma
    fontWeight: light,
    height: 1.2, // Update line height from Figma
    letterSpacing: -0.25, // Update from Figma
  );
  
  static TextStyle get displayMedium => GoogleFonts.inter(
    fontSize: 45, // Update from Figma
    fontWeight: light,
    height: 1.2,
    letterSpacing: 0,
  );
  
  static TextStyle get displaySmall => GoogleFonts.inter(
    fontSize: 36, // Update from Figma
    fontWeight: light,
    height: 1.2,
    letterSpacing: 0,
  );
  
  static TextStyle get headlineLarge => GoogleFonts.inter(
    fontSize: 32, // Update from Figma
    fontWeight: light,
    height: 1.3,
    letterSpacing: 0,
  );
  
  static TextStyle get headlineMedium => GoogleFonts.inter(
    fontSize: 28, // Update from Figma
    fontWeight: light,
    height: 1.3,
    letterSpacing: 0,
  );
  
  static TextStyle get headlineSmall => GoogleFonts.inter(
    fontSize: 24, // Update from Figma
    fontWeight: regular,
    height: 1.3,
    letterSpacing: 0,
  );
  
  static TextStyle get titleLarge => GoogleFonts.inter(
    fontSize: 22, // Update from Figma
    fontWeight: regular,
    height: 1.4,
    letterSpacing: 0,
  );
  
  static TextStyle get titleMedium => GoogleFonts.inter(
    fontSize: 16, // Update from Figma
    fontWeight: regular,
    height: 1.4,
    letterSpacing: 0.15,
  );
  
  static TextStyle get titleSmall => GoogleFonts.inter(
    fontSize: 14, // Update from Figma
    fontWeight: medium,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16, // Update from Figma
    fontWeight: light,
    height: 1.5,
    letterSpacing: 0.5,
  );
  
  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14, // Update from Figma
    fontWeight: light,
    height: 1.5,
    letterSpacing: 0.25,
  );
  
  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 12, // Update from Figma
    fontWeight: light,
    height: 1.5,
    letterSpacing: 0.4,
  );
  
  static TextStyle get labelLarge => GoogleFonts.inter(
    fontSize: 14, // Update from Figma
    fontWeight: medium,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  static TextStyle get labelMedium => GoogleFonts.inter(
    fontSize: 12, // Update from Figma
    fontWeight: medium,
    height: 1.4,
    letterSpacing: 0.5,
  );
  
  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 11, // Update from Figma
    fontWeight: medium,
    height: 1.4,
    letterSpacing: 0.5,
  );
  
  // ============================================================================
  // SPACING
  // ============================================================================
  
  /// Spacing Scale
  /// Update these values to match your Figma spacing system (usually 4px or 8px base)
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  static const double spacingXXXL = 64.0;
  
  // ============================================================================
  // BORDER RADIUS
  // ============================================================================
  
  /// Border Radius Values
  /// Update from Figma corner radius values
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusRound = 999.0; // For pills/capsules
  
  // ============================================================================
  // ELEVATION / SHADOWS
  // ============================================================================
  
  /// Shadow definitions
  /// Update from Figma shadow/effect values
  static List<BoxShadow> get shadowSM => [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get shadowMD => [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get shadowLG => [
    BoxShadow(
      color: Colors.black.withOpacity(0.15),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> get shadowXL => [
    BoxShadow(
      color: Colors.black.withOpacity(0.2),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];
  
  // ============================================================================
  // GRADIENTS
  // ============================================================================
  
  /// Background Gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      backgroundLight,
      backgroundGradientEnd,
    ],
  );
  
  /// AI Feature Gradient (Purple to Blue)
  static const LinearGradient aiGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      accentSecondary,
      accentTertiary,
    ],
  );
  
  // ============================================================================
  // COMPONENT STYLES
  // ============================================================================
  
  /// Button Styles
  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: primary,
    foregroundColor: textOnDark,
    padding: const EdgeInsets.symmetric(
      horizontal: spacingLG,
      vertical: spacingMD,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMD),
    ),
    elevation: 0,
  );
  
  static ButtonStyle get secondaryButtonStyle => OutlinedButton.styleFrom(
    foregroundColor: textPrimary,
    side: BorderSide(color: borderDark),
    padding: const EdgeInsets.symmetric(
      horizontal: spacingLG,
      vertical: spacingMD,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMD),
    ),
  );
  
  /// Input Field Styles
  static InputDecorationTheme get inputDecorationTheme => InputDecorationTheme(
    labelStyle: bodyMedium.copyWith(color: textPrimary),
    hintStyle: bodyMedium.copyWith(color: textSecondary),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMD),
      borderSide: BorderSide(color: border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMD),
      borderSide: BorderSide(color: border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusMD),
      borderSide: BorderSide(color: primary, width: 2),
    ),
    filled: false,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: spacingMD,
      vertical: spacingMD,
    ),
  );
  
  /// Card Styles
  static CardThemeData get cardTheme => CardThemeData(
    color: surfaceDark.withOpacity(0.1),
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusLG),
      side: BorderSide(color: borderLight),
    ),
  );
  
  /// Translucent Card Style (for frosted glass effect)
  static BoxDecoration get translucentCardDecoration => BoxDecoration(
    color: textPrimary.withOpacity(0.1), // Translucent white overlay
    borderRadius: BorderRadius.circular(radiusLG),
    border: Border.all(
      color: borderLight,
      width: 1,
    ),
  );
  
  /// Primary Action Card Style (for "Begin reflection" card)
  static BoxDecoration get primaryActionCardDecoration => BoxDecoration(
    color: textPrimary.withOpacity(0.15), // More opaque for primary actions
    borderRadius: BorderRadius.circular(radiusLG),
    border: Border.all(
      color: borderLight,
      width: 1,
    ),
  );
}


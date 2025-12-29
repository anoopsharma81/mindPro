import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'router.dart';
import 'core/design_system.dart';

class MetanoiaApp extends StatelessWidget {
  const MetanoiaApp({super.key});
  @override
  Widget build(BuildContext context) {
    // Use design system values - update design_system.dart with Figma tokens
    final theme = ThemeData(
      colorSchemeSeed: MetanoiaDesignSystem.primary,
      useMaterial3: true,
      scaffoldBackgroundColor: MetanoiaDesignSystem.background,
      appBarTheme: AppBarTheme(
        backgroundColor: MetanoiaDesignSystem.surface, // White nav bar
        foregroundColor: MetanoiaDesignSystem.textOnLight, // Dark text on white
        elevation: 0,
        iconTheme: IconThemeData(color: MetanoiaDesignSystem.textOnLight),
      ),
      textTheme: TextTheme(
        displayLarge: MetanoiaDesignSystem.displayLarge.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        displayMedium: MetanoiaDesignSystem.displayMedium.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        displaySmall: MetanoiaDesignSystem.displaySmall.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        headlineLarge: MetanoiaDesignSystem.headlineLarge.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        headlineMedium: MetanoiaDesignSystem.headlineMedium.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        headlineSmall: MetanoiaDesignSystem.headlineSmall.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        titleLarge: MetanoiaDesignSystem.titleLarge.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        titleMedium: MetanoiaDesignSystem.titleMedium.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        titleSmall: MetanoiaDesignSystem.titleSmall.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        bodyLarge: MetanoiaDesignSystem.bodyLarge.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        bodyMedium: MetanoiaDesignSystem.bodyMedium.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        bodySmall: MetanoiaDesignSystem.bodySmall.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        labelLarge: MetanoiaDesignSystem.labelLarge.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        labelMedium: MetanoiaDesignSystem.labelMedium.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        labelSmall: MetanoiaDesignSystem.labelSmall.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
      ),
      inputDecorationTheme: MetanoiaDesignSystem.inputDecorationTheme,
      iconTheme: IconThemeData(color: MetanoiaDesignSystem.textPrimary),
      cardTheme: MetanoiaDesignSystem.cardTheme,
      dividerColor: MetanoiaDesignSystem.border,
      listTileTheme: ListTileThemeData(
        iconColor: MetanoiaDesignSystem.textPrimary,
        textColor: MetanoiaDesignSystem.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: MetanoiaDesignSystem.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusLG),
        ),
        titleTextStyle: MetanoiaDesignSystem.titleLarge.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
        contentTextStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
          color: MetanoiaDesignSystem.textPrimary,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: MetanoiaDesignSystem.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MetanoiaDesignSystem.radiusMD),
        ),
        textStyle: MetanoiaDesignSystem.bodyMedium.copyWith(
          color: MetanoiaDesignSystem.textOnLight,
        ),
      ),
    );
    return MaterialApp.router(
      title: 'Metanoia',
      theme: theme,
      routerConfig: createRouter(),
    );
  }
}

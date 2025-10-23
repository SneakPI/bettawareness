import 'package:flutter/material.dart';

/// Application-wide constants for Bettawareness app
class AppConstants {
  // Prevent instantiation
  const AppConstants._();

  // App information
  static const String appName = 'Bettawareness';
  static const String appVersion = '1.2.0';

  // Theme constants
  static const Color themeSeedColor = Colors.teal; // Teal
  static ColorScheme themeColors = ColorScheme.fromSeed(
    seedColor: themeSeedColor,
  );

  // Default project settings
  static const String defaultLeftEmoji = '🙈';
  static const String defaultRightEmoji = '💪';
  static Color defaultLeftColor = themeColors.primary;
  static Color defaultRightColor = themeColors.error;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 180);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Table column widths (for ProjectEntriesTable)
  static const double checkboxWidth = 60.0;
  static const double dateColumnWidth = 120.0;
  static const double timeColumnWidth = 100.0;
  static const double buttonColumnWidth = 80.0;
  static const double tableHorizontalPadding = 8.0;

  // Chart constants
  static const int maxChartEntries = 1000; // Performance limit
  static const double chartAspectRatio = 1.5;

  // Database constants
  static const int maxProjectNameLength = 50;

  // Export file formats
  static const List<String> supportedExportFormats = ['CSV', 'JSON'];
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'constants/app_constants.dart';
import 'screens/main_screen.dart';
import 'services/db_service.dart';
import 'services/project_service.dart';

/// Main entry point of the Bettawareness application
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await _initializeServices();

  // Set preferred orientations (optional - remove if you want landscape support)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const BettawarenessApp());
}

/// Initialize all required services before app startup
Future<void> _initializeServices() async {
  try {
    await ProjectService().init();
    await DatabaseService.instance.init();
  } catch (e) {
    debugPrint('Error initializing services: $e');
    rethrow;
  }
}

/// Root widget of the Bettawareness application
class BettawarenessApp extends StatelessWidget {
  const BettawarenessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const MainScreen(),
    );
  }

  /// Build the application theme with Material 3 design
  ThemeData _buildTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      // Add consistent app bar theme
      appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      // Add consistent card theme
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      // Add consistent elevated button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.defaultPadding,
            vertical: AppConstants.smallPadding,
          ),
        ),
      ),
    );
  }
}

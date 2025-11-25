/// Employee Management App
/// 
/// Main entry point for the application.
/// Handles app initialization, error handling, and MaterialApp setup.
/// 
/// Author: Development Team
/// Version: 1.0.0

import 'package:flutter/material.dart';
import 'dart:async';
import 'config/app_config.dart';
import 'config/routes.dart';
import 'config/theme.dart';
import 'constants/app_constants.dart';

/// Application entry point
/// 
/// Sets up error handling, initializes app configuration, and runs the app.
/// Uses [runZonedGuarded] to catch all uncaught errors.
Future<void> main() async {
  // Setup error handling for Flutter framework errors
  AppConfig.setupErrorHandling();

  // Catch all uncaught errors in the Dart zone
  runZonedGuarded(() async {
    // Initialize app configuration (permissions, services, etc.)
    await AppConfig.initialize();
    
    // Run the Flutter app
    runApp(const EmployeeManagementApp());
  }, (error, stackTrace) {
    // Log uncaught errors for debugging
    debugPrint('Uncaught error: $error');
    debugPrint('Stack trace: $stackTrace');
    // TODO: Add crash reporting service integration
  });
}

/// Root widget of the application
/// 
/// Configures the MaterialApp with:
/// - Theme from [AppTheme]
/// - Routes from [AppRoutes]
/// - App name from [AppConstants]
class EmployeeManagementApp extends StatelessWidget {
  /// Creates the root widget
  const EmployeeManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Hide debug banner in release mode
      debugShowCheckedModeBanner: false,
      
      // App title from constants
      title: AppConstants.appName,
      
      // Theme configuration
      theme: AppTheme.getTheme(),
      
      // Initial route (login screen)
      initialRoute: AppRoutes.login,
      
      // All app routes
      routes: AppRoutes.getRoutes(),
    );
  }
}

/// App Configuration
/// 
/// Handles application initialization, configuration, and setup.
/// This class manages:
/// - App initialization sequence
/// - Error handling setup
/// - Permission requests (location)
/// 
/// Usage:
/// ```dart
/// // In main.dart
/// AppConfig.setupErrorHandling();
/// await AppConfig.initialize();
/// ```

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import '../constants/app_constants.dart';

/// Application configuration and initialization manager
class AppConfig {
  /// Initialize the application
  /// 
  /// This method should be called before running the app.
  /// It performs the following tasks:
  /// 1. Ensures Flutter bindings are initialized
  /// 2. Requests location permissions (if not running on web)
  /// 
  /// Throws:
  ///   - May throw exceptions if permission requests fail
  /// 
  /// Example:
  /// ```dart
  /// await AppConfig.initialize();
  /// runApp(MyApp());
  /// ```
  static Future<void> initialize() async {
    // Ensure Flutter bindings are initialized
    // Required before using any Flutter services
    WidgetsFlutterBinding.ensureInitialized();
    
    // Request location permission only on mobile platforms
    // Web platforms handle permissions differently
    if (!kIsWeb) {
      await _requestLocationPermission();
    }
  }
  
  /// Requests location permission from the user
  /// 
  /// This is a private method called during app initialization.
  /// It requests location permission which is required for:
  /// - Attendance tracking
  /// - Location-based features
  /// 
  /// Permission states:
  /// - [LocationPermission.deniedForever]: User permanently denied
  /// - [LocationPermission.denied]: User denied but can be asked again
  /// - [LocationPermission.whileInUse]: Permission granted for foreground
  /// - [LocationPermission.always]: Permission granted for background
  /// 
  /// Note: This method only logs permission status. Actual permission
  /// handling should be done in the UI where location is needed.
  static Future<void> _requestLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.requestPermission();
      
      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permission permanently denied');
        // TODO: Show dialog to user explaining how to enable in settings
      } else if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied');
        // User can be asked again later
      } else {
        debugPrint('Location permission granted');
        // Permission granted, location services can be used
      }
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      // Handle error gracefully - app can still function without location
    }
  }
  
  /// Sets up global error handling for the Flutter framework
  /// 
  /// This method configures error handlers that catch:
  /// - Flutter framework errors
  /// - Widget build errors
  /// - Rendering errors
  /// 
  /// The error handler:
  /// 1. Presents the error to the user (in debug mode)
  /// 2. Logs the error and stack trace
  /// 
  /// This should be called before [initialize()] in main.dart
  /// 
  /// Example:
  /// ```dart
  /// void main() {
  ///   AppConfig.setupErrorHandling();
  ///   runApp(MyApp());
  /// }
  /// ```
  /// 
  /// Note: For production, consider integrating with a crash
  /// reporting service (Firebase Crashlytics, Sentry, etc.)
  static void setupErrorHandling() {
    FlutterError.onError = (FlutterErrorDetails details) {
      // Present error to user (only in debug mode)
      FlutterError.presentError(details);
      
      // Log error details for debugging
      debugPrint('Flutter error: ${details.exception}');
      debugPrint('Stack trace: ${details.stack}');
      
      // TODO: In production, send to crash reporting service
      // Example: FirebaseCrashlytics.instance.recordFlutterError(details);
    };
  }
}


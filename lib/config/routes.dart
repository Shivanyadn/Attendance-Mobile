/// App Routes Configuration
/// 
/// Centralized route definitions and navigation helpers for the application.
/// All routes are defined here to maintain consistency and ease of maintenance.
/// 
/// Usage:
/// ```dart
/// // Navigate using helper methods
/// AppRoutes.navigateToAttendance(context);
/// 
/// // Or use route names directly
/// Navigator.pushNamed(context, AppRoutes.login);
/// ```

import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/auth/registration_screen.dart';
import '../screens/attendance/attendance_screen.dart';
import '../screens/attendance/employee_wise_attendance_page.dart';
import '../screens/attendance/report_screen.dart';

/// Centralized route definitions for the application
class AppRoutes {
  // ==================== Route Names ====================
  
  /// Login screen route (initial route)
  static const String login = '/';
  
  /// Forgot password screen route
  static const String forgotPassword = '/forgot-password';
  
  /// Reset password screen route
  static const String resetPassword = '/reset-password';
  
  /// User registration screen route
  static const String register = '/register';
  
  /// Main attendance dashboard route
  static const String attendance = '/attendance';
  
  /// Attendance report screen route
  static const String attendanceReport = '/attendance-report';
  
  /// Employee-wise attendance page route
  static const String employeeWiseAttendance = '/employee-wise-attendance';
  
  // ==================== Route Map ====================
  
  /// Returns a map of all routes in the application
  /// 
  /// Returns:
  ///   Map of route names to their corresponding widget builders
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      // Authentication Routes
      login: (context) => const LoginScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      resetPassword: (context) => const ResetPasswordScreen(resetToken: ''),
      register: (context) => const RegistrationScreen(),
      
      // Feature Routes
      attendance: (context) => const AttendanceScreen(),
      attendanceReport: (context) => const ReportScreen(),
      employeeWiseAttendance: (context) => const EmployeeWiseAttendancePage(),
    };
  }
  
  // ==================== Navigation Helpers ====================
  
  /// Navigates to the login screen and replaces the current route
  /// 
  /// Parameters:
  ///   - [context]: BuildContext for navigation
  /// 
  /// Use this when logging out or when authentication is required
  static void navigateToLogin(BuildContext context) {
    Navigator.pushReplacementNamed(context, login);
  }
  
  /// Navigates to the attendance dashboard and replaces the current route
  /// 
  /// Parameters:
  ///   - [context]: BuildContext for navigation
  /// 
  /// Use this after successful login
  static void navigateToAttendance(BuildContext context) {
    Navigator.pushReplacementNamed(context, attendance);
  }
  
  /// Navigates to the registration screen
  /// 
  /// Parameters:
  ///   - [context]: BuildContext for navigation
  /// 
  /// Pushes a new route on top of the current route
  static void navigateToRegister(BuildContext context) {
    Navigator.pushNamed(context, register);
  }
  
  /// Navigates to the forgot password screen
  /// 
  /// Parameters:
  ///   - [context]: BuildContext for navigation
  /// 
  /// Pushes a new route on top of the current route
  static void navigateToForgotPassword(BuildContext context) {
    Navigator.pushNamed(context, forgotPassword);
  }
}


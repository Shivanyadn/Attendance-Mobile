/// App Theme Configuration
/// 
/// Centralized theme configuration for the entire application.
/// Provides:
/// - Color schemes (primary, status, text, background)
/// - Component themes (buttons, inputs, cards, app bars)
/// - Helper methods for color selection
/// 
/// Usage:
/// ```dart
/// // In MaterialApp
/// theme: AppTheme.getTheme()
/// 
/// // Get status color
/// final color = AppTheme.getStatusColor('APPROVED');
/// 
/// // Get gradient colors
/// final colors = AppTheme.getGradientColors();
/// ```

import 'package:flutter/material.dart';

/// Application theme configuration class
class AppTheme {
  // ==================== Primary Colors ====================
  
  /// Primary brand color (Blue)
  /// Used for primary actions, app bars, and key UI elements
  /// Hex: #4361EE
  static const Color primaryColor = Color(0xFF4361EE);
  
  /// Dark variant of primary color
  /// Used for text and dark UI elements
  /// Hex: #2D3142
  static const Color primaryDark = Color(0xFF2D3142);
  
  /// Light variant of primary color
  /// Used for hover states and light backgrounds
  /// Hex: #6C7CE7
  static const Color primaryLight = Color(0xFF6C7CE7);
  
  // ==================== Status Colors ====================
  
  /// Success/Approved status color (Green)
  /// Used for success messages, approved status, positive actions
  /// Hex: #4CAF50
  static const Color successColor = Color(0xFF4CAF50);
  
  /// Error/Rejected status color (Red)
  /// Used for error messages, rejected status, destructive actions
  /// Hex: #E63946
  static const Color errorColor = Color(0xFFE63946);
  
  /// Warning/Pending status color (Orange)
  /// Used for warnings, pending status, caution messages
  /// Hex: #FF9800
  static const Color warningColor = Color(0xFFFF9800);
  
  /// Info color (Blue)
  /// Used for informational messages and info badges
  /// Hex: #2196F3
  static const Color infoColor = Color(0xFF2196F3);
  
  // ==================== Background Colors ====================
  
  /// Main background color (Light Gray)
  /// Used for scaffold backgrounds
  /// Hex: #F5F5F5
  static const Color backgroundColor = Color(0xFFF5F5F5);
  
  /// Surface color (White)
  /// Used for cards, dialogs, and elevated surfaces
  static const Color surfaceColor = Colors.white;
  
  // ==================== Text Colors ====================
  
  /// Primary text color (Dark Gray)
  /// Used for main text content
  /// Hex: #2D3142
  static const Color textPrimary = Color(0xFF2D3142);
  
  /// Secondary text color (Medium Gray)
  /// Used for secondary text, hints, and labels
  /// Hex: #757575
  static const Color textSecondary = Color(0xFF757575);
  
  /// Disabled text color (Light Gray)
  /// Used for disabled text and placeholders
  /// Hex: #BDBDBD
  static const Color textDisabled = Color(0xFFBDBDBD);
  
  // ==================== Theme Data ====================
  
  /// Returns the complete Material Design theme for the application
  /// 
  /// This method creates a [ThemeData] object with:
  /// - Material 3 design system enabled
  /// - Custom color scheme
  /// - Component themes (AppBar, Card, Button, Input)
  /// - Consistent styling across the app
  /// 
  /// Returns:
  ///   A fully configured [ThemeData] object
  /// 
  /// Usage:
  /// ```dart
  /// MaterialApp(
  ///   theme: AppTheme.getTheme(),
  ///   ...
  /// )
  /// ```
  static ThemeData getTheme() {
    return ThemeData(
      useMaterial3: true,
      primarySwatch: Colors.blue,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      
      // AppBar Theme
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      
      // Card Theme
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      
      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      
      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      
      // Color Scheme
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: primaryLight,
        error: errorColor,
      ),
    );
  }
  
  // ==================== Helper Methods ====================
  
  /// Returns gradient colors for background decorations
  /// 
  /// Returns a list of colors that can be used in [LinearGradient]
  /// for background decorations, typically in headers and hero sections.
  /// 
  /// Returns:
  ///   List of [Color] objects for gradient backgrounds
  /// 
  /// Example:
  /// ```dart
  /// Container(
  ///   decoration: BoxDecoration(
  ///     gradient: LinearGradient(colors: AppTheme.getGradientColors()),
  ///   ),
  /// )
  /// ```
  static List<Color> getGradientColors() {
    return [Colors.blue.shade100, Colors.blue.shade50];
  }
  
  /// Returns the appropriate color based on status string
  /// 
  /// Maps status strings to their corresponding theme colors:
  /// - 'PENDING' → [warningColor] (Orange)
  /// - 'APPROVED' → [successColor] (Green)
  /// - 'REJECTED' → [errorColor] (Red)
  /// - Default → [textSecondary] (Gray)
  /// 
  /// Parameters:
  ///   - [status]: Status string (case-insensitive)
  /// 
  /// Returns:
  ///   [Color] corresponding to the status
  /// 
  /// Example:
  /// ```dart
  /// Container(
  ///   color: AppTheme.getStatusColor('APPROVED'),
  ///   child: Text('Approved'),
  /// )
  /// ```
  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return warningColor;
      case 'APPROVED':
        return successColor;
      case 'REJECTED':
        return errorColor;
      default:
        return textSecondary;
    }
  }
}


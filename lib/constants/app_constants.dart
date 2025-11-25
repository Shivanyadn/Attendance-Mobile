/// App Constants
/// 
/// Contains all application-wide constants including:
/// - App information (name, version)
/// - User roles and permissions
/// - Project lists
/// - Status values
/// - SharedPreferences keys
/// - Configuration values
/// - Error messages
/// 
/// This class provides a centralized location for all constants to ensure
/// consistency across the application and ease of maintenance.
/// 
/// Usage:
/// ```dart
/// // Access app name
/// final name = AppConstants.appName;
/// 
/// // Access user roles
/// final roles = AppConstants.userRoles;
/// 
/// // Access SharedPreferences keys
/// final token = prefs.getString(AppConstants.keyAuthToken);
/// ```

class AppConstants {
  // ==================== App Information ====================
  
  /// Application name displayed in the app
  static const String appName = "Employee Management App";
  
  /// Current application version
  static const String appVersion = "1.0.0";
  
  // ==================== User Roles ====================
  
  /// Available user roles in the system
  /// 
  /// Roles are used for authorization and access control.
  /// Order: User, Manager, HR, Admin, SuperAdmin
  static const List<String> userRoles = ["User", "Manager", "HR", "Admin", "SuperAdmin"];
  
  // ==================== Projects List ====================
  
  /// List of all available projects in the system
  /// 
  /// Used in registration and project assignment screens.
  /// Projects are displayed in dropdowns and selection lists.
  static const List<String> projects = [
    'Hoysala Habitat',
    'UST',
    'Bizongo',
    'L&T Phase 1',
    'NR Orchid Gardenia',
    'Jain Heights East Parade',
    'JC Pro Academy',
    'Zetwork',
    'Shapoorji Pallonji Pask West',
    'Kolte Patil I Towers',
    'Ultimate Signature',
    'Dream Craft/QuantumLeaf',
    'Hanto',
    'Kolte Patil Mirabilis',
    'Kolte Patil Raaga',
    'Rico Winery Pvt Ltd',
    'Mana Foundation',
    'Salarpuria Sattva Northland',
    'L&T FMS',
    'L&T Security',
    'BIEC',
    'Whilising Wood',
    'BCD Travels',
    'Arvind',
    'Exozen',
    'Others'
  ];
  
  // ==================== Attendance Types ====================
  
  /// Office-based attendance type
  /// Used when employee is working from office location
  static const String attendanceTypeOffice = "office";
  
  /// Remote work attendance type
  /// Used when employee is working remotely
  static const String attendanceTypeRemote = "remote";
  
  /// In-house attendance type
  /// Used for specific in-house work scenarios
  static const String attendanceTypeInHouse = "inhouse";
  
  // ==================== Leave Status ====================
  
  /// Leave request status: Pending approval
  static const String leaveStatusPending = "PENDING";
  
  /// Leave request status: Approved
  static const String leaveStatusApproved = "APPROVED";
  
  /// Leave request status: Rejected
  static const String leaveStatusRejected = "REJECTED";
  
  // ==================== SharedPreferences Keys ====================
  
  /// Key for storing authentication token
  /// Used to maintain user session
  static const String keyAuthToken = "auth_token";
  
  /// Key for storing user's email/username
  static const String keyUserName = "userName";
  
  /// Key for storing employee ID
  static const String keyEmployeeId = "employeeId";
  
  /// Key for storing user role
  static const String keyUserRole = "userRole";
  
  /// Key for storing user ID
  static const String keyUserId = "userId";
  
  /// Key for storing user's full name
  static const String keyName = "name";
  
  /// Key for storing employee photo URL
  static const String keyEmployeePhoto = "employeePhoto";
  
  /// Key for storing saved email (remember me feature)
  static const String keySavedEmail = "saved_email";
  
  /// Key for storing saved password (remember me feature)
  static const String keySavedPassword = "saved_password";
  
  // ==================== Location Settings ====================
  
  /// Interval in minutes for location updates
  /// Location is updated every 5 minutes during active tracking
  static const int locationUpdateIntervalMinutes = 5;
  
  /// Minimum distance in meters before location update is triggered
  /// Helps reduce unnecessary location updates
  static const double locationDistanceFilter = 10.0; // meters
  
  // ==================== Date Formats ====================
  
  /// Standard date format: yyyy-MM-dd
  /// Example: 2024-12-25
  static const String dateFormat = "yyyy-MM-dd";
  
  /// Date and time format: yyyy-MM-dd HH:mm:ss
  /// Example: 2024-12-25 14:30:00
  static const String dateTimeFormat = "yyyy-MM-dd HH:mm:ss";
  
  // ==================== Error Messages ====================
  
  /// Generic network error message
  /// Displayed when network requests fail
  static const String errorNetwork = "Network error. Please check your internet connection.";
  
  /// Generic error message for unexpected errors
  static const String errorGeneric = "An error occurred. Please try again.";
  
  /// Login failure error message
  static const String errorLoginFailed = "Login failed. Please check your credentials.";
  
  /// Registration failure error message
  static const String errorRegistrationFailed = "Registration failed. Please try again.";
}


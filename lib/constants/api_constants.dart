/// API Constants
/// 
/// Contains all API endpoints, base URLs, and URL builder methods.
/// This class provides a centralized location for all API-related constants
/// to ensure consistency and ease of maintenance.
/// 
/// Usage:
/// ```dart
/// // Build a simple URL
/// final url = ApiConstants.buildUrl(ApiConstants.loginEndpoint);
/// 
/// // Build URL with query parameters
/// final url = ApiConstants.buildUrlWithQuery(
///   ApiConstants.monthlyStats(employeeId),
///   {'month': '12', 'year': '2024'},
/// );
/// ```

class ApiConstants {
  // ==================== Base Configuration ====================
  
  /// Base URL for all API endpoints
  /// 
  /// Change this to point to your API server
  static const String baseUrl = "https://cafm.zenapi.co.in/api";
  
  // ==================== Authentication Endpoints ====================
  
  /// User registration endpoint
  /// POST /auth/register
  static const String registerEndpoint = "/auth/register";
  
  /// User login endpoint
  /// POST /auth/login
  static const String loginEndpoint = "/auth/login";
  
  /// Request password reset endpoint
  /// POST /auth/request-password-reset
  static const String requestPasswordResetEndpoint = "/auth/request-password-reset";
  
  /// Reset password endpoint
  /// POST /auth/auth/reset-password
  static const String resetPasswordEndpoint = "/auth/auth/reset-password";
  
  // ==================== Attendance Endpoints ====================
  
  /// Mark attendance with photo endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/attendance/{employeeId}/mark-with-photo"
  /// POST /attendance/{employeeId}/mark-with-photo
  static String attendanceWithPhoto(String employeeId) => "/attendance/$employeeId/mark-with-photo";
  
  /// Get attendance report endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/attendance/{employeeId}/report"
  /// GET /attendance/{employeeId}/report?startDate={date}&endDate={date}
  static String attendanceReport(String employeeId) => "/attendance/$employeeId/report";
  
  /// Get monthly statistics endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/attendance/{employeeId}/monthly-stats"
  /// GET /attendance/{employeeId}/monthly-stats?month={month}&year={year}
  static String monthlyStats(String employeeId) => "/attendance/$employeeId/monthly-stats";
  
  /// Get recent activities endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/attendance/{employeeId}/recent-activities"
  /// GET /attendance/{employeeId}/recent-activities
  static String recentActivities(String employeeId) => "/attendance/$employeeId/recent-activities";
  
  /// Get performance overview endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/attendance/{employeeId}/performance"
  /// GET /attendance/{employeeId}/performance?startDate={date}&endDate={date}
  static String performanceOverview(String employeeId) => "/attendance/$employeeId/performance";
  
  // ==================== Leave Management Endpoints ====================
  
  /// Request leave endpoint
  /// POST /leave/request
  static const String requestLeaveEndpoint = "/leave/request";
  
  /// Get leave balance endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/leave/balance/{employeeId}"
  /// GET /leave/balance/{employeeId}
  static String leaveBalance(String employeeId) => "/leave/balance/$employeeId";
  
  /// Get leave history endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/leave/history/{employeeId}"
  /// GET /leave/history/{employeeId}
  static String leaveHistory(String employeeId) => "/leave/history/$employeeId";
  
  // ==================== Salary Endpoints ====================
  
  /// Get monthly salary endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  ///   - [month]: Month in format "MM" or "YYYY-MM"
  /// 
  /// Returns: "/salary/monthly/{employeeId}/{month}"
  /// POST /salary/monthly/{employeeId}/{month}
  static String monthlySalary(String employeeId, String month) => "/salary/monthly/$employeeId/$month";
  
  /// Get salary history endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/salary/history/{employeeId}"
  /// POST /salary/history/{employeeId}
  static String salaryHistory(String employeeId) => "/salary/history/$employeeId";
  
  // ==================== Employee Endpoints ====================
  
  /// Get employee QR code data endpoint
  /// 
  /// Parameters:
  ///   - [employeeId]: The employee's unique identifier
  /// 
  /// Returns: "/qr-code/{employeeId}"
  /// GET /qr-code/{employeeId}
  static String employeeQRCode(String employeeId) => "/qr-code/$employeeId";
  
  // ==================== Project Endpoints ====================
  
  /// Get all projects endpoint
  /// GET /projects
  static const String projectsEndpoint = "/projects";
  
  /// Alternative projects endpoint
  /// GET /project/projects
  static const String projectProjectsEndpoint = "/project/projects";
  
  // ==================== Location Endpoints ====================
  
  /// Update location endpoint
  /// POST /location/update
  static const String updateLocationEndpoint = "/location/update";
  
  // ==================== URL Builder Methods ====================
  
  /// Builds a complete URL from an endpoint
  /// 
  /// Parameters:
  ///   - [endpoint]: The API endpoint path (e.g., "/auth/login")
  /// 
  /// Returns:
  ///   A complete [Uri] object with the base URL and endpoint
  /// 
  /// Example:
  /// ```dart
  /// final url = ApiConstants.buildUrl(ApiConstants.loginEndpoint);
  /// // Returns: https://cafm.zenapi.co.in/api/auth/login
  /// ```
  static Uri buildUrl(String endpoint) {
    return Uri.parse('$baseUrl$endpoint');
  }
  
  /// Builds a complete URL with query parameters
  /// 
  /// Parameters:
  ///   - [endpoint]: The API endpoint path
  ///   - [queryParams]: Map of query parameter key-value pairs
  /// 
  /// Returns:
  ///   A complete [Uri] object with query parameters
  /// 
  /// Example:
  /// ```dart
  /// final url = ApiConstants.buildUrlWithQuery(
  ///   ApiConstants.monthlyStats('EMP001'),
  ///   {'month': '12', 'year': '2024'},
  /// );
  /// // Returns: https://cafm.zenapi.co.in/api/attendance/EMP001/monthly-stats?month=12&year=2024
  /// ```
  static Uri buildUrlWithQuery(String endpoint, Map<String, String> queryParams) {
    return Uri.parse('$baseUrl$endpoint').replace(queryParameters: queryParams);
  }
}


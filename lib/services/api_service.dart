// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import 'location_service.dart';

class ApiService {
  // Registration API
  static Future<Map<String, dynamic>> registerUser(Map<String, dynamic> payload) async {
    final url = ApiConstants.buildUrl(ApiConstants.registerEndpoint);
    
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'Registration failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  // Login API
  static Future<Map<String, dynamic>> loginUser(Map<String, dynamic> payload) async {
    final url = ApiConstants.buildUrl(ApiConstants.loginEndpoint);

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(payload),
    );
    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final data = responseData['data'];
      
      // Start location tracking after successful login
      _startLocationTracking(data['user']['id']);
      
      return {
        'success': true,
        'data': {
          'token': data['token'] ?? '',
          'user': data['user'] ?? {},
        },
        'message': responseData['message'] ?? 'Login successful',
      };
    } else {
      final errorData = json.decode(response.body);
      return {
        'success': false,
        'message': errorData['message'] ?? 'Login failed',
      };
    }
  } catch (e) {
    return {
      'success': false,
      'message': 'An unexpected error occurred: $e',
    };
  }
}

  // Method for password reset request (Forgot Password)
  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    final url = ApiConstants.buildUrl(ApiConstants.requestPasswordResetEndpoint);
    
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({"email": email}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'message': 'Failed to send reset token: ${response.body}',
        };
      }
    } catch (e) {
      return {
        'message': 'Error occurred: $e',
      };
    }
  }

  // Method to reset the password using the token and new password
  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    final url = ApiConstants.buildUrl(ApiConstants.resetPasswordEndpoint);
  
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'token': token,
        'newPassword': newPassword,
      }),
    );
    
    print("Status Code: ${response.statusCode}");  // Log status code
    print("Response: ${response.body}");  // Log response body

    final responseBody = json.decode(response.body);

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': responseBody['message'] ?? 'Password updated successfully',
      };
    } else {
      return {
        'success': false,
        'message': responseBody['message'] ?? 'Failed to reset password',
      };
    }
  } catch (e) {
    return {
      'success': false,
      'message': 'An error occurred: $e',
    };
  }
}


  // Fetch KYC details by employee ID
  static Future<Map<String, dynamic>> fetchKYCDetails(String employeeId) async {
    final url = Uri.parse('$baseUrl/kyc/$employeeId');
    
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'Failed to fetch KYC details'};
      }
    } catch (e) {
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

 
static Future<Map<String, dynamic>> markAttendanceWithPhoto(
    String employeeId, String photoPath, double latitude, double longitude) async {
  final url = Uri.parse('$baseUrl/attendance/$employeeId/mark-with-photo');

  try {
    final photoBytes = await File(photoPath).readAsBytes();
    final photoBase64 = base64Encode(photoBytes);

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'photo': 'data:image/png;base64,$photoBase64',
        'latitude': latitude,
        'longitude': longitude,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      return {'success': false, 'message': 'Failed to mark attendance'};
    }
  } catch (e) {
    return {'success': false, 'message': 'An error occurred: $e'};
  }
}


 // Method to get a specific project by its name
  Future<Map<String, dynamic>> getProject(String name) async {
    final Uri url = Uri.parse('$baseUrl/project/projects');

    try {
      // Sending the GET request
      final response = await http.get(url);

      // Checking the response status
      if (response.statusCode == 200) {
        // If the server returns a 200 OK, parse the response
        return json.decode(response.body);
      } else if (response.statusCode == 404) {
        // Project not found
        throw Exception('Project not found');
      } else {
        // Handle other response errors
        throw Exception('Error fetching project: ${response.body}');
      }
    } catch (e) {
      // Handling network or other errors
      throw Exception('Error fetching project: $e');
    }
  }


// Method to get all projects
static Future<List<dynamic>> getAllProjects() async {
  final Uri url = Uri.parse('$baseUrl/project/projects'); // Adjust the endpoint as needed

  try {
    // Sending the GET request
    final response = await http.get(url);

    // Checking the response status
    if (response.statusCode == 200) {
      // If the server returns a 200 OK, parse the response
      return json.decode(response.body);
    } else {
      // Handle other response errors
      throw Exception('Error fetching projects: ${response.body}');
    }
  } catch (e) {
    // Handling network or other errors
    throw Exception('Error fetching projects: $e');
  }
}


 static Future<Map<String, dynamic>?> fetchEmployeeByQRCode(String qrCode) async {
    final response = await http.get(Uri.parse('$baseUrl/employee/$qrCode'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return null;
    }
  }
  
  static Future<Map<String, dynamic>> fetchEmployeeQRCode(String employeeId) async {
    final url = ApiConstants.buildUrl(ApiConstants.employeeQRCode(employeeId));
  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      
      // Make sure to include workType in the returned data
      if (responseData['workType'] != null) {
        // If workType is directly in the response
        return responseData;
      } else if (responseData['personalDetails'] != null) {
        // If workType might be nested in personalDetails
        if (responseData['personalDetails']['workType'] == null) {
          // Add workType if it's missing but exists in the API response
          responseData['personalDetails']['workType'] = 'office'; // Default to office if not specified
        }
        return responseData;
      }
      return responseData;
    } else {
      print("Error: ${response.statusCode} - ${response.body}");
      return {"error": "Failed to load employee data"};
    }
  } catch (e) {
    print("Exception in fetchEmployeeQRCode: $e");
    return {"error": "Network error"};
  }
}


  // Update the submitAttendance method to handle all the new parameters
  static Future<Map<String, dynamic>> submitAttendance({
    required String employeeId,
    required String photoBase64,
    required double latitude,
    required double longitude,
    required String attendanceType,
    String? purpose,
    String? description,
    String? visitPhotoBase64,
  }) async {
    final url = ApiConstants.buildUrl(ApiConstants.attendanceWithPhoto(employeeId));
  
  Map<String, dynamic> body = {
    'photo': photoBase64,
    'latitude': latitude,
    'longitude': longitude,
    'attendanceType': attendanceType,
    'timestamp': DateTime.now().toIso8601String(),
  };

  if (purpose != null) body['purpose'] = purpose;
  if (description != null) body['description'] = description;
  if (visitPhotoBase64 != null) body['visitPhoto'] = visitPhotoBase64;

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      return responseData;
    } else {
      throw Exception('Failed to submit attendance');
    }
  } catch (e) {
    throw Exception('Network error: $e');
  }
}

  static Future<Map<String, dynamic>> updateLocation(Map<String, dynamic> locationData) async {
    final url = ApiConstants.buildUrl(ApiConstants.updateLocationEndpoint);
  
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(locationData),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update location');
    }
  } catch (e) {
    throw Exception('Network error: $e');
  }
}



  static Future<Map<String, dynamic>> requestLeave(Map<String, dynamic> leaveRequest) async {
    final url = ApiConstants.buildUrl(ApiConstants.requestLeaveEndpoint);
    
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(leaveRequest),
      );

      if (response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Leave request submitted successfully',
          'data': json.decode(response.body)
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Failed to submit leave request'
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e'
      };
    }
  }

  static Future<Map<String, dynamic>> fetchLeaveBalances(String employeeId) async {
    final url = ApiConstants.buildUrl(ApiConstants.leaveBalance(employeeId));
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to fetch leave balances');
      }
    } catch (e) {
      throw Exception('Error connecting to the server: $e');
    }
  }

  static Future<Map<String, dynamic>> getLeaveHistory(String employeeId) async {
    final url = ApiConstants.buildUrl(ApiConstants.leaveHistory(employeeId));
    
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'Failed to fetch leave history'};
      }
    } catch (e) {
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPerformanceOverview(String employeeId, {DateTime? startDate, DateTime? endDate}) async {
    final url = ApiConstants.buildUrlWithQuery(
      ApiConstants.performanceOverview(employeeId),
      {
        if (startDate != null) 'startDate': startDate.toIso8601String().split('T')[0],
        if (endDate != null) 'endDate': endDate.toIso8601String().split('T')[0],
      },
    );
    
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch performance overview',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getMonthlyStats(String employeeId, {int? month, int? year}) async {
    final url = ApiConstants.buildUrlWithQuery(
      ApiConstants.monthlyStats(employeeId),
      {
        if (month != null) 'month': month.toString(),
        if (year != null) 'year': year.toString(),
      },
    );
    
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch monthly statistics',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred: $e',
      };
    }
  }


  static Future<Map<String, dynamic>> getRecentActivities(String employeeId) async {
    final url = ApiConstants.buildUrl(ApiConstants.recentActivities(employeeId));
    
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'success': false, 'message': 'Failed to fetch activities'};
      }
    } catch (e) {
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  // Add this method to fetch monthly salary
  static Future<Map<String, dynamic>> getMonthlySalary(String employeeId, String month, String password) async {
    final url = ApiConstants.buildUrl(ApiConstants.monthlySalary(employeeId, month));
  
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'password': password
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      return {'success': false, 'message': 'Failed to fetch salary details'};
    }
  } catch (e) {
    return {'success': false, 'message': 'An error occurred: $e'};
  }
}

  static Future<Map<String, dynamic>> getSalaryHistory(String employeeId, String startDate, String endDate, String password) async {
    final url = ApiConstants.buildUrl(ApiConstants.salaryHistory(employeeId));
  
  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'password': password,
        'startDate': startDate,
        'endDate': endDate
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      return {
        'success': false,
        'message': 'Failed to fetch salary history',
      };
    }
  } catch (e) {
    return {
      'success': false,
      'message': 'An error occurred: $e',
    };
  }
}

  static Future<Map<String, dynamic>> getNewAttendanceReport(
    String employeeId,
    String startDate,
    String endDate,
  ) async {
    final url = ApiConstants.buildUrlWithQuery(
      ApiConstants.attendanceReport(employeeId),
      {
        'startDate': startDate,
        'endDate': endDate,
      },
    );
  
  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      return responseData; // Return the entire response including success flag
    } else {
      throw Exception('Failed to load attendance report');
    }
  } catch (e) {
    throw Exception('Error: $e');
  }
}

  // Helper method for headers
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAuthToken);
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Method to fetch all projects
  static Future<List<Map<String, dynamic>>> fetchProjects() async {
    try {
      final response = await http.get(
        ApiConstants.buildUrl(ApiConstants.projectsEndpoint),
        headers: await _getHeaders(),
      );

if (response.statusCode == 200) {
final data = json.decode(response.body);
if (data['projects'] != null) {
return List<Map<String, dynamic>>.from(data['projects']);
}
}
return [];
} catch (e) {
print('Error fetching projects: $e');
return [];
}


}
  static void _startLocationTracking(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyEmployeeId, userId);
    await LocationService.startTracking();
  }

  static void stopLocationTracking() {
    LocationService.stopTracking();
  }


}





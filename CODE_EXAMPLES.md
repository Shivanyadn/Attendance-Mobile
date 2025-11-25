# Code Examples

Practical code examples for common tasks in the Employee Management App.

## Table of Contents

- [Navigation](#navigation)
- [API Calls](#api-calls)
- [Location Services](#location-services)
- [SharedPreferences](#sharedpreferences)
- [Theme Usage](#theme-usage)
- [Constants Usage](#constants-usage)

---

## Navigation

### Navigate to Attendance Screen

```dart
import 'package:employee_management_app/config/routes.dart';

// Using helper method
AppRoutes.navigateToAttendance(context);

// Or using route name directly
Navigator.pushReplacementNamed(context, AppRoutes.attendance);
```

### Navigate to Login Screen

```dart
// Using helper method
AppRoutes.navigateToLogin(context);

// Or using route name
Navigator.pushReplacementNamed(context, AppRoutes.login);
```

### Navigate with Data

```dart
// Push a new route
Navigator.pushNamed(context, AppRoutes.register);

// Pop current route
Navigator.pop(context);

// Pop with result
Navigator.pop(context, resultData);
```

---

## API Calls

### User Login

```dart
import 'package:employee_management_app/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:employee_management_app/constants/app_constants.dart';

Future<void> login(String email, String password) async {
  try {
    final response = await ApiService.loginUser({
      'email': email,
      'password': password,
    });
    
    if (response['success'] == true) {
      final data = response['data'];
      final prefs = await SharedPreferences.getInstance();
      
      // Save token
      await prefs.setString(AppConstants.keyAuthToken, data['token']);
      
      // Save user data
      final user = data['user'];
      await prefs.setString(AppConstants.keyEmployeeId, user['employeeId']);
      await prefs.setString(AppConstants.keyUserName, user['email']);
      
      // Navigate to attendance
      AppRoutes.navigateToAttendance(context);
    } else {
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'])),
      );
    }
  } catch (e) {
    // Handle error
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
}
```

### Submit Attendance

```dart
import 'package:employee_management_app/services/api_service.dart';
import 'dart:convert';
import 'dart:io';

Future<void> markAttendance(String employeeId, File photoFile) async {
  try {
    // Convert image to base64
    final imageBytes = await photoFile.readAsBytes();
    final base64Image = "data:image/png;base64,${base64Encode(imageBytes)}";
    
    // Get location
    final position = await LocationService.getCurrentLocation();
    
    // Submit attendance
    final response = await ApiService.submitAttendance(
      employeeId: employeeId,
      photoBase64: base64Image,
      latitude: position!.latitude,
      longitude: position.longitude,
      attendanceType: AppConstants.attendanceTypeOffice,
    );
    
    if (response['success'] == true) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance marked successfully')),
      );
    }
  } catch (e) {
    // Handle error
    print('Error: $e');
  }
}
```

### Get Monthly Statistics

```dart
Future<void> loadMonthlyStats(String employeeId) async {
  try {
    final now = DateTime.now();
    final response = await ApiService.getMonthlyStats(
      employeeId,
      month: now.month,
      year: now.year,
    );
    
    if (response['success'] != false) {
      final data = response['data'];
      final presentDays = data['presentDays'] ?? 0;
      final absentDays = data['absentDays'] ?? 0;
      
      // Use the data
      setState(() {
        _presentDays = presentDays;
        _absentDays = absentDays;
      });
    }
  } catch (e) {
    print('Error loading stats: $e');
  }
}
```

### Request Leave

```dart
Future<void> submitLeaveRequest({
  required String employeeId,
  required DateTime startDate,
  required DateTime endDate,
  required String leaveType,
  required String reason,
}) async {
  try {
    final response = await ApiService.requestLeave({
      'employeeId': employeeId,
      'startDate': startDate.toIso8601String().split('T')[0],
      'endDate': endDate.toIso8601String().split('T')[0],
      'leaveType': leaveType,
      'reason': reason,
    });
    
    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Leave request submitted')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response['message'] ?? 'Failed')),
      );
    }
  } catch (e) {
    print('Error: $e');
  }
}
```

---

## Location Services

### Start Location Tracking

```dart
import 'package:employee_management_app/services/location_service.dart';

// Start tracking (usually after login)
await LocationService.startTracking();

// Location updates are automatically sent to server
```

### Stop Location Tracking

```dart
// Stop tracking (usually on logout)
LocationService.stopTracking();
```

### Get Current Location

```dart
import 'package:geolocator/geolocator.dart';

Future<void> getCurrentLocation() async {
  try {
    final position = await LocationService.getCurrentLocation();
    
    if (position != null) {
      print('Latitude: ${position.latitude}');
      print('Longitude: ${position.longitude}');
    }
  } catch (e) {
    print('Error getting location: $e');
  }
}
```

### Check Location Permission

```dart
import 'package:geolocator/geolocator.dart';

Future<bool> checkLocationPermission() async {
  LocationPermission permission = await Geolocator.checkPermission();
  
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  
  return permission != LocationPermission.denied &&
         permission != LocationPermission.deniedForever;
}
```

---

## SharedPreferences

### Save Data

```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'package:employee_management_app/constants/app_constants.dart';

Future<void> saveUserData(String token, String employeeId) async {
  final prefs = await SharedPreferences.getInstance();
  
  await prefs.setString(AppConstants.keyAuthToken, token);
  await prefs.setString(AppConstants.keyEmployeeId, employeeId);
}
```

### Read Data

```dart
Future<Map<String, String?>> loadUserData() async {
  final prefs = await SharedPreferences.getInstance();
  
  return {
    'token': prefs.getString(AppConstants.keyAuthToken),
    'employeeId': prefs.getString(AppConstants.keyEmployeeId),
    'userName': prefs.getString(AppConstants.keyUserName),
  };
}
```

### Clear Data

```dart
Future<void> clearUserData() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
}
```

---

## Theme Usage

### Using Theme Colors

```dart
import 'package:employee_management_app/config/theme.dart';

// Primary color
Container(
  color: AppTheme.primaryColor,
  child: Text('Primary'),
)

// Status colors
Container(
  color: AppTheme.getStatusColor('APPROVED'), // Green
  child: Text('Approved'),
)

Container(
  color: AppTheme.getStatusColor('PENDING'), // Orange
  child: Text('Pending'),
)
```

### Using Gradient Colors

```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: AppTheme.getGradientColors(),
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ),
  child: Text('Gradient Background'),
)
```

### Custom Theme in Widget

```dart
Theme(
  data: Theme.of(context).copyWith(
    primaryColor: AppTheme.primaryColor,
  ),
  child: ElevatedButton(
    onPressed: () {},
    child: Text('Themed Button'),
  ),
)
```

---

## Constants Usage

### Using API Constants

```dart
import 'package:employee_management_app/constants/api_constants.dart';

// Build URL
final url = ApiConstants.buildUrl(ApiConstants.loginEndpoint);

// Build URL with query parameters
final url = ApiConstants.buildUrlWithQuery(
  ApiConstants.monthlyStats('EMP001'),
  {'month': '12', 'year': '2024'},
);
```

### Using App Constants

```dart
import 'package:employee_management_app/constants/app_constants.dart';

// User roles
final roles = AppConstants.userRoles;

// Projects
final projects = AppConstants.projects;

// Attendance types
final type = AppConstants.attendanceTypeOffice;

// Leave status
final status = AppConstants.leaveStatusApproved;

// SharedPreferences keys
final token = prefs.getString(AppConstants.keyAuthToken);
```

---

## Error Handling Pattern

### Standard Error Handling

```dart
Future<void> apiCall() async {
  try {
    final response = await ApiService.someMethod();
    
    if (response['success'] == true) {
      // Handle success
      handleSuccess(response['data']);
    } else {
      // Handle API error
      showError(response['message'] ?? AppConstants.errorGeneric);
    }
  } catch (e) {
    // Handle network/exception error
    showError(AppConstants.errorNetwork);
    print('Error: $e');
  }
}

void showError(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: AppTheme.errorColor,
    ),
  );
}
```

---

## Loading States

### Show Loading Indicator

```dart
bool _isLoading = false;

Future<void> loadData() async {
  setState(() => _isLoading = true);
  
  try {
    final data = await ApiService.getData();
    // Process data
  } finally {
    setState(() => _isLoading = false);
  }
}

@override
Widget build(BuildContext context) {
  if (_isLoading) {
    return const Center(child: CircularProgressIndicator());
  }
  
  return YourContent();
}
```

---

## Form Validation

### Text Field Validation

```dart
final _formKey = GlobalKey<FormState>();
final _emailController = TextEditingController();

Form(
  key: _formKey,
  child: TextFormField(
    controller: _emailController,
    decoration: InputDecoration(labelText: 'Email'),
    validator: (value) {
      if (value == null || value.isEmpty) {
        return 'Please enter email';
      }
      if (!value.contains('@')) {
        return 'Please enter valid email';
      }
      return null;
    },
  ),
)

// Validate form
if (_formKey.currentState!.validate()) {
  // Form is valid
  submitForm();
}
```

---

## Date Formatting

### Format Dates

```dart
import 'package:intl/intl.dart';
import 'package:employee_management_app/constants/app_constants.dart';

// Format date
final date = DateTime.now();
final formatted = DateFormat(AppConstants.dateFormat).format(date);
// Output: 2024-12-25

// Format date and time
final formattedDateTime = DateFormat(AppConstants.dateTimeFormat).format(date);
// Output: 2024-12-25 14:30:00
```

---

## Image Handling

### Pick and Convert Image

```dart
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';

Future<String?> pickAndConvertImage() async {
  final picker = ImagePicker();
  final image = await picker.pickImage(source: ImageSource.camera);
  
  if (image != null) {
    final imageBytes = await File(image.path).readAsBytes();
    final base64Image = base64Encode(imageBytes);
    return "data:image/png;base64,$base64Image";
  }
  
  return null;
}
```

---

## Best Practices

1. **Always use constants** instead of magic strings
2. **Handle errors gracefully** with try-catch blocks
3. **Show loading states** during async operations
4. **Validate user input** before API calls
5. **Use helper methods** from AppRoutes for navigation
6. **Save sensitive data** in SharedPreferences securely
7. **Check permissions** before using location/camera
8. **Use theme colors** for consistent UI

---

For more examples, explore the actual implementation in the `lib/screens/` directory.


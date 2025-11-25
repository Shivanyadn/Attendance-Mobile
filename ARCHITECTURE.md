# Architecture Documentation

## Overview

The Employee Management App follows a **layered architecture** pattern with clear separation of concerns. This document provides a comprehensive overview of the application's architecture, design patterns, and component interactions.

## Architecture Layers

### 1. Presentation Layer (`lib/screens/`)

**Purpose**: Handles all UI components and user interactions.

**Components**:
- **Auth Screens**: Login, Registration, Password Reset
- **Attendance Screens**: Dashboard, QR Scanner, Reports, Camera
- **Tab Screens**: Attendance, Leave, Salary

**Responsibilities**:
- Display UI to users
- Handle user input
- Manage local state
- Navigate between screens
- Call service layer methods

**State Management**:
- Uses Flutter's built-in `StatefulWidget` for local state
- SharedPreferences for persistent data storage

### 2. Business Logic Layer (`lib/services/`)

**Purpose**: Contains all business logic and data operations.

#### API Service (`api_service.dart`)

**Responsibilities**:
- Make HTTP requests to backend API
- Handle request/response transformation
- Manage authentication tokens
- Error handling and retry logic

**Key Methods**:
```dart
- registerUser()      // User registration
- loginUser()         // User authentication
- submitAttendance()  // Mark attendance
- getMonthlyStats()   // Get statistics
- requestLeave()      // Submit leave request
- getLeaveHistory()   // Fetch leave records
```

**Error Handling**:
- Try-catch blocks for network errors
- Returns structured error responses
- Logs errors for debugging

#### Location Service (`location_service.dart`)

**Responsibilities**:
- Track user location
- Update location to server
- Manage location permissions
- Provide current location

**Features**:
- Background location tracking
- Configurable update intervals
- Distance-based filtering

### 3. Configuration Layer (`lib/config/`)

**Purpose**: Manages app-wide configuration and setup.

#### App Config (`app_config.dart`)

**Responsibilities**:
- Initialize app on startup
- Setup error handling
- Request permissions
- Configure app settings

**Initialization Flow**:
1. Setup error handlers
2. Initialize Flutter bindings
3. Request location permissions (if not web)
4. Run the app

#### Routes (`routes.dart`)

**Responsibilities**:
- Define all app routes
- Provide navigation helpers
- Map routes to screens

**Route Structure**:
```dart
- /                    → LoginScreen
- /register           → RegistrationScreen
- /forgot-password     → ForgotPasswordScreen
- /attendance         → AttendanceScreen
- /attendance-report   → ReportScreen
```

**Navigation Helpers**:
- `navigateToLogin()`
- `navigateToAttendance()`
- `navigateToRegister()`
- `navigateToForgotPassword()`

#### Theme (`theme.dart`)

**Responsibilities**:
- Define app-wide theme
- Provide color schemes
- Configure component styles
- Status color mapping

**Theme Components**:
- Primary colors
- Status colors (success, error, warning)
- Text styles
- Button themes
- Input decoration themes

### 4. Constants Layer (`lib/constants/`)

**Purpose**: Centralizes all constants and configuration values.

#### API Constants (`api_constants.dart`)

**Contains**:
- Base URL
- All API endpoints
- URL builder methods

**Benefits**:
- Single source of truth for endpoints
- Easy to update API URLs
- Type-safe endpoint generation

#### App Constants (`app_constants.dart`)

**Contains**:
- App information (name, version)
- User roles
- Project list
- SharedPreferences keys
- Status values
- Location settings
- Error messages

**Benefits**:
- No magic strings
- Easy configuration
- Consistent values across app

## Data Flow

### Authentication Flow

```
User Input → LoginScreen → ApiService.loginUser() → Backend API
                                                      ↓
User Data ← SharedPreferences ← Response ← API Response
```

### Attendance Flow

```
User Action → QRScannerPage → CameraScreen → ApiService.submitAttendance()
                                                      ↓
Success Message ← UI Update ← Response ← Backend API
```

### Location Tracking Flow

```
App Start → LocationService.startTracking() → Geolocator Stream
                                                      ↓
Location Update → ApiService.updateLocation() → Backend API
```

## Design Patterns Used

### 1. Singleton Pattern
- **ApiService**: Static methods for API calls
- **LocationService**: Static methods for location tracking
- **AppRoutes**: Static route definitions

### 2. Factory Pattern
- **AppTheme.getTheme()**: Creates theme configuration
- **ApiConstants.buildUrl()**: Creates URL instances

### 3. Repository Pattern (Implicit)
- **ApiService**: Acts as repository for API data
- **LocationService**: Acts as repository for location data

### 4. Observer Pattern
- **LocationService**: Uses Stream for location updates
- **StatefulWidget**: Uses setState for UI updates

## Component Interactions

### Screen → Service Interaction

```dart
// Example: Login Screen
class LoginScreen {
  void handleLogin() {
    // 1. Get user input
    final email = emailController.text;
    final password = passwordController.text;
    
    // 2. Call service
    final response = await ApiService.loginUser({
      'email': email,
      'password': password,
    });
    
    // 3. Handle response
    if (response['success']) {
      // Save token
      await prefs.setString('auth_token', response['data']['token']);
      
      // Navigate
      AppRoutes.navigateToAttendance(context);
    }
  }
}
```

### Service → API Interaction

```dart
// Example: API Service
class ApiService {
  static Future<Map<String, dynamic>> loginUser(payload) async {
    // 1. Build URL using constants
    final url = ApiConstants.buildUrl(ApiConstants.loginEndpoint);
    
    // 2. Make HTTP request
    final response = await http.post(url, body: json.encode(payload));
    
    // 3. Parse response
    final data = json.decode(response.body);
    
    // 4. Return structured response
    return {
      'success': response.statusCode == 200,
      'data': data,
    };
  }
}
```

## State Management

### Local State
- Uses `StatefulWidget` for component-level state
- `setState()` for UI updates
- Controllers for form inputs

### Persistent State
- **SharedPreferences** for:
  - Authentication tokens
  - User data
  - Settings
  - Remember me functionality

### Global State
- No global state management library
- Services maintain their own state (LocationService)
- Navigation state managed by Flutter

## Error Handling

### Error Handling Strategy

1. **Network Errors**:
   ```dart
   try {
     final response = await http.get(url);
   } catch (e) {
     return {'success': false, 'message': 'Network error'};
   }
   ```

2. **API Errors**:
   ```dart
   if (response.statusCode != 200) {
     return {'success': false, 'message': 'API error'};
   }
   ```

3. **UI Error Display**:
   ```dart
   ScaffoldMessenger.of(context).showSnackBar(
     SnackBar(content: Text(errorMessage)),
   );
   ```

4. **Global Error Handling**:
   ```dart
   FlutterError.onError = (details) {
     // Log error
     // Report to crash analytics
   };
   ```

## Security Considerations

### Authentication
- Token-based authentication
- Tokens stored in SharedPreferences
- Automatic token refresh (if implemented)

### Data Security
- HTTPS for all API calls
- Base64 encoding for images
- Secure password handling

### Location Privacy
- Location only tracked during active sessions
- User can stop tracking
- Location data encrypted in transit

## Performance Optimizations

### Image Handling
- Base64 encoding for transmission
- Image compression before upload
- Caching of profile images

### Location Tracking
- Distance-based filtering (10 meters)
- Time-based updates (5 minutes)
- Background tracking optimization

### API Calls
- Efficient request/response handling
- Error retry logic
- Caching where appropriate

## Testing Strategy

### Unit Testing
- Test service methods
- Test utility functions
- Test constants

### Widget Testing
- Test UI components
- Test user interactions
- Test navigation

### Integration Testing
- Test complete user flows
- Test API integration
- Test location services

## Future Improvements

### Potential Enhancements
1. **State Management**: Consider Provider/Riverpod for complex state
2. **Caching**: Implement response caching
3. **Offline Support**: Add offline data storage
4. **Push Notifications**: Add notification system
5. **Analytics**: Add usage analytics
6. **Biometric Auth**: Add fingerprint/face authentication

## Dependencies

### Core Dependencies
- `flutter`: UI framework
- `http`: HTTP client
- `shared_preferences`: Local storage

### Feature Dependencies
- `geolocator`: Location services
- `camera`: Camera functionality
- `mobile_scanner`: QR scanning
- `google_ml_kit`: ML features
- `table_calendar`: Calendar widget
- `fl_chart`: Charts

## Code Organization Principles

1. **Separation of Concerns**: Each layer has distinct responsibilities
2. **Single Responsibility**: Each class/function has one purpose
3. **DRY (Don't Repeat Yourself)**: Reusable components and constants
4. **KISS (Keep It Simple)**: Simple, readable code
5. **Consistency**: Consistent naming and structure

## Conclusion

This architecture provides:
- **Maintainability**: Clear structure and organization
- **Scalability**: Easy to add new features
- **Testability**: Separated concerns enable testing
- **Readability**: Well-organized and documented code

For questions or improvements, please refer to the main README or create an issue.


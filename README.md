# Employee Management App

A comprehensive Flutter application for employee management with attendance tracking, location services, QR code scanning, and leave management.

## 📋 Table of Contents

- [Features](#features)
- [Project Structure](#project-structure)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [API Documentation](#api-documentation)
- [Code Documentation](#code-documentation)
- [Build Instructions](#build-instructions)
- [Troubleshooting](#troubleshooting)

## ✨ Features

### Authentication
- User login with email and password
- Password reset functionality
- User registration with role selection
- Remember me functionality
- Secure token-based authentication

### Attendance Management
- QR code-based attendance marking
- Photo capture for attendance verification
- Real-time location tracking
- Calendar view of attendance
- Analytics and reports
- Monthly statistics
- Performance overview

### Leave Management
- Leave request submission
- Leave balance tracking
- Leave history view
- Leave status tracking (Pending/Approved/Rejected)

### Additional Features
- Employee profile management
- Salary slip viewing
- Project assignment
- Location tracking
- Face detection for attendance
- Remote attendance support

## 📁 Project Structure

```
lib/
├── config/                    # Application configuration
│   ├── app_config.dart        # App initialization and setup
│   ├── routes.dart            # Route definitions and navigation
│   └── theme.dart             # Theme configuration
├── constants/                 # Application constants
│   ├── api_constants.dart     # API endpoints and URLs
│   └── app_constants.dart     # App-wide constants
├── screens/                   # UI screens
│   ├── auth/                  # Authentication screens
│   │   ├── login_screen.dart
│   │   ├── registration_screen.dart
│   │   ├── forgot_password_screen.dart
│   │   └── reset_password_screen.dart
│   └── attendance/            # Attendance screens
│       ├── attendance_screen.dart
│       ├── camera_screen.dart
│       ├── qr_scanner_page.dart
│       ├── employee_wise_attendance_page.dart
│       ├── report_screen.dart
│       └── tabs/              # Tab screens
│           ├── attendance_tab.dart
│           ├── leave_status_tab.dart
│           ├── leave_summary_tab.dart
│           ├── request_leave_tab.dart
│           └── salary_slip_tab.dart
├── services/                  # Business logic services
│   ├── api_service.dart       # API communication
│   └── location_service.dart  # Location tracking
└── main.dart                  # App entry point
```

## 🏗️ Architecture

### Design Pattern
The application follows a **layered architecture** pattern:

1. **Presentation Layer** (`screens/`)
   - UI components and screens
   - User interactions
   - State management

2. **Business Logic Layer** (`services/`)
   - API communication
   - Data processing
   - Location services

3. **Configuration Layer** (`config/`)
   - App configuration
   - Route management
   - Theme setup

4. **Constants Layer** (`constants/`)
   - API endpoints
   - App constants
   - Configuration values

### Key Components

#### Configuration Files

**`config/app_config.dart`**
- Handles app initialization
- Sets up error handling
- Manages location permissions

**`config/routes.dart`**
- Centralized route definitions
- Navigation helper methods
- Route mapping

**`config/theme.dart`**
- Theme configuration
- Color schemes
- UI styling constants

#### Constants Files

**`constants/api_constants.dart`**
- All API endpoints
- URL builders
- Base URL configuration

**`constants/app_constants.dart`**
- App-wide constants
- User roles
- SharedPreferences keys
- Status values

#### Services

**`services/api_service.dart`**
- All API calls
- Request/response handling
- Error management

**`services/location_service.dart`**
- Location tracking
- GPS services
- Location updates

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.1.0 or higher
- Dart SDK 3.1.0 or higher
- Android Studio / VS Code
- Android SDK (for Android development)
- Xcode (for iOS development - macOS only)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd employee_management_app_new
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Environment Setup

1. **Android Setup**
   - Ensure Android SDK is installed
   - Configure Android emulator or connect physical device
   - Grant necessary permissions

2. **iOS Setup** (macOS only)
   - Install Xcode from App Store
   - Install CocoaPods: `sudo gem install cocoapods`
   - Run `cd ios && pod install && cd ..`

## ⚙️ Configuration

### API Configuration

Update the base URL in `lib/constants/api_constants.dart`:

```dart
static const String baseUrl = "https://your-api-url.com/api";
```

### App Constants

Modify app-wide constants in `lib/constants/app_constants.dart`:

- User roles
- Project list
- Status values
- SharedPreferences keys

### Theme Configuration

Customize the app theme in `lib/config/theme.dart`:

- Primary colors
- Status colors
- Text styles
- Component themes

## 📡 API Documentation

### Authentication APIs

#### Register User
```dart
POST /auth/register
Body: {
  "name": "string",
  "email": "string",
  "password": "string",
  "role": "string",
  "projects": ["string"]
}
```

#### Login
```dart
POST /auth/login
Body: {
  "email": "string",
  "password": "string"
}
Response: {
  "success": true,
  "data": {
    "token": "string",
    "user": {...}
  }
}
```

#### Request Password Reset
```dart
POST /auth/request-password-reset
Body: {
  "email": "string"
}
```

#### Reset Password
```dart
POST /auth/auth/reset-password
Body: {
  "token": "string",
  "newPassword": "string"
}
```

### Attendance APIs

#### Mark Attendance with Photo
```dart
POST /attendance/{employeeId}/mark-with-photo
Body: {
  "photo": "base64_string",
  "latitude": number,
  "longitude": number,
  "attendanceType": "string"
}
```

#### Get Monthly Stats
```dart
GET /attendance/{employeeId}/monthly-stats?month={month}&year={year}
```

#### Get Recent Activities
```dart
GET /attendance/{employeeId}/recent-activities
```

#### Get Attendance Report
```dart
GET /attendance/{employeeId}/report?startDate={date}&endDate={date}
```

### Leave APIs

#### Request Leave
```dart
POST /leave/request
Body: {
  "employeeId": "string",
  "startDate": "string",
  "endDate": "string",
  "leaveType": "string",
  "reason": "string"
}
```

#### Get Leave Balance
```dart
GET /leave/balance/{employeeId}
```

#### Get Leave History
```dart
GET /leave/history/{employeeId}
```

### Salary APIs

#### Get Monthly Salary
```dart
POST /salary/monthly/{employeeId}/{month}
Body: {
  "password": "string"
}
```

#### Get Salary History
```dart
POST /salary/history/{employeeId}
Body: {
  "password": "string",
  "startDate": "string",
  "endDate": "string"
}
```

## 📝 Code Documentation

### Main Entry Point

**`lib/main.dart`**
- Application entry point
- Error handling setup
- App initialization
- MaterialApp configuration

### Navigation

Use `AppRoutes` class for navigation:

```dart
// Navigate to attendance screen
AppRoutes.navigateToAttendance(context);

// Navigate to login
AppRoutes.navigateToLogin(context);

// Navigate to register
AppRoutes.navigateToRegister(context);
```

### API Service Usage

```dart
// Login
final response = await ApiService.loginUser({
  'email': email,
  'password': password,
});

// Get monthly stats
final stats = await ApiService.getMonthlyStats(
  employeeId,
  month: 12,
  year: 2024,
);

// Submit attendance
final result = await ApiService.submitAttendance(
  employeeId: employeeId,
  photoBase64: base64Image,
  latitude: lat,
  longitude: lng,
  attendanceType: 'office',
);
```

### Location Service Usage

```dart
// Start location tracking
await LocationService.startTracking();

// Stop location tracking
LocationService.stopTracking();

// Get current location
final position = await LocationService.getCurrentLocation();
```

### Constants Usage

```dart
// API endpoints
final url = ApiConstants.buildUrl(ApiConstants.loginEndpoint);

// App constants
final token = prefs.getString(AppConstants.keyAuthToken);
final roles = AppConstants.userRoles;

// Theme colors
final primaryColor = AppTheme.primaryColor;
final statusColor = AppTheme.getStatusColor('APPROVED');
```

## 🔨 Build Instructions

### Android Build

```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

### iOS Build

See [iOS Build Instructions](#ios-build-instructions) section below.

## 📱 iOS Build Instructions

### Prerequisites for iOS Build

Before building for iOS, ensure you have:

1. **macOS Version Requirements**:
   - **Minimum**: macOS 12.5 (Monterey) - for Xcode 14.0
   - **Recommended**: macOS 13.5 (Ventura) or later - for Xcode 15.1+
   - **Latest**: macOS 14.0 (Sonoma) or later - for latest Xcode versions
   - ⚠️ iOS builds can only be done on macOS (not Windows or Linux)

2. **Xcode**:
   - **Minimum**: Xcode 14.0 (requires macOS 12.5+)
   - **Recommended**: Xcode 15.1 or later (requires macOS 13.5+)
   - Available from Mac App Store
   - Command Line Tools: `xcode-select --install`

3. **Flutter SDK**: 3.1.0 or higher
   - Check version: `flutter --version`
   - Install/Update: [Flutter Installation Guide](https://docs.flutter.dev/get-started/install/macos)

4. **CocoaPods** (iOS dependency manager):
   ```bash
   sudo gem install cocoapods
   ```

5. **Apple Developer Account** (for device testing and App Store distribution)
   - Free account: For development and testing on your own devices
   - Paid account ($99/year): For App Store distribution

### System Requirements Summary

**Minimum Requirements:**
- **macOS**: 12.5 (Monterey)
- **Xcode**: 14.0
- **Flutter**: 3.1.0
- **iOS Deployment Target**: iOS 12.0

**Recommended Requirements:**
- **macOS**: 13.5+ (Ventura) or 14.0+ (Sonoma)
- **Xcode**: 15.1+
- **Flutter**: Latest stable version
- **iOS Deployment Target**: iOS 12.0+ (configured in project)

### Mac Laptop Hardware Specifications

#### Minimum Requirements (Basic Development)
- **Processor**: Intel Core i5 (8th gen or later) or Apple M1
- **RAM**: 8 GB
- **Storage**: 128 GB SSD (free space: ~50 GB for Xcode + dependencies)
- **Graphics**: Integrated graphics (Intel Iris or Apple integrated)
- **Display**: 1280 x 800 resolution minimum

⚠️ **Note**: Minimum specs will work but builds may be slow, especially with ML Kit features.

#### Recommended Specifications (Optimal Performance)
- **Processor**: Apple M1, M2, or M3 chip (Apple Silicon) **OR** Intel Core i7 (10th gen or later)
- **RAM**: 16 GB (32 GB for heavy ML/AI development)
- **Storage**: 256 GB SSD minimum (512 GB+ recommended)
- **Graphics**: Apple integrated GPU (M-series) or dedicated GPU (Intel Macs)
- **Display**: Retina display (2560 x 1600 or higher)

### Step 1: Install Dependencies

```bash
# Navigate to project directory
cd employee_management_app_new

# Get Flutter dependencies
flutter pub get

# Install iOS CocoaPods dependencies
cd ios
pod install
cd ..
```

### Step 2: Configure iOS Project

1. **Open Xcode workspace** (not the .xcodeproj):
   ```bash
   open ios/Runner.xcworkspace
   ```

2. **Configure Signing & Capabilities**:
   - Select the `Runner` target in Xcode
   - Go to "Signing & Capabilities" tab
   - Select your development team
   - Ensure "Automatically manage signing" is checked
   - Xcode will automatically configure the bundle identifier

3. **Verify Info.plist permissions** (already configured):
   - Location permissions are set in `ios/Runner/Info.plist`
   - `NSLocationWhenInUseUsageDescription` ✓
   - `NSLocationAlwaysUsageDescription` ✓

### Step 3: Build for iOS

#### Option A: Build for Simulator (Development)

```bash
# List available simulators
flutter devices

# Run on iOS Simulator
flutter run -d ios

# Or build release for simulator
flutter build ios --simulator
```

#### Option B: Build for Physical Device

```bash
# Connect your iOS device via USB
# Trust the computer on your device if prompted

# Run on connected device
flutter run -d <device-id>

# Or build release for device
flutter build ios --release
```

#### Option C: Build IPA for Distribution

```bash
# Build iOS app bundle
flutter build ipa

# The IPA file will be located at:
# build/ios/ipa/employee_management_app_new.ipa
```

### Step 4: Build Using Xcode (Alternative Method)

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select your target device/simulator from the top toolbar
3. Click the "Play" button or press `Cmd + R` to build and run
4. For archive (App Store distribution):
   - Product → Archive
   - Follow the App Store submission process

## 🔧 Troubleshooting

### Common Build Issues & Solutions

#### Issue: CocoaPods not found
**Solution:**
```bash
sudo gem install cocoapods
cd ios
pod install
```

#### Issue: Signing errors
**Solution:**
- Open Xcode → Runner target → Signing & Capabilities
- Select your development team
- Ensure bundle identifier is unique

#### Issue: Location permissions not working
**Solution:**
- Verify `Info.plist` has location permission descriptions
- Check that location services are enabled in iOS Settings

#### Issue: Firebase configuration missing
**Solution:**
- Ensure `GoogleService-Info.plist` is added to `ios/Runner/` directory
- Add it to Xcode project (drag and drop, ensure "Copy items if needed" is checked)

#### Issue: Build fails with "No such module"
**Solution:**
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter pub get
```

#### Issue: Flutter dependencies not found
**Solution:**
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

#### Issue: Location tracking not working
**Solution:**
- Check location permissions in device settings
- Verify location services are enabled
- Check API service configuration

## 📦 Key Dependencies

- **flutter**: UI framework
- **firebase_auth**: Authentication
- **firebase_core**: Firebase core services
- **geolocator**: Location services
- **google_maps_flutter**: Map integration
- **image_picker**: Photo selection
- **mobile_scanner**: QR code scanning
- **camera**: Camera functionality
- **shared_preferences**: Local storage
- **http**: HTTP requests
- **google_ml_kit**: ML Kit features
- **table_calendar**: Calendar widget
- **fl_chart**: Charts and graphs

## 🔐 Security Considerations

- All API calls use HTTPS
- Authentication tokens stored securely in SharedPreferences
- Location data encrypted in transit
- Photo data base64 encoded before transmission
- Password reset uses secure token system

## 📄 License

[Add your license information here]

## 👥 Contributors

[Add contributor information here]

## 📞 Support

For issues and questions:
- Create an issue in the repository
- Contact the development team
- Check the troubleshooting section

## 🔄 Version History

- **v1.0.0** - Initial release
  - Authentication system
  - Attendance tracking
  - Leave management
  - Location services
  - QR code scanning

---

**Note**: This application requires proper backend API setup. Ensure the API server is running and accessible before using the app.

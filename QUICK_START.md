# Quick Start Guide

Get up and running with the Employee Management App in minutes.

## Prerequisites

- Flutter SDK 3.1.0 or higher
- Dart SDK 3.1.0 or higher
- Android Studio / VS Code with Flutter extensions
- Android SDK (for Android) or Xcode (for iOS)

## Installation Steps

### 1. Clone and Setup

```bash
# Clone the repository
git clone <repository-url>
cd employee_management_app_new

# Install dependencies
flutter pub get
```

### 2. Configure API (Optional)

If you need to change the API base URL, edit `lib/constants/api_constants.dart`:

```dart
static const String baseUrl = "https://your-api-url.com/api";
```

### 3. Run the App

```bash
# Run on connected device/emulator
flutter run

# Run on specific device
flutter run -d <device-id>

# List available devices
flutter devices
```

## First Time Setup

### Android

1. Ensure Android SDK is installed
2. Start an Android emulator or connect a physical device
3. Enable USB debugging on physical devices
4. Run `flutter run`

### iOS (macOS only)

1. Install Xcode from App Store
2. Install CocoaPods:
   ```bash
   sudo gem install cocoapods
   ```
3. Install iOS dependencies:
   ```bash
   cd ios
   pod install
   cd ..
   ```
4. Open in Xcode to configure signing:
   ```bash
   open ios/Runner.xcworkspace
   ```
5. Run `flutter run`

## Common Commands

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Upgrade dependencies
flutter pub upgrade

# Analyze code
flutter analyze

# Build APK (Android)
flutter build apk --release

# Build iOS (macOS only)
flutter build ios --release
```

## Project Structure Overview

```
lib/
├── config/          # App configuration
├── constants/       # Constants and configuration
├── screens/         # UI screens
├── services/        # Business logic
└── main.dart       # Entry point
```

## Key Files to Know

- **`lib/main.dart`** - App entry point
- **`lib/config/routes.dart`** - Navigation routes
- **`lib/constants/api_constants.dart`** - API endpoints
- **`lib/services/api_service.dart`** - API calls
- **`lib/screens/auth/login_screen.dart`** - Login screen

## Next Steps

1. Read the [README.md](README.md) for detailed information
2. Check [ARCHITECTURE.md](ARCHITECTURE.md) for architecture details
3. Review [API_DOCUMENTATION.md](API_DOCUMENTATION.md) for API reference
4. Explore the codebase starting with `lib/main.dart`

## Troubleshooting

### Dependencies not installing
```bash
flutter clean
flutter pub get
```

### Build errors
```bash
flutter clean
flutter pub get
flutter run
```

### Location permissions
- Android: Check `android/app/src/main/AndroidManifest.xml`
- iOS: Check `ios/Runner/Info.plist`

For more help, see the [Troubleshooting](#troubleshooting) section in README.md.


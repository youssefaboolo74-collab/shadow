# Shadow – Digital Footprint & Privacy Analyzer

Shadow is a Flutter mobile application designed to help users understand their digital footprint and improve their online privacy.

The application combines Firebase services with external security APIs to provide privacy-related checks and recommendations.

## Features

### 1. Authentication
- User registration and login using Firebase Authentication.
- Email verification.
- Secure authentication state management.

### 2. Email Breach Checker
- Checks whether an email address appears in known data breaches.
- Uses the XposedOrNot API.
- Displays breach information in a structured format.

### 3. Password Security Checker
- Uses the Have I Been Pwned Pwned Passwords API.
- Uses the k-anonymity model by sending only the first five characters of a SHA-1 password hash.
- Displays the number of known matches without storing the original password.

### 4. Image Privacy Scanner
- Selects images from the device.
- Uses on-device text recognition to identify potentially sensitive information.
- Detects available GPS metadata in image files.
- Provides privacy-related findings and recommendations.

*Note: Image scanning is an additional feature and should be tested on the target release device.*

### 5. Privacy Dashboard
- Displays a privacy score.
- Shows previous scan results.
- Provides navigation to the application's main features.

### 6. Action Plan and Scan History
- Provides recommendations based on scan results.
- Stores scan history in Cloud Firestore.
- Displays previous scans.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter & Dart | Mobile application development |
| Firebase Authentication | User authentication |
| Cloud Firestore | Scan history and structured data |
| Riverpod | State management |
| HTTP | External API communication |
| XposedOrNot API | Email breach checking |
| Have I Been Pwned API | Password exposure checking |
| Google ML Kit | On-device text recognition |

## Project Architecture

The project follows a modular structure:

```text
lib/
├── models/
│   ├── breach.dart
│   └── scan.dart
├── providers/
│   └── providers.dart
├── screens/
│   ├── auth_gate.dart
│   ├── dashboard_screen.dart
│   ├── email_check_screen.dart
│   ├── image_scanner_screen.dart
│   ├── login_screen.dart
│   ├── password_check_screen.dart
│   ├── plan_screen.dart
│   └── verify_email_screen.dart
├── services/
│   ├── api_exception.dart
│   ├── auth_service.dart
│   ├── breach_service.dart
│   ├── image_service.dart
│   ├── password_service.dart
│   ├── scan_repository.dart
│   └── score.dart
├── widgets/
│   ├── error_retry.dart
│   ├── page_body.dart
│   └── score_ring.dart
├── firebase_options.dart
└── main.dart
```

### Architecture Responsibilities

- **Models:** Define structured application data and JSON parsing.
- **Services:** Handle Firebase operations, API requests, image processing, and scan storage.
- **Providers:** Manage application state using Riverpod.
- **Screens:** Implement the user interface and navigation.
- **Widgets:** Provide reusable UI components.

## Firebase Configuration

The application uses:

- Firebase Authentication with Email/Password.
- Cloud Firestore for scan history and user-related data.
- Firestore security rules defined in `firestore.rules`.

Images are processed locally on the device. Firebase Storage uploads are not currently part of the implemented workflow.

To configure Firebase for another environment:

1. Create a Firebase project.
2. Enable Email/Password authentication.
3. Create a Cloud Firestore database.
4. Configure the Android application using FlutterFire CLI.
5. Publish the rules from `firestore.rules`.

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android emulator or physical Android device
- Firebase project

### Installation

Clone the repository:

```bash
git clone https://github.com/youssefaboolo74-collab/shadow.git
```

Navigate to the project directory:

```bash
cd shadow
```

Install dependencies:

```bash
flutter pub get
```

Configure Firebase if needed:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Run the application:

```bash
flutter run
```

## Testing

Run the automated tests:

```bash
flutter test
```

Check the project for static analysis issues:

```bash
flutter analyze
```

The tests cover model parsing, password hash matching, privacy scoring, and JPEG GPS metadata handling.

## Error Handling

The application includes:
- Loading states during API requests.
- Empty-result handling.
- API timeout handling.
- Network error handling.
- Retry actions for failed operations.

## Repository

GitHub: https://github.com/youssefaboolo74-collab/shadow

---

**Project:** Shadow – Digital Footprint & Privacy Analyzer  
**Platform:** Android  
**Framework:** Flutter  
**Backend:** Firebase

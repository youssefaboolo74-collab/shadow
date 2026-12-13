# Shadow
Digital footprint and privacy analyzer (Flutter + Firebase).

## Setup
1. `flutter create --platforms=android --project-name shadow .`
2. `flutter pub get`
3. In the Firebase console create a project, enable Email/Password sign-in and Firestore.
4. `dart pub global activate flutterfire_cli` then `flutterfire configure` (creates `lib/firebase_options.dart`).
5. Add `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml`.
6. Paste `firestore.rules` into Firestore > Rules and publish.
7. `flutter test` then `flutter run`

## Structure
`lib/models`, `lib/services`, `lib/providers`, `lib/screens`, `lib/widgets`

## APIs
XposedOrNot (email breaches; free tier 25 requests/hour) and Pwned Passwords.

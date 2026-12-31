# Wordiva Flutter app

The Wordiva Flutter application lives here. Run all `flutter` commands from this folder.

```powershell
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter analyze
flutter test
```

## Source layout

- `lib/main.dart` starts the app.
- `lib/app.dart` defines the root Wordiva app widget.
- `lib/screens/`, `lib/widgets/`, `lib/models/`, and `lib/services/` hold app code by responsibility.
- `assets/` contains Flutter assets registered in `pubspec.yaml`.
- `test/` contains widget and unit tests.


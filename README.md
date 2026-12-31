# Wordiva

Wordiva is a Flutter application starter configured for Android and web. It provides a minimal branded app shell and a clear place to build out screens, reusable widgets, data models, and services.

## Project structure

```text
Source-Code/
├── assets/
│   └── images/       # Images and other app assets
├── lib/
│   ├── models/       # App data models
│   ├── screens/      # Splash, onboarding, login, registration, and app screens
│   ├── services/     # Data and platform services
│   ├── widgets/      # Reusable UI components, including the Wordiva logo
│   ├── theme/        # Shared colors, spacing, radii, and Material themes
│   ├── utils/        # Shared form validation helpers
│   ├── app.dart      # Root app widget
│   └── main.dart     # Application entry point
├── test/             # Flutter tests
└── pubspec.yaml      # Dependencies and Flutter asset configuration
```

## Getting started

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install), then run these commands from the repository root:

```powershell
cd Source-Code
flutter pub get
flutter run
```

To run the web app in Chrome:

```powershell
flutter run -d chrome
```

## Quality checks

Run the analyzer and widget tests from `Source-Code/`:

```powershell
flutter analyze
flutter test
```

## Design system

Wordiva uses a shared Material 3 design system defined in
[`Source-Code/lib/theme/app_theme.dart`](Source-Code/lib/theme/app_theme.dart).
The app theme is applied at the root and includes coordinated light and dark
color schemes, typography, card surfaces, form fields, and filled/outlined
button styles.

| Foundation | Tokens / style |
|---|---|
| **Palette** | Forest teal `#176B5B`, warm amber `#FFB85C`, periwinkle `#667BEA`, soft canvas `#F6F8F5`, deep ink `#172923` |
| **Typography** | Material 3 type scale with bold, tightly tracked display headings and clear body text |
| **Spacing** | `AppSpacing`: 4, 8, 16, 24, 32, and 48 px |
| **Corners** | `AppRadius`: 12, 18, and 26 px, plus a pill radius |
| **Components** | Theme-wide card, filled/outlined button, app bar, and input decoration styles |

Use the shared `AppSpacing`, `AppRadius`, and `AppColors` values rather than
introducing one-off dimensions or colors. The welcome screen demonstrates the
palette, card treatment, and button hierarchy.

## Branded splash screen

On launch, Wordiva displays a custom vector logo and wordmark on a deep teal
gradient. A softly pulsing logo and indeterminate progress bar provide a brief
loading animation, followed by a fade into the feature onboarding. The reusable
logo lives in `Source-Code/lib/widgets/wordiva_logo.dart`; the splash screen
and its transition are in `Source-Code/lib/screens/splash_screen.dart`.

## Feature onboarding

After the splash screen, a swipeable three-page introduction highlights
rainwater collection estimates, storage planning, and harvesting guidance with
custom vector illustrations. Page indicators, back/continue controls, a skip
action, and a final button make the flow easy to navigate. Completing or
skipping onboarding opens the login screen, with a guest option to continue to
the app. The flow is implemented in `Source-Code/lib/screens/onboarding_screen.dart`.

## Login screen

The branded login screen includes email and password fields, inline validation,
and a password visibility toggle. The registration screen adds name and
password-confirmation fields with matching-password validation. Both screens
validate input locally only; no authentication provider or account service is
connected. Users can continue as guests to reach the app. See
`Source-Code/lib/screens/login_screen.dart` and
`Source-Code/lib/screens/registration_screen.dart`.

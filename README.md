# Wordiva

Wordiva is a Flutter vocabulary-learning app for Android and web, with branded
onboarding, Firebase email/password authentication, a daily word, and themed
learning categories.

## Project structure

```text
Source-Code/
├── assets/
│   └── images/       # Images and other app assets
├── lib/
│   ├── models/       # Vocabulary and saved learning data models
│   ├── screens/      # Splash, vocabulary onboarding, login, registration, dashboard
│   ├── services/     # Authentication and local learning-data storage
│   ├── theme/        # Shared colors, spacing, radii, and Material themes
│   ├── utils/        # Shared form validation helpers
│   ├── widgets/      # Reusable UI components, including the Wordiva logo
│   ├── auth_gate.dart       # Session-aware route selection
│   ├── app.dart             # Root app widget
│   ├── firebase_config.dart # Firebase options from build-time defines
│   └── main.dart            # Firebase initialization and app entry point
├── test/             # Flutter tests
└── pubspec.yaml      # Dependencies and Flutter asset configuration
```

## Getting started

Install the [Flutter SDK](https://docs.flutter.dev/get-started/install), then run these commands from the repository root:

```powershell
cd Source-Code
flutter pub get
```

Configure Firebase as described below, then run the Android or web app using
the commands in the Firebase setup section. Without Firebase configuration,
Wordiva shows setup guidance instead of accepting account credentials.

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
introducing one-off dimensions or colors.

## Branded splash screen

On launch, Wordiva displays the supplied brand artwork on a deep teal gradient.
The image pulses above the loading indicator before the app continues to feature
onboarding. The same artwork is used to generate the Android and web launcher
icons. Its source is
`Source-Code/assets/images/icon/IMG-20261221-WA0016.jpg`; icon generation is
configured in `Source-Code/pubspec.yaml`. The animated splash is implemented in
`Source-Code/lib/screens/splash_screen.dart`.

To regenerate platform icons after changing the source artwork, run
`dart run flutter_launcher_icons` from `Source-Code/`.

## Feature onboarding

After the splash screen, a swipeable three-page introduction highlights the
daily word, vocabulary categories, and learning progress with custom vector
illustrations. Page indicators, back/continue controls, a skip action, and a
final button make the flow easy to navigate. Completing or skipping onboarding
opens the login screen. The flow is implemented in
`Source-Code/lib/screens/onboarding_screen.dart`.

## Login screen

The branded login screen includes email and password fields, inline validation,
and a password visibility toggle. Registration creates an account with name,
email, password, and password confirmation. Both screens use Firebase
Authentication; Firebase errors are shown in the UI.

## Firebase authentication setup

1. Create a Firebase project and register the Android app using the application
   ID in `Source-Code/android/app/build.gradle.kts` and a separate Web app.
2. In Firebase Console, enable **Authentication → Sign-in method → Email/Password**.
3. Create `Source-Code/firebase-config.json` with the values from the Firebase
   project settings:

   ```json
   {
     "FIREBASE_API_KEY": "your-web-api-key",
     "FIREBASE_ANDROID_API_KEY": "your-android-api-key",
     "FIREBASE_PROJECT_ID": "your-project-id",
     "FIREBASE_MESSAGING_SENDER_ID": "your-sender-id",
     "FIREBASE_WEB_APP_ID": "your-web-app-id",
     "FIREBASE_ANDROID_APP_ID": "your-android-app-id",
     "FIREBASE_AUTH_DOMAIN": "your-project-id.firebaseapp.com"
   }
   ```

   `FIREBASE_AUTH_DOMAIN` is optional and defaults to
   `<project-id>.firebaseapp.com`. The local config file is git-ignored; do not
   commit it. `FIREBASE_ANDROID_API_KEY` is optional and defaults to
   `FIREBASE_API_KEY`.
4. Run from `Source-Code/`, passing the configuration file to Flutter:

   ```powershell
   flutter run -d chrome --dart-define-from-file=firebase-config.json
   flutter run --dart-define-from-file=firebase-config.json
   flutter build apk --release --dart-define-from-file=firebase-config.json
   ```

Without valid Firebase options, the app displays a setup screen rather than
pretending sign-in is available. Firebase Auth restores the current session on
app startup; the auth gate routes signed-in users to the app and signed-out
users to onboarding/login. Registration stores the display name in the Firebase
user profile. Signing out clears the Firebase session and returns to login.
Passwords are sent to Firebase Auth and are not saved in local preferences.
Widget tests use a fake auth repository and do not need a Firebase project.

## Home dashboard

The signed-in dashboard greets the learner by name, features a searchable set of
themed learning categories, and provides a learning progress dashboard. Progress
cards show words learned, completed quizzes, overall quiz accuracy, and completed
daily activities. The dashboard also lists today's word, quiz, and saved-word
activities with clear completion indicators. Bookmarks, learned words, quiz and
challenge history, and dashboard progress are saved locally for the signed-in
account and restored after an app restart. Vocabulary categories remain bundled
demo content.
The dashboard is implemented in
`Source-Code/lib/screens/home_screen.dart`.

## Daily word

The Home dashboard includes a daily word section that displays a new vocabulary
word each day. The card shows the word, its pronunciation, part of speech,
meaning, and an example sentence. Learners can mark the word as learned, which
updates progress and adds it to the Saved section. The daily word logic and UI
live in `Source-Code/lib/screens/home_screen.dart`.

## Daily learning challenge

The Home dashboard includes a daily learning challenge with three new vocabulary
words and three practice questions. Learners review the word meanings, answer
each question with immediate feedback, see their final score, and can restart
the challenge. Completing the challenge updates the daily-activity progress and
adds a completion entry to locally saved learning history.

## Learning streak and achievements

Wordiva tracks consistent learning with a daily streak and a badge collection. A
day counts as active when the learner marks the daily word as learned, saves a
word, completes a quiz, or finishes the daily learning challenge. The current
streak counts consecutive active days ending today or yesterday, so a learner
has until the end of the next day to keep the streak alive; the best streak and
total active days are also recorded. Progress is stored locally per account with
`shared_preferences`, so streaks and badges survive app restarts.

Nine achievement badges recognize milestones such as the first learned word,
saving five words, completing quizzes and daily challenges, earning a perfect
score, and reaching 3-, 7-, and 14-day streaks. Each badge shows its progress
toward the goal, its unlock date, and a locked or unlocked state. Unlocking a
badge shows an in-app confirmation. Both the Home dashboard and Profile open the
dedicated **Streak & achievements** screen, which includes a seven-day activity
strip and filters for **All**, **Unlocked**, and **In progress** badges. The
streak logic and persistence live in
`Source-Code/lib/services/learning_progress.dart`, and the screen is in
`Source-Code/lib/screens/streak_achievements_screen.dart`.

## Bottom navigation

Signed-in users navigate through four persistent sections:

| Section | Purpose |
|---|---|
| **Home** | Daily word, learning progress, streak summary, and category overview |
| **Explorer** | Searchable vocabulary category browser |
| **Saved** | Searchable bookmarks and the daily word when marked learned |
| **Profile** | User details, streak and achievements, learning history, and sign-out action |

The navigation is implemented with an `IndexedStack` and Material 3
`NavigationBar` in `Source-Code/lib/screens/home_screen.dart`.

## User profile

The Profile section displays the learner’s account name and email, learning
statistics for words learned, quizzes and daily challenges completed, and active
learning days. It also highlights earned achievement badges and current and best
streaks, with links to the detailed achievements and learning-history screens.
Learning statistics and achievements use the account’s locally stored progress.

## Settings

The Profile section links to Settings, where learners can select light, dark,
or system appearance, enable or disable learning reminders, and control
pronunciation audio and its volume. Preferences are stored locally and persist
across app launches. Pronunciation settings are applied when speaking words;
notification preference is saved for learning reminders. These preferences are
stored on this device and are not synchronized between devices.

## Learning history

The Profile section provides a dedicated learning-history screen. Learners can
revisit daily words marked as learned, reopen saved vocabulary words, and review
completed quiz activities. The history screen includes search and displays a
clear empty state when there is no matching history. Learned words and
completed activities are stored locally per account and remain available after
the application restarts.

## Vocabulary search

The Explorer section includes instant vocabulary search. As the user types,
matching words update immediately and are displayed with pronunciation, part of
speech, and meaning. Suggestions appear for partial matches and can be selected
with one tap. An empty-query view lists suggested and featured words, while an
unmatched query shows a clear no-results state. Bookmark controls on results
let learners add or remove words from Saved without opening word details.

## Vocabulary flashcards

Explorer includes a flashcard study mode for the words currently matching the
search and topic/level filters. Each card presents the vocabulary word on the
front and flips with a 3D animation to reveal its meaning and easy explanation.
Learners can tap the card or the flip control, move between cards, and follow
their position in the deck.

## Multiple-choice vocabulary quiz

Explorer also provides a multiple-choice quiz based on the current matching
words. Each question offers four meaning choices, validates the selected answer,
and immediately highlights the correct choice with feedback. Learners can move
through the questions, then open a dedicated results screen showing the total
score, score percentage, correct-answer count, incorrect-answer count, and an
item-by-item answer review. The results also list missed words and provide
score-based improvement suggestions. Learners can restart the quiz from the
results screen.

## Fill-in-the-blank activity

Explorer includes a fill-in-the-blank vocabulary activity based on the current
search and topic/level filters. Each prompt removes a vocabulary word from an
everyday example sentence and asks the learner to complete it using a suitable
word from the displayed word bank. Answers are checked individually with
immediate correct or incorrect feedback, while progress and score update as the
learner completes the activity.

## Synonym and antonym matching

Explorer includes a matching activity based on the current search and
topic/level filters. Learners switch between **Synonyms** and **Antonyms**, tap
a vocabulary word, and then select the matching related term. Each result is
checked immediately, with overall progress and a final score. The activity uses
the synonyms and antonyms already stored with each vocabulary entry.

## Real-life conversation practice

Explorer includes a conversation-practice section based on the words currently
matching the search and topic/level filters. Each situation presents an everyday
real-life prompt, and learners choose the response that uses the target
vocabulary word naturally. The activity gives immediate vocabulary-use
feedback, tracks progress and score, and can be restarted.

## Word details

Selecting a matching vocabulary word opens a dedicated details screen. It
displays the word, pronunciation, part of speech, meaning, synonyms, and
antonyms, plus a short everyday example sentence and a plain-language easy
explanation that makes the meaning easier to understand. All vocabulary entries
in the search collection include an easy explanation and an example, and
search also matches terms in those sentences. Search results and details share
the same vocabulary data model in
`Source-Code/lib/screens/vocabulary_search_screen.dart` and
`Source-Code/lib/screens/word_details_screen.dart`.

The pronunciation area also provides play and pause controls. Wordiva uses the
device's English text-to-speech voice to speak each word at a learner-friendly
pace; available voice quality depends on the platform's installed speech engine.

## Bookmarks

Learners can save a favorite from an Explorer result or its word-details screen.
The Saved section lets learners search bookmarked words by word, meaning, easy
explanation, example, part of speech, or synonym. Each result shows its meaning,
opens the full word details when selected, and provides a remove control.
Bookmarks update immediately across Explorer, details, and Saved. Each account's
bookmarks are stored locally and restored when the app is reopened.

## Topic-based vocabulary

Explorer offers selectable vocabulary topics for **Daily life**, **Education**,
**Workplace**, **Travel**, **Technology**, and **Communication**. Choosing a
topic filters suggestions and matching word results to vocabulary tagged for
that subject; **All topics** restores the full collection. Word details also
show the topics associated with each entry.

Learners can also filter the vocabulary by **Beginner**, **Intermediate**, or
**Advanced** level. Each word is assigned a learning level, and the level filter
can be combined with a topic filter. Select **All levels** to browse the full
range again; each word's details show its assigned level.

## Android release builds

From `Source-Code/`, build the Android release variant with:

```powershell
flutter build apk --release
# Add Firebase options to enable authentication in the APK:
flutter build apk --release --dart-define-from-file=firebase-config.json
```

The APK is written to
`Source-Code/build/app/outputs/flutter-apk/app-release.apk`. If Firebase
configuration is unavailable, the build can still be used to verify the app,
but authentication remains on the setup-guidance screen.

**The current Android release configuration is for local testing, not
distribution.** `Source-Code/android/app/build.gradle.kts` still uses the
placeholder application ID `com.example.rainwater_calculator` and signs the
release variant with the debug key. Before publishing, choose a permanent,
unique application ID, register that exact ID in Firebase, configure a private
release keystore and release signing in Gradle, then rebuild and test the
signed APK. Keep keystores, passwords, and Firebase configuration out of source
control. Do not distribute an APK signed with the debug key.

## Project maintenance

The Flutter source, platform projects, bundled vocabulary and artwork, and
widget tests are all under `Source-Code/`. From that directory, use
`flutter pub get` after changing dependencies, `flutter analyze` for static
analysis, and `flutter test` for the automated suite. The narrow-phone widget
test exercises the dashboard and Explorer activities at a 320 px viewport.
Use `flutter run -d chrome` for web or `flutter run` for a connected device;
pass `--dart-define-from-file=firebase-config.json` when testing Firebase
authentication. Local bookmarks, learned-word records, completed activity
history, progress, streaks, and preferences are stored on-device per account;
they are not synchronized across devices.

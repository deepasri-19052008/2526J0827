import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva_app/app.dart';
import 'package:wordiva_app/models/user_learning_data.dart';
import 'package:wordiva_app/models/vocabulary_word.dart';
import 'package:wordiva_app/screens/login_screen.dart';
import 'package:wordiva_app/screens/registration_screen.dart';
import 'package:wordiva_app/screens/settings_screen.dart';
import 'package:wordiva_app/screens/vocabulary_search_screen.dart';
import 'package:wordiva_app/screens/daily_challenge_screen.dart';
import 'package:wordiva_app/screens/streak_achievements_screen.dart';
import 'package:wordiva_app/services/auth_repository.dart';
import 'package:wordiva_app/services/learning_progress.dart';
import 'package:wordiva_app/services/local_auth_repository.dart';
import 'package:wordiva_app/services/user_learning_data_storage.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('dashboard and explorer fit a narrow phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authRepository = _FakeAuthRepository()
      ..user = const AuthUser(id: 'narrow-user', email: 'learner@example.com');
    await tester.pumpWidget(WordivaApp(authRepository: authRepository));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final section in ['nav-explorer', 'nav-saved', 'nav-profile']) {
      await tester.tap(find.byKey(ValueKey(section)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.byKey(const ValueKey('nav-explorer')));
    await tester.pumpAndSettle();
    final flashcards = find.byKey(
      const ValueKey('open-vocabulary-flashcards'),
    );
    await tester.ensureVisible(flashcards);
    await tester.tap(flashcards);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('vocabulary-flashcards-screen')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    for (final activity in {
      'open-vocabulary-quiz': 'vocabulary-quiz-screen',
      'open-vocabulary-fill-blanks': 'vocabulary-fill-blanks-screen',
      'open-vocabulary-matching': 'vocabulary-matching-screen',
      'open-vocabulary-conversation': 'vocabulary-conversation-screen',
    }.entries) {
      final action = find.byKey(ValueKey(activity.key));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(activity.value)), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    final dailyChallenge = find.byKey(
      const ValueKey('daily-learning-challenge-card'),
    );
    await tester.ensureVisible(dailyChallenge);
    await tester.tap(dailyChallenge);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('daily-challenge-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bookmarks, history, progress, and preferences survive restart', (
    tester,
  ) async {
    const userId = 'restart-user';
    const word = VocabularyWord(
      word: 'eloquent',
      pronunciation: '/ˈel.ə.kwənt/',
      partOfSpeech: 'adjective',
      meaning: 'Fluent or persuasive in speaking or writing.',
      easyExplanation: 'Uses words clearly and strongly.',
      example: 'She gave an eloquent speech.',
      synonyms: ['articulate'],
      antonyms: ['inarticulate'],
      topics: ['Communication'],
      level: 'Advanced',
    );
    final today = formatLearningDay(DateTime.now());
    await UserLearningDataStorage.save(
      userId,
      UserLearningData(
        bookmarkedWords: {'eloquent': word},
        learnedWords: const {'serendipity'},
        completedActivities: [
          LearningActivity(
            title: 'Vocabulary quiz',
            detail: '3 out of 4 correct',
            day: today,
          ),
        ],
        completedQuizzes: 1,
        quizCorrect: 3,
        quizAttempted: 4,
        lastQuizCompletedDay: today,
      ),
    );
    final progress = const LearningProgress().record(const [
      LearningEvent.quizCompleted,
    ]);
    await LearningProgressStorage.save(userId, progress.progress);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('wordiva_theme_mode', 'dark');
    await preferences.setBool('wordiva_notifications_enabled', false);
    await preferences.setBool('wordiva_sound_enabled', false);
    await preferences.setDouble('wordiva_sound_volume', 0.4);

    final authRepository = _FakeAuthRepository()
      ..user = const AuthUser(id: userId, email: 'learner@example.com');
    await tester.pumpWidget(WordivaApp(authRepository: authRepository));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(WordivaApp(authRepository: authRepository));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.tap(find.byKey(const ValueKey('nav-saved')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('saved-word-eloquent')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-profile')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('profile-stat-quizzes')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await tester.drag(
      find.byKey(const ValueKey('profile-content')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    final settings = find.byKey(const ValueKey('open-settings'));
    await tester.ensureVisible(settings);
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const ValueKey('settings-notifications-toggle')),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const ValueKey('settings-sound-toggle')),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<Slider>(find.byKey(const ValueKey('settings-sound-volume')))
          .value,
      0.4,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    final history = find.byKey(const ValueKey('open-learning-history'));
    await tester.ensureVisible(history);
    await tester.tap(history);
    await tester.pumpAndSettle();
    expect(find.text('serendipity'), findsOneWidget);
    expect(find.text('3 out of 4 correct'), findsOneWidget);
  });

  testWidgets('settings exposes theme, reminder, and sound controls', (
    tester,
  ) async {
    ThemeMode? selectedTheme;
    bool? notifications;
    bool? sound;
    double? volume;
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          themeMode: ThemeMode.system,
          notificationsEnabled: true,
          soundEnabled: true,
          soundVolume: 1,
          errorMessage: null,
          onThemeModeChanged: (value) => selectedTheme = value,
          onNotificationsChanged: (value) => notifications = value,
          onSoundChanged: (value) => sound = value,
          onSoundVolumeChanged: (value) => volume = value,
        ),
      ),
    );

    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(selectedTheme, ThemeMode.dark);

    await tester.tap(
      find.byKey(const ValueKey('settings-notifications-toggle')),
    );
    await tester.pump();
    expect(notifications, isFalse);

    final volumeSlider = tester.widget<Slider>(
      find.byKey(const ValueKey('settings-sound-volume')),
    );
    volumeSlider.onChanged!(0.5);
    expect(volume, 0.5);

    await tester.tap(find.byKey(const ValueKey('settings-sound-toggle')));
    await tester.pump();
    expect(sound, isFalse);
    expect(
      find.byKey(const ValueKey('settings-sound-volume')),
      findsOneWidget,
    );
  });

  testWidgets('opens the guest dashboard without Firebase configuration', (
    tester,
  ) async {
    await tester.pumpWidget(const WordivaApp());
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('dashboard-greeting')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('dashboard-greeting')))
          .data,
      contains('Guest'),
    );
    expect(find.text('Word of the day'), findsOneWidget);

    final learnIt = find.text('Learn it');
    await tester.ensureVisible(learnIt);
    await tester.tap(learnIt);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const WordivaApp());
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Learned'), findsOneWidget);
  });

  testWidgets('supports guest mode, local registration, and local sign in', (
    tester,
  ) async {
    final authRepository = LocalAuthRepository();
    await tester.pumpWidget(WordivaApp(authRepository: authRepository));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('dashboard-greeting')))
          .data,
      contains('Guest'),
    );

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('registration-name-field')),
      'Alex Wordiva',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-email-field')),
      'alex@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-password-field')),
      'securepass123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-confirm-password-field')),
      'securepass123',
    );
    final createAccount = find.text('Create account');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('dashboard-greeting')))
          .data,
      contains('Alex'),
    );

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('email-field')),
      'alex@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'wrongpassword',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('The email or password is incorrect.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'securepass123',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('dashboard-greeting')))
          .data,
      contains('Alex'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(WordivaApp(authRepository: LocalAuthRepository()));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('dashboard-greeting')))
          .data,
      contains('Alex'),
    );
    await tester.tap(find.byKey(const ValueKey('nav-profile')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('profile-email')),
      findsOneWidget,
    );
    expect(find.text('alex@example.com'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('profile-content')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    final profileSignOut = find.text('Sign out');
    await tester.ensureVisible(profileSignOut);
    await tester.tap(profileSignOut);
    await tester.pumpAndSettle();
    final guestButton = find.byKey(const ValueKey('continue-as-guest'));
    await tester.ensureVisible(guestButton);
    await tester.tap(guestButton);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dashboard-greeting')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('dashboard-greeting')))
          .data,
      contains('Guest'),
    );
  });

  testWidgets(
    'sign in opens the learning dashboard and session changes route',
    (tester) async {
      final authRepository = _FakeAuthRepository();
      await tester.pumpWidget(WordivaApp(authRepository: authRepository));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('email-field')),
        'sam@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('password-field')),
        'securepass123',
      );
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('dashboard-greeting')), findsOneWidget);
      expect(find.text('Word of the day'), findsOneWidget);
      expect(find.byKey(const ValueKey('daily-word-card')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('daily-word-pronunciation')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('daily-word-meaning')), findsOneWidget);
      expect(find.byKey(const ValueKey('daily-word-example')), findsOneWidget);
      expect(find.text('Learning categories'), findsOneWidget);
      expect(find.text('Everyday English'), findsOneWidget);
      expect(find.text('Nature & Science'), findsOneWidget);
      expect(find.text('0 / 5'), findsOneWidget);
      expect(find.text('Quizzes completed'), findsOneWidget);
      expect(find.text('Quiz accuracy'), findsOneWidget);
      expect(find.text('Daily activities'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('daily-learning-activities')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('daily-learning-challenge-card')),
        findsOneWidget,
      );

      final learnIt = find.text('Learn it');
      await tester.ensureVisible(learnIt);
      await tester.tap(learnIt);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('badge-unlocked-snackbar')),
        findsOneWidget,
      );
      expect(find.text('Badge unlocked: First Word'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('1 / 5'), findsOneWidget);
      expect(find.text('Learned'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('home-streak-achievements-card')),
        findsOneWidget,
      );

      final homeStreakCard = find.byKey(
        const ValueKey('home-streak-achievements-card'),
      );
      await tester.ensureVisible(homeStreakCard);
      await tester.tap(homeStreakCard);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('streak-achievements-screen')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey('badge-card-first-word'),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      final search = find.byKey(const ValueKey('category-search'));
      await tester.ensureVisible(search);
      await tester.enterText(search, 'creative');
      await tester.pumpAndSettle();
      expect(find.text('Creative Writing'), findsOneWidget);
      expect(find.text('Everyday English'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('nav-explorer')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('vocabulary-search-screen')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('vocabulary-search-field')),
        'eloquent',
      );
      await tester.pump();
      await tester.drag(
        find.byKey(const ValueKey('vocabulary-search-screen')),
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('result-eloquent')), findsOneWidget);
      expect(find.byKey(const ValueKey('suggestion-eloquent')), findsOneWidget);

      final eloquentBookmark = find.byKey(const ValueKey('bookmark-eloquent'));
      await tester.ensureVisible(eloquentBookmark);
      await tester.tap(eloquentBookmark);
      await tester.pumpAndSettle();
      final eloquentResult = find.byKey(
        const ValueKey('open-details-eloquent'),
      );
      await tester.ensureVisible(eloquentResult);
      await tester.tap(eloquentResult);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('word-details-screen')), findsOneWidget);
      expect(find.byKey(const ValueKey('word-details-name')), findsOneWidget);
      expect(find.text('Bookmarked'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('toggle-word-bookmark')));
      await tester.pumpAndSettle();
      expect(find.text('Save word'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('toggle-word-bookmark')));
      await tester.pumpAndSettle();
      expect(find.text('Bookmarked'), findsOneWidget);
      final speechCalls = <MethodCall>[];
      const speechChannel = MethodChannel('flutter_tts');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(speechChannel, (call) async {
            speechCalls.add(call);
            return 1;
          });
      await tester.tap(find.byKey(const ValueKey('play-pronunciation')));
      await tester.pumpAndSettle();
      expect(speechCalls.any((call) => call.method == 'speak'), isTrue);
      await tester.tap(find.byKey(const ValueKey('pause-pronunciation')));
      await tester.pumpAndSettle();
      expect(speechCalls.any((call) => call.method == 'pause'), isTrue);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(speechChannel, null);
      expect(
        find.byKey(const ValueKey('word-details-pronunciation')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('word-details-meaning')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('word-details-easy-explanation')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('word-details-example')),
        findsOneWidget,
      );
      await tester.drag(
        find.byKey(const ValueKey('word-details-screen')),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('word-details-synonyms')),
        findsOneWidget,
      );
      await tester.drag(
        find.byKey(const ValueKey('word-details-screen')),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('word-details-antonyms')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('vocabulary-search-field')),
        'unknownword',
      );
      await tester.pump();
      expect(find.text('No words found for "unknownword"'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('clear-vocabulary-search')));
      await tester.pumpAndSettle();
      final travelTopic = find.byKey(const ValueKey('topic-travel'));
      await tester.ensureVisible(travelTopic);
      await tester.tap(travelTopic);
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('vocabulary-search-screen')),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('result-serendipity')), findsOneWidget);
      expect(find.byKey(const ValueKey('result-eloquent')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('nav-saved')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('nav-saved')), findsOneWidget);
      expect(find.byKey(const ValueKey('saved-word-eloquent')), findsOneWidget);
      final savedWordsSearch = find.byKey(
        const ValueKey('saved-words-search-field'),
      );
      await tester.enterText(savedWordsSearch, 'fluent');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('saved-word-eloquent')), findsOneWidget);
      await tester.enterText(savedWordsSearch, 'not-a-saved-word');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('saved-words-no-results')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('clear-saved-words-search')));
      await tester.pumpAndSettle();
      final savedEloquent = find.byKey(const ValueKey('saved-word-eloquent'));
      await tester.ensureVisible(savedEloquent);
      await tester.tap(savedEloquent);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('word-details-screen')), findsOneWidget);
      expect(find.text('eloquent'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('remove-bookmark-eloquent')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('saved-word-eloquent')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('nav-profile')));
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsWidgets);
      expect(find.text('sam@example.com'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('profile-personal-information')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('profile-stat-words')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('profile-stat-quizzes')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('profile-achievements')),
        findsOneWidget,
      );
      final openHistory = find.byKey(
        const ValueKey('open-learning-history'),
      );
      final openAchievements = find.byKey(
        const ValueKey('open-streak-achievements'),
      );
      await tester.drag(
        find.byKey(const ValueKey('profile-content')),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(openAchievements);
      expect(openAchievements, findsOneWidget);
      await tester.tap(openAchievements);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('streak-achievements-screen')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(openHistory);
      await tester.tap(openHistory);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('learning-history-screen')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('learning-history-search')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      final signOut = find.text('Sign out');
      await tester.ensureVisible(signOut);
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    },
  );

  testWidgets('Explorer opens interactive vocabulary flashcards', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VocabularySearchScreen())),
    );

    final flashcardsButton = find.byKey(
      const ValueKey('open-vocabulary-flashcards'),
    );
    await tester.ensureVisible(flashcardsButton);
    await tester.tap(flashcardsButton);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('vocabulary-flashcards-screen')),
      findsOneWidget,
    );
    expect(find.text('serendipity'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('flashcard-card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('flashcard-meaning')), findsOneWidget);
    expect(
      find.text(
        'The joy of finding something lovely when you are not looking.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('flashcard-next')));
    await tester.pumpAndSettle();
    expect(find.text('Card 2 of 13'), findsOneWidget);
    expect(find.text('resilient'), findsOneWidget);
    expect(find.byKey(const ValueKey('flashcard-word')), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('vocabulary-search-screen')),
      findsOneWidget,
    );
  });

  testWidgets('fill-in-the-blank activity validates vocabulary answers', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VocabularySearchScreen())),
    );
    await tester.enterText(
      find.byKey(const ValueKey('vocabulary-search-field')),
      'serendipity',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-vocabulary-fill-blanks')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('vocabulary-fill-blanks-screen')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('fill-blanks-word-bank')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('fill-blank-sentence-1')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('fill-blank-input-1')),
      'serendipity',
    );
    await tester.tap(find.byKey(const ValueKey('fill-blank-check-1')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('fill-blank-feedback-1')),
      findsOneWidget,
    );
    expect(find.text('Correct!'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('fill-blanks-restart')),
      findsOneWidget,
    );
  });

  testWidgets('daily learning challenge validates practice answers', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: DailyChallengeScreen()),
    );

    expect(
      find.byKey(const ValueKey('daily-challenge-screen')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('challenge-word-adaptable')),
      findsOneWidget,
    );
    final answer = find.byKey(
      const ValueKey('daily-challenge-option-1'),
    );
    await tester.ensureVisible(answer);
    await tester.tap(answer);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('daily-challenge-feedback')),
      findsOneWidget,
    );
    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('synonym and antonym activity matches related words', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VocabularySearchScreen())),
    );
    await tester.enterText(
      find.byKey(const ValueKey('vocabulary-search-field')),
      'serendipity',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-vocabulary-matching')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('vocabulary-matching-screen')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('matching-target-serendipity')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('matching-option-luck')));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('matching-result-serendipity')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('matching-mode-antonyms')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('matching-target-serendipity')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('matching-option-misfortune')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('real-life conversation practice validates vocabulary usage', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VocabularySearchScreen())),
    );
    await tester.enterText(
      find.byKey(const ValueKey('vocabulary-search-field')),
      'serendipity',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('open-vocabulary-conversation')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('vocabulary-conversation-screen')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('conversation-situation')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('conversation-option-0')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('conversation-feedback')),
      findsOneWidget,
    );
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('quiz validates answers and shows immediate feedback', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VocabularySearchScreen())),
    );
    await tester.enterText(
      find.byKey(const ValueKey('vocabulary-search-field')),
      'serendipity',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-vocabulary-quiz')));
    await tester.pumpAndSettle();

    expect(find.text('What does “serendipity” mean?'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNWidgets(4));
    await tester.tap(find.byKey(const ValueKey('quiz-option-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not quite.'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-incorrect')), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-correct')), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('quiz-question-content')),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    final nextQuestion = find.byKey(const ValueKey('quiz-next'));
    expect(nextQuestion, findsOneWidget);

    await tester.tap(nextQuestion);
    await tester.pumpAndSettle();
    expect(find.text('Quiz complete'), findsOneWidget);
    expect(find.text('You got 0 out of 1 correct.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('quiz-results-screen')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiz-correct-total')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiz-incorrect-total')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiz-score-percentage')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('quiz-improvement-suggestion')),
      findsOneWidget,
    );
    await tester.drag(
      find.byKey(const ValueKey('quiz-results-screen')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('quiz-result-review-0')),
      findsOneWidget,
    );
    final restartQuiz = find.byKey(const ValueKey('quiz-restart'));
    await tester.ensureVisible(restartQuiz);
    await tester.tap(restartQuiz);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quiz-option-0')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);
  });

  testWidgets('learning level filters vocabulary by difficulty', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VocabularySearchScreen())),
    );

    await tester.tap(find.byKey(const ValueKey('level-beginner')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('vocabulary-search-screen')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('result-routine')), findsOneWidget);
    expect(find.byKey(const ValueKey('result-serendipity')), findsNothing);
  });

  testWidgets('login validates inputs and toggles password visibility', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authRepository: _FakeAuthRepository())),
    );

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('email-field')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password-field')),
      'short',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);

    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('registration validates required and matching fields', (
    tester,
  ) async {
    final authRepository = _FakeAuthRepository();
    await tester.pumpWidget(
      MaterialApp(home: RegistrationScreen(authRepository: authRepository)),
    );

    final createAccount = find.text('Create account');
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(find.text('Confirm your password'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('registration-name-field')),
      'Alex Wordiva',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-email-field')),
      'alex@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-password-field')),
      'securepass',
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-confirm-password-field')),
      'differentpass',
    );
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('registration-confirm-password-field')),
      'securepass',
    );
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pumpAndSettle();
    expect(authRepository.user?.displayName, 'Alex Wordiva');
    expect(authRepository.user?.email, 'alex@example.com');
  });

  testWidgets('login opens registration screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authRepository: _FakeAuthRepository())),
    );

    final registrationLink = find.text('Create an account');
    await tester.ensureVisible(registrationLink);
    await tester.tap(registrationLink);
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
  });

  test('learning streak tracks consecutive days and unlocks badges', () {
    final monday = DateTime(2026, 12, 21);
    const empty = LearningProgress();
    expect(empty.currentStreak(DateTime(2026, 12, 31)), 0);
    expect(empty.bestStreak, 0);

    final first = empty.record(
      const [LearningEvent.wordLearned],
      now: monday,
    );
    expect(first.progress.currentStreak(DateTime(2026, 12, 21)), 1);
    expect(first.newlyUnlocked.map((badge) => badge.id), ['first-word']);

    final second = first.progress.record(
      const [LearningEvent.bookmarkAdded],
      now: DateTime(2026, 12, 22),
    );
    final third = second.progress.record(
      const [LearningEvent.quizCompleted, LearningEvent.perfectScore],
      now: DateTime(2026, 12, 23),
    );
    expect(third.progress.currentStreak(DateTime(2026, 12, 23)), 3);
    expect(third.progress.bestStreak, 3);
    expect(
      third.newlyUnlocked.map((badge) => badge.id),
      containsAll([
        'quiz-starter',
        'perfect-score',
        'three-day-streak',
      ]),
    );

    expect(third.progress.currentStreak(DateTime(2026, 12, 24)), 3);
    expect(third.progress.currentStreak(DateTime(2026, 12, 25)), 0);

    final resumed = third.progress.record(
      const [LearningEvent.challengeCompleted],
      now: DateTime(2026, 12, 26),
    );
    expect(resumed.progress.currentStreak(DateTime(2026, 12, 26)), 1);
    expect(resumed.progress.bestStreak, 3);
    expect(
      resumed.progress.isBadgeUnlocked('challenge-finisher'),
      isTrue,
    );

    final json = resumed.progress.toJson();
    expect(LearningProgress.fromJson(json).activeDays, resumed.progress.activeDays);
    expect(
      LearningProgress.fromJson(json).unlockedBadges,
      resumed.progress.unlockedBadges,
    );
  });

  testWidgets('streak and achievements screen shows progress and filters', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 31);
    var progress = const LearningProgress();
    for (var offset = 2; offset >= 0; offset--) {
      progress = progress
          .record(const [LearningEvent.wordLearned], now: now.subtract(
            Duration(days: offset),
          ))
          .progress;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: StreakAndAchievementsScreen(progress: progress, now: now),
      ),
    );

    expect(
      find.byKey(const ValueKey('streak-achievements-screen')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('streak-hero-card')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byKey(const ValueKey('streak-week-strip')), findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('badge-card-three-day-streak'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('badge-progress-first-word'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );

    await tester.drag(
      find.byKey(const ValueKey('streak-achievements-content')),
      const Offset(0, -320),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('badge-filter-unlocked')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        const ValueKey('badge-card-first-word'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('badge-card-word-collector'),
        skipOffstage: false,
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('badge-filter-in-progress')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        const ValueKey('badge-card-word-collector'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('badge-card-first-word'),
        skipOffstage: false,
      ),
      findsNothing,
    );
  });
}

class _FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? user;

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield user;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    user = AuthUser(id: 'test-user', email: email);
    _changes.add(user);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    user = AuthUser(id: 'test-user', email: email, displayName: name);
    _changes.add(user);
  }

  @override
  Future<void> signOut() async {
    user = null;
    _changes.add(null);
  }
}

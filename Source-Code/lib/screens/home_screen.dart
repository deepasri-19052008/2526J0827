import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/user_learning_data.dart';
import '../services/auth_repository.dart';
import '../services/learning_progress.dart';
import '../services/user_learning_data_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/wordiva_logo.dart';
import 'vocabulary_search_screen.dart';
import 'word_details_screen.dart';
import 'history_screen.dart';
import 'daily_challenge_screen.dart';
import 'streak_achievements_screen.dart';
import 'settings_screen.dart';

class WordivaHomeScreen extends StatefulWidget {
  const WordivaHomeScreen({
    super.key,
    required this.authRepository,
    required this.user,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.soundEnabled,
    required this.soundVolume,
    required this.settingsError,
    required this.onThemeModeChanged,
    required this.onNotificationsChanged,
    required this.onSoundChanged,
    required this.onSoundVolumeChanged,
  });

  final AuthRepository authRepository;
  final AuthUser user;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final double soundVolume;
  final String? settingsError;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<double> onSoundVolumeChanged;

  @override
  State<WordivaHomeScreen> createState() => _WordivaHomeScreenState();
}

class _WordivaHomeScreenState extends State<WordivaHomeScreen> {
  static const _dailyWords = [
    _DailyVocabulary(
      word: 'serendipity',
      pronunciation: '/ˌser.ənˈdɪp.ə.ti/',
      partOfSpeech: 'noun',
      meaning: 'The joy of finding something lovely when you weren\'t looking for it.',
      example: 'Finding this little bookshop was pure serendipity.',
    ),
    _DailyVocabulary(
      word: 'resilient',
      pronunciation: '/rɪˈzɪl.i.ənt/',
      partOfSpeech: 'adjective',
      meaning: 'Able to recover quickly after difficulties or change.',
      example: 'The resilient seedlings grew again after the storm.',
    ),
    _DailyVocabulary(
      word: 'eloquent',
      pronunciation: '/ˈel.ə.kwənt/',
      partOfSpeech: 'adjective',
      meaning: 'Fluent or persuasive in speaking or writing.',
      example: 'Her eloquent speech inspired the entire audience.',
    ),
    _DailyVocabulary(
      word: 'luminous',
      pronunciation: '/ˈluː.mɪ.nəs/',
      partOfSpeech: 'adjective',
      meaning: 'Giving off light or appearing bright and clear.',
      example: 'A luminous moon hung over the quiet harbour.',
    ),
    _DailyVocabulary(
      word: 'meticulous',
      pronunciation: '/məˈtɪk.jə.ləs/',
      partOfSpeech: 'adjective',
      meaning: 'Very careful about small details and accuracy.',
      example: 'The artist was meticulous about every brushstroke.',
    ),
    _DailyVocabulary(
      word: 'curiosity',
      pronunciation: '/ˌkjʊə.riˈɒs.ə.ti/',
      partOfSpeech: 'noun',
      meaning: 'A strong desire to know or learn something.',
      example: 'His curiosity led him to explore the old library.',
    ),
    _DailyVocabulary(
      word: 'tranquil',
      pronunciation: '/ˈtræŋ.kwɪl/',
      partOfSpeech: 'adjective',
      meaning: 'Free from disturbance; calm and peaceful.',
      example: 'The lake looked tranquil in the early morning.',
    ),
  ];

  static const _categories = [
    _LearningCategory(
      name: 'Everyday English',
      description: 'Useful words for daily conversations',
      wordCount: 48,
      icon: Icons.chat_bubble_outline_rounded,
      color: Color(0xFF176B5B),
      tint: Color(0xFFDCEFE9),
    ),
    _LearningCategory(
      name: 'Nature & Science',
      description: 'Explore the world around you',
      wordCount: 36,
      icon: Icons.eco_rounded,
      color: Color(0xFF567A43),
      tint: Color(0xFFE7F0DE),
    ),
    _LearningCategory(
      name: 'Creative Writing',
      description: 'Find fresh ways to express ideas',
      wordCount: 42,
      icon: Icons.draw_rounded,
      color: Color(0xFF667BEA),
      tint: Color(0xFFE5E8FF),
    ),
    _LearningCategory(
      name: 'Work & Business',
      description: 'Build confidence with work-ready words',
      wordCount: 30,
      icon: Icons.lightbulb_outline_rounded,
      color: Color(0xFFB36B14),
      tint: Color(0xFFFFEBD1),
    ),
  ];

  final _searchController = TextEditingController();
  final _savedSearchController = TextEditingController();
  bool _isSigningOut = false;
  bool _isLoadingLearningData = true;
  String? _learningDataError;
  UserLearningData _userData = const UserLearningData();
  String _savedQuery = '';
  int _selectedIndex = 0;
  LearningProgress _learningProgress = const LearningProgress();
  Future<void> _userDataWrites = Future<void>.value();

  @override
  void initState() {
    super.initState();
    unawaited(_loadLearningProgress());
  }

  Future<void> _loadLearningProgress() async {
    try {
      final data = await UserLearningDataStorage.load(widget.user.id);
      final progress = await LearningProgressStorage.load(widget.user.id);
      if (!mounted) return;
      setState(() {
        _userData = data;
        _learningProgress = progress;
        _isLoadingLearningData = false;
        _learningDataError = null;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingLearningData = false;
        _learningDataError = 'Could not load saved learning data: $error';
      });
    }
  }

  Future<void> _persistUserData(UserLearningData data) async {
    try {
      await UserLearningDataStorage.save(widget.user.id, data);
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save learning data: $error')),
      );
    }
  }

  void _saveUserData() {
    final snapshot = _userData;
    _userDataWrites = _userDataWrites.then((_) => _persistUserData(snapshot));
  }

  void _recordLearning(Iterable<LearningEvent> events) {
    final update = _learningProgress.record(events);
    setState(() => _learningProgress = update.progress);
    unawaited(_saveLearningProgress(update.progress));
    if (update.newlyUnlocked.isNotEmpty && mounted) {
      final badge = update.newlyUnlocked.first;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const ValueKey('badge-unlocked-snackbar'),
          content: Text('Badge unlocked: ${badge.title}'),
        ),
      );
    }
  }

  Future<void> _saveLearningProgress(LearningProgress progress) async {
    try {
      await LearningProgressStorage.save(widget.user.id, progress);
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save learning progress: $error')),
      );
    }
  }

  void _openStreakAchievements() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StreakAndAchievementsScreen(
          progress: _learningProgress,
        ),
      ),
    );
  }

  bool get _dailyWordLearned =>
      _userData.dailyWordLearnedDay == formatLearningDay(DateTime.now()) &&
      _userData.learnedWords.contains(_todayWord.word);
  int get _wordsLearned => _userData.learnedWords.length;
  int get _completedQuizzes => _userData.completedQuizzes;
  int get _quizCorrect => _userData.quizCorrect;
  int get _quizAttempted => _userData.quizAttempted;
  bool get _dailyChallengeCompleted =>
      _userData.dailyChallengeCompletedDay == formatLearningDay(DateTime.now());
  Map<String, VocabularyWord> get _bookmarkedWords => _userData.bookmarkedWords;
  Set<String> get _studiedWords => _userData.learnedWords;
  List<LearningActivity> get _completedActivities =>
      _userData.completedActivities;
  int get _quizAccuracy =>
      _quizAttempted == 0 ? 0 : (_quizCorrect * 100 / _quizAttempted).round();
  int get _dailyActivities {
    var completed = 0;
    if (_dailyWordLearned) completed++;
    if (_userData.lastQuizCompletedDay == formatLearningDay(DateTime.now())) {
      completed++;
    }
    if (_bookmarkedWords.isNotEmpty) completed++;
    if (_dailyChallengeCompleted) completed++;
    return completed;
  }

  void _recordDailyChallengeCompletion(int score, int total) {
    final today = formatLearningDay(DateTime.now());
    setState(() {
      _userData = _userData.copyWith(
        dailyChallengeCompletedDay: today,
        completedActivities: [
          LearningActivity(
            title: 'Daily learning challenge',
            detail: '$score out of $total correct',
            day: today,
          ),
          ..._userData.completedActivities,
        ],
      );
    });
    _saveUserData();
    _recordLearning([
      LearningEvent.challengeCompleted,
      if (score == total) LearningEvent.perfectScore,
    ]);
  }

  void _recordQuizCompletion(int correct, int total) {
    final today = formatLearningDay(DateTime.now());
    setState(() {
      _userData = _userData.copyWith(
        completedQuizzes: _completedQuizzes + 1,
        quizCorrect: _quizCorrect + correct,
        quizAttempted: _quizAttempted + total,
        lastQuizCompletedDay: today,
        completedActivities: [
          LearningActivity(
            title: 'Vocabulary quiz',
            detail: '$correct out of $total correct',
            day: today,
          ),
          ..._userData.completedActivities,
        ],
      );
    });
    _saveUserData();
    _recordLearning([
      LearningEvent.quizCompleted,
      if (correct == total) LearningEvent.perfectScore,
    ]);
  }

  _DailyVocabulary get _todayWord {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final index =
        day.difference(DateTime.utc(2024)).inDays.abs() % _dailyWords.length;
    return _dailyWords[index];
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get _displayName {
    final name = widget.user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name.split(' ').first;
    return widget.user.email.split('@').first;
  }

  List<_LearningCategory> get _visibleCategories {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _categories;
    return _categories
        .where(
          (category) =>
              category.name.toLowerCase().contains(query) ||
              category.description.toLowerCase().contains(query),
        )
        .toList();
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    try {
      await widget.authRepository.signOut();
    } on AuthFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  void _toggleDailyWord() {
    final today = formatLearningDay(DateTime.now());
    final wasLearned = _dailyWordLearned;
    setState(() {
      if (wasLearned) {
        final learnedWords = Set<String>.from(_userData.learnedWords)
          ..remove(_todayWord.word);
        _userData = _userData.copyWith(
          learnedWords: learnedWords,
          clearDailyWordLearnedDay: true,
        );
      } else {
        _userData = _userData.copyWith(
          learnedWords: {..._userData.learnedWords, _todayWord.word},
          dailyWordLearnedDay: today,
        );
      }
    });
    _saveUserData();
    if (!wasLearned) {
      _recordLearning(const [LearningEvent.wordLearned]);
    }
  }

  void _toggleBookmark(VocabularyWord word) {
    setState(() {
      final bookmarks = Map<String, VocabularyWord>.from(
        _userData.bookmarkedWords,
      );
      if (bookmarks.containsKey(word.word)) {
        bookmarks.remove(word.word);
      } else {
        bookmarks[word.word] = word;
      }
      _userData = _userData.copyWith(bookmarkedWords: bookmarks);
    });
    _saveUserData();
    if (_bookmarkedWords.containsKey(word.word)) {
      _recordLearning(const [LearningEvent.bookmarkAdded]);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _savedSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingLearningData) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_learningDataError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_learningDataError!, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _isLoadingLearningData = true;
                      _learningDataError = null;
                    });
                    unawaited(_loadLearningProgress());
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final categories = _visibleCategories;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const WordivaLogo(),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            'Wordiva',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Sign out',
                            onPressed: _isSigningOut ? null : _signOut,
                            icon: _isSigningOut
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.logout_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        '$_greeting, $_displayName',
                        key: const ValueKey('dashboard-greeting'),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Ready to discover a new word?',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        key: const ValueKey('category-search'),
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        textInputAction: TextInputAction.search,
                        decoration: const InputDecoration(
                          hintText: 'Search learning categories',
                          prefixIcon: Icon(Icons.search_rounded),
                          suffixIcon: Icon(Icons.tune_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionHeading(
                        eyebrow: 'A MOMENT OF WORDIVA',
                        title: 'Word of the day',
                        icon: Icons.auto_awesome_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _DailyWordCard(
                        word: _todayWord,
                        isLearned: _dailyWordLearned,
                        onToggleLearned: _toggleDailyWord,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Card(
                        key: const ValueKey('daily-learning-challenge-card'),
                        child: ListTile(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DailyChallengeScreen(
                                  onComplete: _recordDailyChallengeCompletion,
                                ),
                              ),
                            );
                          },
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Icon(
                              _dailyChallengeCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.rocket_launch_rounded,
                              color: colors.onTertiaryContainer,
                            ),
                          ),
                          title: const Text('Daily learning challenge'),
                          subtitle: Text(
                            _dailyChallengeCompleted
                                ? 'Completed today · Practice again'
                                : 'Learn 3 new words and answer 3 questions',
                          ),
                          trailing: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        key: const ValueKey('home-streak-achievements-card'),
                        child: ListTile(
                          onTap: _openStreakAchievements,
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colors.secondaryContainer,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Icon(
                              Icons.local_fire_department_rounded,
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                          title: Text(
                            '${_learningProgress.currentStreak()} day learning streak',
                            key: const ValueKey('home-streak-count'),
                          ),
                          subtitle: Text(
                            '${_learningProgress.unlockedBadgeCount} of ${kLearningBadges.length} badges earned · Best ${_learningProgress.bestStreak} days',
                          ),
                          trailing: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionHeading(
                        eyebrow: 'YOUR LEARNING JOURNEY',
                        title: 'Your progress',
                        icon: Icons.insights_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 480;
                          final statCards = [
                            _ProgressCard(
                              icon: Icons.menu_book_rounded,
                              label: 'Words learned',
                              value: '$_wordsLearned',
                              accent: colors.primary,
                              tint: colors.primaryContainer,
                            ),
                            _ProgressCard(
                              icon: Icons.quiz_rounded,
                              label: 'Quizzes completed',
                              value: '$_completedQuizzes',
                              accent: const Color(0xFFB36B14),
                              tint: const Color(0xFFFFEBD1),
                            ),
                            _ProgressCard(
                              icon: Icons.track_changes_rounded,
                              label: 'Quiz accuracy',
                              value: '$_quizAccuracy%',
                              accent: colors.tertiary,
                              tint: const Color(0xFFE5E8FF),
                            ),
                            _ProgressCard(
                              icon: Icons.calendar_today_rounded,
                              label: 'Daily activities',
                              value: '$_dailyActivities',
                              accent: colors.secondary,
                              tint: colors.secondaryContainer,
                            ),
                            _ProgressCard(
                              icon: Icons.flag_rounded,
                              label: 'Daily goal',
                              value: '$_wordsLearned / 5',
                              accent: colors.tertiary,
                              tint: const Color(0xFFE5E8FF),
                            ),
                          ];

                          if (compact) {
                            return Column(
                              children: [
                                for (final card in statCards) ...[
                                  card,
                                  if (card != statCards.last)
                                    const SizedBox(height: AppSpacing.sm),
                                ],
                              ],
                            );
                          }
                          return Row(
                            children: [
                              for (
                                var index = 0;
                                index < statCards.length;
                                index++
                              ) ...[
                                Expanded(child: statCards[index]),
                                if (index < statCards.length - 1)
                                  const SizedBox(width: AppSpacing.sm),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        key: const ValueKey('daily-learning-activities'),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Today’s activities',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _ActivityRow(
                                key: const ValueKey('activity-daily-word'),
                                label: 'Learn today’s word',
                                completed: _dailyWordLearned,
                              ),
                              _ActivityRow(
                                key: const ValueKey('activity-quiz'),
                                label: 'Complete a quiz',
                                completed:
                                    _userData.lastQuizCompletedDay ==
                                    formatLearningDay(DateTime.now()),
                              ),
                              _ActivityRow(
                                key: const ValueKey('activity-save-word'),
                                label: 'Save a vocabulary word',
                                completed: _bookmarkedWords.isNotEmpty,
                              ),
                              _ActivityRow(
                                key: const ValueKey('activity-daily-challenge'),
                                label: 'Complete the daily challenge',
                                completed: _dailyChallengeCompleted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionHeading(
                        eyebrow: 'FIND YOUR NEXT FAVORITE',
                        title: 'Learning categories',
                        icon: Icons.grid_view_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (categories.isEmpty)
                        _EmptySearchState(query: _searchController.text)
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 540 ? 2 : 1;
                            final itemWidth = columns == 2
                                ? (constraints.maxWidth - AppSpacing.sm) / 2
                                : constraints.maxWidth;
                            return Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                for (final category in categories)
                                  SizedBox(
                                    width: itemWidth,
                                    child: _CategoryCard(category: category),
                                  ),
                              ],
                            );
                          },
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: Text(
                          'A small step today, a richer vocabulary tomorrow.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _buildExplorerPage(categories),
          _buildSavedPage(colors),
          _buildProfilePage(colors),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            key: ValueKey('nav-home'),
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            key: ValueKey('nav-explorer'),
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explorer',
          ),
          NavigationDestination(
            key: ValueKey('nav-saved'),
            icon: Icon(Icons.bookmark_outline_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
          NavigationDestination(
            key: ValueKey('nav-profile'),
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildExplorerPage(List<_LearningCategory> categories) {
    return VocabularySearchScreen(
      bookmarkedWords: _bookmarkedWords.keys.toSet(),
      onBookmarkToggle: _toggleBookmark,
      onQuizComplete: _recordQuizCompletion,
      soundEnabled: widget.soundEnabled,
      soundVolume: widget.soundVolume,
    );
  }

  Widget _buildSavedPage(ColorScheme colors) {
    final query = _savedQuery.trim().toLowerCase();
    final savedWords = _bookmarkedWords.values.where((word) {
      if (query.isEmpty) return true;
      return word.word.toLowerCase().contains(query) ||
          word.meaning.toLowerCase().contains(query) ||
          word.easyExplanation.toLowerCase().contains(query) ||
          word.example.toLowerCase().contains(query) ||
          word.partOfSpeech.toLowerCase().contains(query) ||
          word.synonyms.any((synonym) => synonym.toLowerCase().contains(query));
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Saved words', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Your bookmarked words, ready to revisit',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const ValueKey('saved-words-search-field'),
            controller: _savedSearchController,
            onChanged: (value) => setState(() => _savedQuery = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search saved words or meanings',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _savedQuery.isEmpty
                  ? null
                  : IconButton(
                      key: const ValueKey('clear-saved-words-search'),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _savedSearchController.clear();
                        setState(() => _savedQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_dailyWordLearned)
            Card(
              child: ListTile(
                leading: const Icon(Icons.auto_awesome_rounded),
                title: Text(_todayWord.word),
                subtitle: Text(_todayWord.partOfSpeech),
                trailing: const Icon(Icons.check_circle_rounded),
              ),
            ),
          if (_bookmarkedWords.isEmpty &&
              !_dailyWordLearned &&
              _savedQuery.trim().isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Icon(
                      Icons.bookmark_border_rounded,
                      size: 48,
                      color: colors.outline,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'No saved words yet',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Bookmark a word from Explorer to keep it here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          if (savedWords.isEmpty && query.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'No saved words match "$_savedQuery".',
                  key: const ValueKey('saved-words-no-results'),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          for (final word in savedWords)
            Card(
              key: ValueKey('saved-word-${word.word}'),
              child: ListTile(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WordDetailsScreen(
                        word: word,
                        isBookmarked: true,
                        onBookmarkToggle: _toggleBookmark,
                        soundEnabled: widget.soundEnabled,
                        soundVolume: widget.soundVolume,
                      ),
                    ),
                  );
                },
                leading: const Icon(Icons.bookmark_rounded),
                title: Text(word.word),
                subtitle: Text(word.meaning),
                trailing: IconButton(
                  key: ValueKey('remove-bookmark-${word.word}'),
                  tooltip: 'Remove bookmark',
                  onPressed: () => _toggleBookmark(word),
                  icon: const Icon(Icons.bookmark_remove_outlined),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfilePage(ColorScheme colors) {
    final earnedBadges = kLearningBadges
        .where((badge) => _learningProgress.isBadgeUnlocked(badge.id))
        .toList();

    return SafeArea(
      child: ListView(
        key: const ValueKey('profile-content'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Profile',
            key: const ValueKey('profile-heading'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Personal information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            key: const ValueKey('profile-personal-information'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colors.primaryContainer,
                    child: Text(
                      _displayName.isNotEmpty
                          ? _displayName.characters.first.toUpperCase()
                          : '?',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName,
                          key: const ValueKey('profile-display-name'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          widget.user.email,
                          key: const ValueKey('profile-email'),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Learning statistics',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
              final statistics = [
                _ProfileStat(
                  key: const ValueKey('profile-stat-words'),
                  icon: Icons.menu_book_rounded,
                  label: 'Words learned',
                  value: '${_learningProgress.wordsLearned}',
                  color: colors.primary,
                  tint: colors.primaryContainer,
                ),
                _ProfileStat(
                  key: const ValueKey('profile-stat-quizzes'),
                  icon: Icons.quiz_rounded,
                  label: 'Quizzes completed',
                  value: '${_learningProgress.quizzesCompleted}',
                  color: colors.tertiary,
                  tint: colors.tertiaryContainer,
                ),
                _ProfileStat(
                  key: const ValueKey('profile-stat-challenges'),
                  icon: Icons.rocket_launch_rounded,
                  label: 'Challenges completed',
                  value: '${_learningProgress.challengesCompleted}',
                  color: colors.secondary,
                  tint: colors.secondaryContainer,
                ),
                _ProfileStat(
                  key: const ValueKey('profile-stat-active-days'),
                  icon: Icons.calendar_month_rounded,
                  label: 'Active learning days',
                  value: '${_learningProgress.activeDayCount}',
                  color: const Color(0xFFB36B14),
                  tint: const Color(0xFFFFEBD1),
                ),
              ];
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final statistic in statistics)
                    SizedBox(width: itemWidth, child: statistic),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            key: const ValueKey('profile-achievements'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Achievements',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '${_learningProgress.unlockedBadgeCount} / ${kLearningBadges.length}',
                        key: const ValueKey('profile-achievement-count'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    earnedBadges.isEmpty
                        ? 'Keep learning to unlock your first badge.'
                        : 'Recently earned badges',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (earnedBadges.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      key: const ValueKey('profile-earned-badges'),
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final badge in earnedBadges.take(3))
                          Chip(
                            avatar: Icon(badge.icon, size: 18),
                            label: Text(badge.title),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${_learningProgress.currentStreak()} day current streak · '
                    '${_learningProgress.bestStreak} day best streak',
                    key: const ValueKey('profile-streak-summary'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              key: const ValueKey('open-learning-history'),
              leading: const Icon(Icons.history_rounded),
              title: const Text('Learning history'),
              subtitle: const Text('Revisit studied words and activities'),
              trailing: const Icon(Icons.arrow_forward_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LearningHistoryScreen(
                      learnedWords: _studiedWords.toList(),
                      savedWords: _bookmarkedWords.values.toList(),
                      completedActivities: _completedActivities,
                      soundEnabled: widget.soundEnabled,
                      soundVolume: widget.soundVolume,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              key: const ValueKey('open-streak-achievements'),
              leading: const Icon(Icons.local_fire_department_rounded),
              title: const Text('Streak & achievements'),
              subtitle: Text(
                '${_learningProgress.currentStreak()} day streak · ${_learningProgress.unlockedBadgeCount} badges earned',
              ),
              trailing: const Icon(Icons.arrow_forward_rounded),
              onTap: _openStreakAchievements,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              key: const ValueKey('open-settings'),
              leading: const Icon(Icons.settings_rounded),
              title: const Text('Settings'),
              subtitle: const Text('Theme, notifications, and sound'),
              trailing: const Icon(Icons.arrow_forward_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsScreen(
                      themeMode: widget.themeMode,
                      notificationsEnabled: widget.notificationsEnabled,
                      soundEnabled: widget.soundEnabled,
                      soundVolume: widget.soundVolume,
                      errorMessage: widget.settingsError,
                      onThemeModeChanged: widget.onThemeModeChanged,
                      onNotificationsChanged:
                          widget.onNotificationsChanged,
                      onSoundChanged: widget.onSoundChanged,
                      onSoundVolumeChanged: widget.onSoundVolumeChanged,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _isSigningOut ? null : _signOut,
            icon: _isSigningOut
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _DailyVocabulary {
  const _DailyVocabulary({
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.meaning,
    required this.example,
  });

  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final String meaning;
  final String example;
}

class _LearningCategory {
  const _LearningCategory({
    required this.name,
    required this.description,
    required this.wordCount,
    required this.icon,
    required this.color,
    required this.tint,
  });

  final String name;
  final String description;
  final int wordCount;
  final IconData icon;
  final Color color;
  final Color tint;
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  letterSpacing: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        Icon(icon, color: colors.primary),
      ],
    );
  }
}

class _DailyWordCard extends StatelessWidget {
  const _DailyWordCard({
    required this.word,
    required this.isLearned,
    required this.onToggleLearned,
  });

  final _DailyVocabulary word;
  final bool isLearned;
  final VoidCallback onToggleLearned;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const ValueKey('daily-word-card'),
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'TODAY\'S PICK',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.wb_sunny_outlined, color: Color(0xFFFFD18B)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.word,
                        key: const ValueKey('daily-word-name'),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Pronunciation: ${word.pronunciation}  •  ${word.partOfSpeech}',
                        key: const ValueKey('daily-word-pronunciation'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 44,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Meaning: ${word.meaning}',
              key: const ValueKey('daily-word-meaning'),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.white, height: 1.45),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Example: “${word.example}”',
                    key: const ValueKey('daily-word-example'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton.tonalIcon(
                  onPressed: onToggleLearned,
                  icon: Icon(
                    isLearned
                        ? Icons.check_circle_rounded
                        : Icons.bookmark_add_outlined,
                    size: 18,
                  ),
                  label: Text(isLearned ? 'Learned' : 'Learn it'),
                  style: FilledButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 21, color: color),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    super.key,
    required this.label,
    required this.completed,
  });

  final String label;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            completed
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: completed ? colors.primary : colors.outline,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: completed
                    ? colors.onSurface
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
          Text(completed ? 'Done' : 'To do'),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 21, color: accent),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: accent, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final _LearningCategory category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: category.tint,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(category.icon, color: category.color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    category.description,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${category.wordCount} words to explore',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: category.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.outline,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Icon(
              Icons.search_off_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'No categories found for “$query”. Try another search.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

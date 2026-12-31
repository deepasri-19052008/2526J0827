import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LearningEvent {
  wordLearned,
  bookmarkAdded,
  quizCompleted,
  challengeCompleted,
  perfectScore,
}

class LearningBadge {
  LearningBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.target,
    required this.valueOf,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int target;
  final int Function(LearningProgress progress) valueOf;

  int progressOf(LearningProgress progress) =>
      valueOf(progress).clamp(0, target);

  bool isEarned(LearningProgress progress) => valueOf(progress) >= target;
}

final List<LearningBadge> kLearningBadges = [
  LearningBadge(
    id: 'first-word',
    title: 'First Word',
    description: 'Mark your first word as learned.',
    icon: Icons.menu_book_rounded,
    target: 1,
    valueOf: (progress) => progress.wordsLearned,
  ),
  LearningBadge(
    id: 'word-collector',
    title: 'Word Collector',
    description: 'Save 5 vocabulary words to your collection.',
    icon: Icons.bookmark_rounded,
    target: 5,
    valueOf: (progress) => progress.bookmarksAdded,
  ),
  LearningBadge(
    id: 'quiz-starter',
    title: 'Quiz Starter',
    description: 'Complete your first vocabulary quiz.',
    icon: Icons.quiz_rounded,
    target: 1,
    valueOf: (progress) => progress.quizzesCompleted,
  ),
  LearningBadge(
    id: 'quiz-ace',
    title: 'Quiz Ace',
    description: 'Complete 5 vocabulary quizzes.',
    icon: Icons.emoji_events_rounded,
    target: 5,
    valueOf: (progress) => progress.quizzesCompleted,
  ),
  LearningBadge(
    id: 'challenge-finisher',
    title: 'Challenge Finisher',
    description: 'Complete a daily learning challenge.',
    icon: Icons.rocket_launch_rounded,
    target: 1,
    valueOf: (progress) => progress.challengesCompleted,
  ),
  LearningBadge(
    id: 'perfect-score',
    title: 'Flawless',
    description: 'Earn a perfect score in a quiz or challenge.',
    icon: Icons.stars_rounded,
    target: 1,
    valueOf: (progress) => progress.perfectScores,
  ),
  LearningBadge(
    id: 'three-day-streak',
    title: 'On a Roll',
    description: 'Learn on 3 consecutive days.',
    icon: Icons.local_fire_department_rounded,
    target: 3,
    valueOf: (progress) => progress.bestStreak,
  ),
  LearningBadge(
    id: 'seven-day-streak',
    title: 'Week of Words',
    description: 'Keep a 7-day learning streak.',
    icon: Icons.bolt_rounded,
    target: 7,
    valueOf: (progress) => progress.bestStreak,
  ),
  LearningBadge(
    id: 'fourteen-day-streak',
    title: 'Steady Scholar',
    description: 'Keep a 14-day learning streak.',
    icon: Icons.workspace_premium_rounded,
    target: 14,
    valueOf: (progress) => progress.bestStreak,
  ),
];

DateTime normalizeLearningDay(DateTime date) =>
    DateTime(date.year, date.month, date.day);

String formatLearningDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

DateTime parseLearningDay(String value) {
  final parts = value.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

class LearningProgress {
  const LearningProgress({
    this.activeDays = const {},
    this.unlockedBadges = const {},
    this.wordsLearned = 0,
    this.bookmarksAdded = 0,
    this.quizzesCompleted = 0,
    this.challengesCompleted = 0,
    this.perfectScores = 0,
  });

  final Set<DateTime> activeDays;
  final Map<String, DateTime> unlockedBadges;
  final int wordsLearned;
  final int bookmarksAdded;
  final int quizzesCompleted;
  final int challengesCompleted;
  final int perfectScores;

  int get activeDayCount => activeDays.length;
  int get unlockedBadgeCount => unlockedBadges.length;

  int currentStreak([DateTime? now]) {
    final today = normalizeLearningDay(now ?? DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    if (!activeDays.contains(today) && !activeDays.contains(yesterday)) {
      return 0;
    }
    var cursor = activeDays.contains(today) ? today : yesterday;
    var count = 0;
    while (activeDays.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get bestStreak {
    if (activeDays.isEmpty) return 0;
    final days = activeDays.toList()..sort();
    var best = 1;
    var run = 1;
    for (var index = 1; index < days.length; index++) {
      final expected = days[index - 1].add(const Duration(days: 1));
      run = days[index] == expected ? run + 1 : 1;
      if (run > best) best = run;
    }
    return best;
  }

  bool isBadgeUnlocked(String badgeId) => unlockedBadges.containsKey(badgeId);

  DateTime? badgeUnlockedAt(String badgeId) => unlockedBadges[badgeId];

  LearningProgressUpdate record(
    Iterable<LearningEvent> events, {
    DateTime? now,
  }) {
    final day = normalizeLearningDay(now ?? DateTime.now());
    var words = wordsLearned;
    var bookmarks = bookmarksAdded;
    var quizzes = quizzesCompleted;
    var challenges = challengesCompleted;
    var perfect = perfectScores;

    for (final event in events) {
      switch (event) {
        case LearningEvent.wordLearned:
          words++;
        case LearningEvent.bookmarkAdded:
          bookmarks++;
        case LearningEvent.quizCompleted:
          quizzes++;
        case LearningEvent.challengeCompleted:
          challenges++;
        case LearningEvent.perfectScore:
          perfect++;
      }
    }

    final days = {...activeDays, day};
    var candidate = LearningProgress(
      activeDays: days,
      unlockedBadges: unlockedBadges,
      wordsLearned: words,
      bookmarksAdded: bookmarks,
      quizzesCompleted: quizzes,
      challengesCompleted: challenges,
      perfectScores: perfect,
    );

    final newUnlocks = <String, DateTime>{};
    final unlocked = <LearningBadge>[];
    for (final badge in kLearningBadges) {
      if (badge.isEarned(candidate) && !unlockedBadges.containsKey(badge.id)) {
        newUnlocks[badge.id] = day;
        unlocked.add(badge);
      }
    }
    candidate = LearningProgress(
      activeDays: days,
      unlockedBadges: {...unlockedBadges, ...newUnlocks},
      wordsLearned: words,
      bookmarksAdded: bookmarks,
      quizzesCompleted: quizzes,
      challengesCompleted: challenges,
      perfectScores: perfect,
    );

    return LearningProgressUpdate(
      progress: candidate,
      newlyUnlocked: unlocked,
    );
  }

  Map<String, Object?> toJson() => {
    'activeDays': activeDays.map(formatLearningDay).toList()..sort(),
    'unlockedBadges': unlockedBadges.map(
      (key, value) => MapEntry(key, formatLearningDay(value)),
    ),
    'wordsLearned': wordsLearned,
    'bookmarksAdded': bookmarksAdded,
    'quizzesCompleted': quizzesCompleted,
    'challengesCompleted': challengesCompleted,
    'perfectScores': perfectScores,
  };

  factory LearningProgress.fromJson(Map<String, Object?> json) {
    final rawDays = json['activeDays'];
    final rawBadges = json['unlockedBadges'];
    final days = <DateTime>{};
    if (rawDays is List) {
      for (final item in rawDays) {
        if (item is String) {
          try {
            days.add(parseLearningDay(item));
          } catch (_) {}
        }
      }
    }
    final badges = <String, DateTime>{};
    if (rawBadges is Map) {
      rawBadges.forEach((key, value) {
        if (key is String && value is String) {
          try {
            badges[key] = parseLearningDay(value);
          } catch (_) {}
        }
      });
    }
    return LearningProgress(
      activeDays: days,
      unlockedBadges: badges,
      wordsLearned: (json['wordsLearned'] as num?)?.toInt() ?? 0,
      bookmarksAdded: (json['bookmarksAdded'] as num?)?.toInt() ?? 0,
      quizzesCompleted: (json['quizzesCompleted'] as num?)?.toInt() ?? 0,
      challengesCompleted: (json['challengesCompleted'] as num?)?.toInt() ?? 0,
      perfectScores: (json['perfectScores'] as num?)?.toInt() ?? 0,
    );
  }
}

class LearningProgressUpdate {
  const LearningProgressUpdate({
    required this.progress,
    required this.newlyUnlocked,
  });

  final LearningProgress progress;
  final List<LearningBadge> newlyUnlocked;
}

abstract final class LearningProgressStorage {
  static String keyFor(String userId) => 'wordiva_learning_progress_$userId';

  static Future<LearningProgress> load(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(keyFor(userId));
    if (raw == null) return const LearningProgress();
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Saved learning progress must be an object');
    }
    return LearningProgress.fromJson(decoded);
  }

  static Future<void> save(String userId, LearningProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(keyFor(userId), jsonEncode(progress.toJson()))) {
      throw StateError('Local storage declined the learning progress update.');
    }
  }
}

import 'vocabulary_word.dart';

class LearningActivity {
  const LearningActivity({
    required this.title,
    required this.detail,
    required this.day,
  });

  final String title;
  final String detail;
  final String day;

  Map<String, Object?> toJson() => {
    'title': title,
    'detail': detail,
    'day': day,
  };

  factory LearningActivity.fromJson(Map<String, Object?> json) {
    final title = json['title'];
    final detail = json['detail'];
    final day = json['day'];
    if (title is! String || detail is! String || day is! String) {
      throw const FormatException('Invalid learning activity');
    }
    return LearningActivity(title: title, detail: detail, day: day);
  }
}

class UserLearningData {
  const UserLearningData({
    this.bookmarkedWords = const {},
    this.learnedWords = const {},
    this.completedActivities = const [],
    this.completedQuizzes = 0,
    this.quizCorrect = 0,
    this.quizAttempted = 0,
    this.dailyWordLearnedDay,
    this.dailyChallengeCompletedDay,
    this.lastQuizCompletedDay,
  });

  final Map<String, VocabularyWord> bookmarkedWords;
  final Set<String> learnedWords;
  final List<LearningActivity> completedActivities;
  final int completedQuizzes;
  final int quizCorrect;
  final int quizAttempted;
  final String? dailyWordLearnedDay;
  final String? dailyChallengeCompletedDay;
  final String? lastQuizCompletedDay;

  UserLearningData copyWith({
    Map<String, VocabularyWord>? bookmarkedWords,
    Set<String>? learnedWords,
    List<LearningActivity>? completedActivities,
    String? dailyWordLearnedDay,
    bool clearDailyWordLearnedDay = false,
    String? dailyChallengeCompletedDay,
    String? lastQuizCompletedDay,
    int? completedQuizzes,
    int? quizCorrect,
    int? quizAttempted,
  }) => UserLearningData(
    bookmarkedWords: bookmarkedWords ?? this.bookmarkedWords,
    learnedWords: learnedWords ?? this.learnedWords,
    completedActivities: completedActivities ?? this.completedActivities,
    completedQuizzes: completedQuizzes ?? this.completedQuizzes,
    quizCorrect: quizCorrect ?? this.quizCorrect,
    quizAttempted: quizAttempted ?? this.quizAttempted,
    dailyWordLearnedDay: clearDailyWordLearnedDay
        ? null
        : dailyWordLearnedDay ?? this.dailyWordLearnedDay,
    dailyChallengeCompletedDay:
        dailyChallengeCompletedDay ?? this.dailyChallengeCompletedDay,
    lastQuizCompletedDay: lastQuizCompletedDay ?? this.lastQuizCompletedDay,
  );

  Map<String, Object?> toJson() => {
    'bookmarkedWords': bookmarkedWords.map(
      (key, value) => MapEntry(key, value.toJson()),
    ),
    'learnedWords': learnedWords.toList()..sort(),
    'completedActivities': completedActivities
        .map((activity) => activity.toJson())
        .toList(),
    'completedQuizzes': completedQuizzes,
    'quizCorrect': quizCorrect,
    'quizAttempted': quizAttempted,
    'dailyWordLearnedDay': dailyWordLearnedDay,
    'dailyChallengeCompletedDay': dailyChallengeCompletedDay,
    'lastQuizCompletedDay': lastQuizCompletedDay,
  };

  factory UserLearningData.fromJson(Map<String, Object?> json) {
    final rawBookmarks = json['bookmarkedWords'];
    final rawLearnedWords = json['learnedWords'];
    final rawActivities = json['completedActivities'];
    if (rawBookmarks is! Map ||
        rawLearnedWords is! List ||
        rawActivities is! List ||
        rawLearnedWords.any((word) => word is! String)) {
      throw const FormatException('Invalid saved learning data');
    }

    final bookmarks = <String, VocabularyWord>{};
    rawBookmarks.forEach((key, value) {
      if (key is! String || value is! Map) {
        throw const FormatException('Invalid saved bookmark');
      }
      bookmarks[key] = VocabularyWord.fromJson(
        Map<String, Object?>.from(value),
      );
    });

    final activities = rawActivities.map((activity) {
      if (activity is! Map) {
        throw const FormatException('Invalid saved learning activity');
      }
      return LearningActivity.fromJson(Map<String, Object?>.from(activity));
    }).toList();

    int readCount(String key) {
      final value = json[key];
      if (value is! num || value < 0) {
        throw FormatException('Invalid saved learning count: $key');
      }
      return value.toInt();
    }

    String? readDay(String key) {
      final value = json[key];
      if (value == null) return null;
      if (value is! String) {
        throw FormatException('Invalid saved learning date: $key');
      }
      return value;
    }

    return UserLearningData(
      bookmarkedWords: bookmarks,
      learnedWords: rawLearnedWords.cast<String>().toSet(),
      completedActivities: activities,
      completedQuizzes: readCount('completedQuizzes'),
      quizCorrect: readCount('quizCorrect'),
      quizAttempted: readCount('quizAttempted'),
      dailyWordLearnedDay: readDay('dailyWordLearnedDay'),
      dailyChallengeCompletedDay: readDay('dailyChallengeCompletedDay'),
      lastQuizCompletedDay: readDay('lastQuizCompletedDay'),
    );
  }
}

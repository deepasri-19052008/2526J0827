class VocabularyWord {
  const VocabularyWord({
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.meaning,
    required this.easyExplanation,
    required this.example,
    required this.synonyms,
    required this.antonyms,
    required this.topics,
    required this.level,
  });

  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final String meaning;
  final String easyExplanation;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> topics;
  final String level;

  Map<String, Object?> toJson() => {
    'word': word,
    'pronunciation': pronunciation,
    'partOfSpeech': partOfSpeech,
    'meaning': meaning,
    'easyExplanation': easyExplanation,
    'example': example,
    'synonyms': synonyms,
    'antonyms': antonyms,
    'topics': topics,
    'level': level,
  };

  factory VocabularyWord.fromJson(Map<String, Object?> json) {
    List<String> readStrings(String key) {
      final value = json[key];
      if (value is! List || value.any((item) => item is! String)) {
        throw FormatException('Invalid vocabulary word field: $key');
      }
      return value.cast<String>();
    }

    String readString(String key) {
      final value = json[key];
      if (value is! String) {
        throw FormatException('Invalid vocabulary word field: $key');
      }
      return value;
    }

    return VocabularyWord(
      word: readString('word'),
      pronunciation: readString('pronunciation'),
      partOfSpeech: readString('partOfSpeech'),
      meaning: readString('meaning'),
      easyExplanation: readString('easyExplanation'),
      example: readString('example'),
      synonyms: readStrings('synonyms'),
      antonyms: readStrings('antonyms'),
      topics: readStrings('topics'),
      level: readString('level'),
    );
  }
}

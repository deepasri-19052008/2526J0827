import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';
import 'vocabulary_flashcards_screen.dart';
import 'vocabulary_quiz_screen.dart';
import 'vocabulary_fill_blanks_screen.dart';
import 'vocabulary_matching_screen.dart';
import 'vocabulary_conversation_screen.dart';

class VocabularySearchScreen extends StatefulWidget {
  const VocabularySearchScreen({
    super.key,
    this.bookmarkedWords = const {},
    this.onBookmarkToggle,
    this.onQuizComplete,
    this.soundEnabled = true,
    this.soundVolume = 1,
  });

  final Set<String> bookmarkedWords;
  final ValueChanged<VocabularyWord>? onBookmarkToggle;
  final void Function(int correct, int total)? onQuizComplete;
  final bool soundEnabled;
  final double soundVolume;

  @override
  State<VocabularySearchScreen> createState() => _VocabularySearchScreenState();
}

class _VocabularySearchScreenState extends State<VocabularySearchScreen> {
  static const _topics = [
    'Daily life',
    'Education',
    'Workplace',
    'Travel',
    'Technology',
    'Communication',
  ];

  static const _levels = ['Beginner', 'Intermediate', 'Advanced'];

  static const _vocabulary = [
    VocabularyWord(
      word: 'serendipity',
      pronunciation: '/ˌser.ənˈdɪp.ə.ti/',
      partOfSpeech: 'noun',
      meaning: 'The joy of finding something lovely when you are not looking.',
      easyExplanation: 'A happy surprise: finding something good by accident.',
      example: 'Finding that little cafe by chance was pure serendipity.',
      synonyms: ['chance', 'luck', 'discovery'],
      antonyms: ['misfortune', 'design'],
      topics: ['Daily life', 'Travel'],
      level: 'Advanced',
    ),
    VocabularyWord(
      word: 'resilient',
      pronunciation: '/rɪˈzɪl.i.ənt/',
      partOfSpeech: 'adjective',
      meaning: 'Able to recover quickly after difficulties or change.',
      easyExplanation:
          'You are resilient when you bounce back after something hard.',
      example: 'She stayed resilient and kept practicing after the setback.',
      synonyms: ['adaptable', 'strong', 'durable'],
      antonyms: ['fragile', 'weak', 'vulnerable'],
      topics: ['Daily life', 'Education', 'Workplace'],
      level: 'Intermediate',
    ),
    VocabularyWord(
      word: 'eloquent',
      pronunciation: '/ˈel.ə.kwənt/',
      partOfSpeech: 'adjective',
      meaning: 'Fluent or persuasive in speaking or writing.',
      easyExplanation:
          'Someone who uses words clearly and strongly to make a point.',
      example: 'He gave an eloquent thank-you speech at dinner.',
      synonyms: ['articulate', 'expressive', 'persuasive'],
      antonyms: ['inarticulate', 'tongue-tied', 'vague'],
      topics: ['Education', 'Workplace', 'Communication'],
      level: 'Advanced',
    ),
    VocabularyWord(
      word: 'luminous',
      pronunciation: '/ˈluː.mɪ.nəs/',
      partOfSpeech: 'adjective',
      meaning: 'Giving off light or appearing bright and clear.',
      easyExplanation:
          'Something that shines or glows, or stands out very clearly.',
      example: 'The luminous screen was easy to read in the dark.',
      synonyms: ['radiant', 'bright', 'glowing'],
      antonyms: ['dim', 'dark', 'dull'],
      topics: ['Technology'],
      level: 'Intermediate',
    ),
    VocabularyWord(
      word: 'meticulous',
      pronunciation: '/məˈtɪk.jə.ləs/',
      partOfSpeech: 'adjective',
      meaning: 'Very careful about small details and accuracy.',
      easyExplanation:
          'You pay close attention so even the tiny details are correct.',
      example: 'Maya is meticulous when checking her grocery list.',
      synonyms: ['precise', 'careful', 'thorough'],
      antonyms: ['careless', 'negligent', 'sloppy'],
      topics: ['Education', 'Workplace'],
      level: 'Intermediate',
    ),
    VocabularyWord(
      word: 'curiosity',
      pronunciation: '/ˌkjʊə.riˈɒs.ə.ti/',
      partOfSpeech: 'noun',
      meaning: 'A strong desire to know or learn something.',
      easyExplanation:
          'Curiosity is the feeling that makes you want to ask and explore.',
      example: 'My curiosity made me ask how the recipe worked.',
      synonyms: ['interest', 'inquisitiveness', 'wonder'],
      antonyms: ['indifference', 'apathy', 'disinterest'],
      topics: ['Daily life', 'Education', 'Technology'],
      level: 'Intermediate',
    ),
    VocabularyWord(
      word: 'tranquil',
      pronunciation: '/ˈtræŋ.kwɪl/',
      partOfSpeech: 'adjective',
      meaning: 'Free from disturbance; calm and peaceful.',
      easyExplanation: 'A quiet and calm feeling, with no rush or noise.',
      example: 'We enjoyed a tranquil walk through the park.',
      synonyms: ['peaceful', 'serene', 'still'],
      antonyms: ['chaotic', 'agitated', 'turbulent'],
      topics: ['Daily life', 'Travel'],
      level: 'Intermediate',
    ),
    VocabularyWord(
      word: 'routine',
      pronunciation: '/ruːˈtiːn/',
      partOfSpeech: 'noun',
      meaning: 'A regular way of doing things in everyday life.',
      easyExplanation:
          'A simple set of actions you repeat at about the same time.',
      example: 'A short morning routine helps me start the day calmly.',
      synonyms: ['habit', 'custom', 'practice'],
      antonyms: ['change', 'variation', 'disorder'],
      topics: ['Daily life'],
      level: 'Beginner',
    ),
    VocabularyWord(
      word: 'curious',
      pronunciation: '/ˈkjʊə.ri.əs/',
      partOfSpeech: 'adjective',
      meaning: 'Eager to learn or know about something.',
      easyExplanation: 'You are curious when you want to understand more.',
      example: 'The students were curious about how plants grow.',
      synonyms: ['inquisitive', 'interested', 'questioning'],
      antonyms: ['indifferent', 'uninterested', 'incurious'],
      topics: ['Education'],
      level: 'Beginner',
    ),
    VocabularyWord(
      word: 'collaborate',
      pronunciation: '/kəˈlæb.ə.reɪt/',
      partOfSpeech: 'verb',
      meaning: 'To work together with others toward a shared goal.',
      easyExplanation: 'You collaborate by joining efforts with other people.',
      example: 'Our team will collaborate on the new project this week.',
      synonyms: ['cooperate', 'team up', 'partner'],
      antonyms: ['compete', 'oppose', 'work alone'],
      topics: ['Workplace'],
      level: 'Intermediate',
    ),
    VocabularyWord(
      word: 'itinerary',
      pronunciation: '/aɪˈtɪn.ər.ər.i/',
      partOfSpeech: 'noun',
      meaning: 'A plan or list of places to visit on a journey.',
      easyExplanation: 'A trip plan that tells you where you will go and when.',
      example: 'I added the museum to our weekend travel itinerary.',
      synonyms: ['schedule', 'route', 'travel plan'],
      antonyms: ['improvisation', 'spontaneity'],
      topics: ['Travel'],
      level: 'Intermediate',
    ),
    VocabularyWord(
      word: 'interface',
      pronunciation: '/ˈɪn.tə.feɪs/',
      partOfSpeech: 'noun',
      meaning:
          'The part of a digital product a person uses to interact with it.',
      easyExplanation:
          'The buttons, screens, and menus you use to control an app.',
      example: 'The app has a simple interface that is easy to navigate.',
      synonyms: ['dashboard', 'screen', 'user controls'],
      antonyms: ['back end', 'internal system'],
      topics: ['Technology'],
      level: 'Beginner',
    ),
    VocabularyWord(
      word: 'clarify',
      pronunciation: '/ˈklær.ɪ.faɪ/',
      partOfSpeech: 'verb',
      meaning: 'To make something easier to understand.',
      easyExplanation:
          'You clarify something by explaining it so the meaning is clear.',
      example: 'Could you clarify the meeting time in your message?',
      synonyms: ['explain', 'make clear', 'spell out'],
      antonyms: ['confuse', 'obscure', 'complicate'],
      topics: ['Communication'],
      level: 'Beginner',
    ),
  ];

  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedTopic;
  String? _selectedLevel;

  List<VocabularyWord> get _filteredVocabulary {
    return _vocabulary.where((item) {
      final matchesTopic =
          _selectedTopic == null || item.topics.contains(_selectedTopic);
      final matchesLevel =
          _selectedLevel == null || item.level == _selectedLevel;
      return matchesTopic && matchesLevel;
    }).toList();
  }

  List<VocabularyWord> get _suggestions {
    final words = _filteredVocabulary;
    if (_query.isEmpty) {
      return words.take(4).toList();
    }
    return words
        .where(
          (item) =>
              item.word.toLowerCase().startsWith(_query) ||
              item.word.toLowerCase().contains(_query),
        )
        .take(4)
        .toList();
  }

  List<VocabularyWord> get _matches {
    final words = _filteredVocabulary;
    if (_query.isEmpty) return words;
    return words
        .where(
          (item) =>
              item.word.toLowerCase().contains(_query) ||
              item.meaning.toLowerCase().contains(_query) ||
              item.example.toLowerCase().contains(_query) ||
              item.partOfSpeech.toLowerCase().contains(_query),
        )
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final suggestions = _suggestions;
    final matches = _matches;

    return SafeArea(
      child: ListView(
        key: const ValueKey('vocabulary-search-screen'),
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Vocabulary search',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton(
                key: const ValueKey('open-vocabulary-quiz'),
                tooltip: 'Start vocabulary quiz',
                onPressed: matches.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => VocabularyQuizScreen(
                              questions: matches,
                              answerPool: _vocabulary,
                              onComplete: widget.onQuizComplete,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.quiz_outlined),
              ),
              IconButton(
                key: const ValueKey('open-vocabulary-flashcards'),
                tooltip: 'Study ${matches.length} flashcards',
                onPressed: matches.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                VocabularyFlashcardsScreen(words: matches),
                          ),
                        );
                      },
                icon: const Icon(Icons.style_rounded),
              ),
              IconButton(
                key: const ValueKey('open-vocabulary-fill-blanks'),
                tooltip: 'Complete fill-in-the-blank sentences',
                onPressed: matches.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => VocabularyFillBlanksScreen(
                              words: matches,
                              answerPool: _vocabulary,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.edit_note_rounded),
              ),
              IconButton(
                key: const ValueKey('open-vocabulary-matching'),
                tooltip: 'Match synonyms and antonyms',
                onPressed: matches.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => VocabularyMatchingScreen(
                              words: matches,
                              answerPool: _vocabulary,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.compare_arrows_rounded),
              ),
              IconButton(
                key: const ValueKey('open-vocabulary-conversation'),
                tooltip: 'Practice real-life conversations',
                onPressed: matches.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => VocabularyConversationScreen(
                              words: matches
                                  .map((word) => word.word)
                                  .toList(),
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.chat_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Find a word and explore its meaning',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          TextField(
            key: const ValueKey('vocabulary-search-field'),
            controller: _searchController,
            autofocus: false,
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search words or meanings',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      key: const ValueKey('clear-vocabulary-search'),
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Choose your level',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          SizedBox(
            key: const ValueKey('vocabulary-learning-levels'),
            height: 42,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const ValueKey('level-all'),
                    label: const Text('All levels'),
                    selected: _selectedLevel == null,
                    onSelected: (_) => setState(() => _selectedLevel = null),
                  ),
                  for (final level in _levels)
                    ChoiceChip(
                      key: ValueKey('level-${level.toLowerCase()}'),
                      label: Text(level),
                      selected: _selectedLevel == level,
                      onSelected: (_) => setState(() => _selectedLevel = level),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Explore by topic',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          SizedBox(
            key: const ValueKey('vocabulary-topic-categories'),
            height: 42,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const ValueKey('topic-all'),
                    label: const Text('All topics'),
                    selected: _selectedTopic == null,
                    onSelected: (_) => setState(() => _selectedTopic = null),
                  ),
                  for (final topic in _topics)
                    ChoiceChip(
                      key: ValueKey(
                        'topic-${topic.toLowerCase().replaceAll(' ', '-')}',
                      ),
                      label: Text(topic),
                      selected: _selectedTopic == topic,
                      onSelected: (_) => setState(() => _selectedTopic = topic),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _query.isEmpty ? 'Suggested words' : 'Suggestions',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (suggestions.isEmpty)
            Text(
              'No suggestions',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final suggestion in suggestions)
                  ActionChip(
                    key: ValueKey('suggestion-${suggestion.word}'),
                    label: Text(suggestion.word),
                    onPressed: () {
                      _searchController.text = suggestion.word;
                      setState(() => _query = suggestion.word);
                    },
                  ),
              ],
            ),
          const SizedBox(height: 24),
          Text(
            _query.isEmpty ? 'All words' : 'Matching words',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (matches.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, color: colors.outline),
                    const SizedBox(height: 12),
                    Text(
                      'No words found for "$_query"',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final match in matches) ...[
              Card(
                key: ValueKey('result-${match.word}'),
                child: ListTile(
                  key: ValueKey('open-details-${match.word}'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => WordDetailsScreen(
                          word: match,
                          isBookmarked: widget.bookmarkedWords.contains(
                            match.word,
                          ),
                          onBookmarkToggle: widget.onBookmarkToggle,
                          soundEnabled: widget.soundEnabled,
                          soundVolume: widget.soundVolume,
                        ),
                      ),
                    );
                  },
                  title: Text(
                    match.word,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${match.pronunciation} · ${match.partOfSpeech}\n${match.meaning}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    key: ValueKey('bookmark-${match.word}'),
                    tooltip: widget.bookmarkedWords.contains(match.word)
                        ? 'Remove bookmark'
                        : 'Add bookmark',
                    onPressed: widget.onBookmarkToggle == null
                        ? null
                        : () => widget.onBookmarkToggle!(match),
                    icon: Icon(
                      widget.bookmarkedWords.contains(match.word)
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_add_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

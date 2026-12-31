import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';

class VocabularySearchScreen extends StatefulWidget {
  const VocabularySearchScreen({super.key});

  @override
  State<VocabularySearchScreen> createState() => _VocabularySearchScreenState();
}

class _VocabularySearchScreenState extends State<VocabularySearchScreen> {
  static const _vocabulary = [
    VocabularyWord(
      word: 'serendipity',
      pronunciation: '/ˌser.ənˈdɪp.ə.ti/',
      partOfSpeech: 'noun',
      meaning: 'The joy of finding something lovely when you are not looking.',
      example: 'Finding that little cafe by chance was pure serendipity.',
      synonyms: ['chance', 'luck', 'discovery'],
      antonyms: ['misfortune', 'design'],
    ),
    VocabularyWord(
      word: 'resilient',
      pronunciation: '/rɪˈzɪl.i.ənt/',
      partOfSpeech: 'adjective',
      meaning: 'Able to recover quickly after difficulties or change.',
      example: 'She stayed resilient and kept practicing after the setback.',
      synonyms: ['adaptable', 'strong', 'durable'],
      antonyms: ['fragile', 'weak', 'vulnerable'],
    ),
    VocabularyWord(
      word: 'eloquent',
      pronunciation: '/ˈel.ə.kwənt/',
      partOfSpeech: 'adjective',
      meaning: 'Fluent or persuasive in speaking or writing.',
      example: 'He gave an eloquent thank-you speech at dinner.',
      synonyms: ['articulate', 'expressive', 'persuasive'],
      antonyms: ['inarticulate', 'tongue-tied', 'vague'],
    ),
    VocabularyWord(
      word: 'luminous',
      pronunciation: '/ˈluː.mɪ.nəs/',
      partOfSpeech: 'adjective',
      meaning: 'Giving off light or appearing bright and clear.',
      example: 'The luminous screen was easy to read in the dark.',
      synonyms: ['radiant', 'bright', 'glowing'],
      antonyms: ['dim', 'dark', 'dull'],
    ),
    VocabularyWord(
      word: 'meticulous',
      pronunciation: '/məˈtɪk.jə.ləs/',
      partOfSpeech: 'adjective',
      meaning: 'Very careful about small details and accuracy.',
      example: 'Maya is meticulous when checking her grocery list.',
      synonyms: ['precise', 'careful', 'thorough'],
      antonyms: ['careless', 'negligent', 'sloppy'],
    ),
    VocabularyWord(
      word: 'curiosity',
      pronunciation: '/ˌkjʊə.riˈɒs.ə.ti/',
      partOfSpeech: 'noun',
      meaning: 'A strong desire to know or learn something.',
      example: 'My curiosity made me ask how the recipe worked.',
      synonyms: ['interest', 'inquisitiveness', 'wonder'],
      antonyms: ['indifference', 'apathy', 'disinterest'],
    ),
    VocabularyWord(
      word: 'tranquil',
      pronunciation: '/ˈtræŋ.kwɪl/',
      partOfSpeech: 'adjective',
      meaning: 'Free from disturbance; calm and peaceful.',
      example: 'We enjoyed a tranquil walk through the park.',
      synonyms: ['peaceful', 'serene', 'still'],
      antonyms: ['chaotic', 'agitated', 'turbulent'],
    ),
  ];

  final _searchController = TextEditingController();
  String _query = '';

  List<VocabularyWord> get _suggestions {
    if (_query.isEmpty) {
      return _vocabulary.take(4).toList();
    }
    return _vocabulary
        .where(
          (item) =>
              item.word.toLowerCase().startsWith(_query) ||
              item.word.toLowerCase().contains(_query),
        )
        .take(4)
        .toList();
  }

  List<VocabularyWord> get _matches {
    if (_query.isEmpty) return _vocabulary;
    return _vocabulary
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
          Text(
            'Vocabulary search',
            style: Theme.of(context).textTheme.headlineMedium,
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
                        builder: (_) => WordDetailsScreen(word: match),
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
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

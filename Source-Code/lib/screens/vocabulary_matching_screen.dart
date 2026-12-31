import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';

class VocabularyMatchingScreen extends StatefulWidget {
  const VocabularyMatchingScreen({
    super.key,
    required this.words,
    required this.answerPool,
  });

  final List<VocabularyWord> words;
  final List<VocabularyWord> answerPool;

  @override
  State<VocabularyMatchingScreen> createState() =>
      _VocabularyMatchingScreenState();
}

class _VocabularyMatchingScreenState extends State<VocabularyMatchingScreen> {
  bool _showSynonyms = true;
  String? _selectedWord;
  final Map<String, bool> _results = {};

  List<VocabularyWord> get _pairs {
    return widget.words
        .where(
          (word) =>
              _showSynonyms ? word.synonyms.isNotEmpty : word.antonyms.isNotEmpty,
        )
        .take(6)
        .toList();
  }

  List<String> _optionsFor(VocabularyWord word) {
    final correct = _showSynonyms ? word.synonyms.first : word.antonyms.first;
    final relationPool = widget.answerPool.expand(
      (item) => _showSynonyms ? item.synonyms : item.antonyms,
    );
    final distractors = relationPool
        .where((value) => value.toLowerCase() != correct.toLowerCase())
        .toSet()
        .take(3)
        .toList();
    final options = [correct, ...distractors];
    options.sort((a, b) => a.compareTo(b));
    return options;
  }

  bool _isCorrect(String word, String answer) {
    final pair = widget.answerPool.firstWhere(
      (item) => item.word == word,
      orElse: () => widget.words.first,
    );
    final relation = _showSynonyms ? pair.synonyms : pair.antonyms;
    return relation.any((value) => value.toLowerCase() == answer.toLowerCase());
  }

  void _selectWord(String word) {
    if (_results.containsKey(word)) return;
    setState(() => _selectedWord = word);
  }

  void _selectAnswer(String answer) {
    final word = _selectedWord;
    if (word == null) return;
    setState(() {
      _results[word] = _isCorrect(word, answer);
      _selectedWord = null;
    });
  }

  void _setMode(bool showSynonyms) {
    setState(() {
      _showSynonyms = showSynonyms;
      _selectedWord = null;
      _results.clear();
    });
  }

  void _restart() {
    setState(() {
      _selectedWord = null;
      _results.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pairs = _pairs;
    final answered = _results.length;
    final score = _results.values.where((result) => result).length;

    return Scaffold(
      key: const ValueKey('vocabulary-matching-screen'),
      appBar: AppBar(
        title: const Text('Synonym & antonym matching'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              key: const ValueKey('matching-content'),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Match each word',
                  key: const ValueKey('matching-heading'),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose a word, then choose its ${_showSynonyms ? 'synonym' : 'antonym'}.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('matching-mode-synonyms'),
                      label: const Text('Synonyms'),
                      selected: _showSynonyms,
                      onSelected: (_) => _setMode(true),
                    ),
                    ChoiceChip(
                      key: const ValueKey('matching-mode-antonyms'),
                      label: const Text('Antonyms'),
                      selected: !_showSynonyms,
                      onSelected: (_) => _setMode(false),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '$answered of ${pairs.length} matched  ·  Score $score',
                  key: const ValueKey('matching-progress'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: pairs.isEmpty ? 0 : answered / pairs.length,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 20),
                for (var index = 0; index < pairs.length; index++) ...[
                  _MatchingPair(
                    key: ValueKey('matching-pair-$index'),
                    number: index + 1,
                    word: pairs[index].word,
                    options: _optionsFor(pairs[index]),
                    selected: _selectedWord == pairs[index].word,
                    result: _results[pairs[index].word],
                    onWordSelected: () => _selectWord(pairs[index].word),
                    onAnswerSelected: _selectAnswer,
                  ),
                  if (index < pairs.length - 1) const SizedBox(height: 12),
                ],
                if (answered == pairs.length && pairs.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      'Activity complete! You matched $score of ${pairs.length} correctly.',
                      key: const ValueKey('matching-complete'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const ValueKey('matching-restart'),
                    onPressed: _restart,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Try again'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchingPair extends StatelessWidget {
  const _MatchingPair({
    super.key,
    required this.number,
    required this.word,
    required this.options,
    required this.selected,
    required this.result,
    required this.onWordSelected,
    required this.onAnswerSelected,
  });

  final int number;
  final String word;
  final List<String> options;
  final bool selected;
  final bool? result;
  final VoidCallback onWordSelected;
  final ValueChanged<String> onAnswerSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final targetColor = result == null
        ? (selected ? colors.primaryContainer : null)
        : (result! ? colors.primaryContainer : colors.errorContainer);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$number.',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: ValueKey('matching-target-$word'),
                onPressed: result == null ? onWordSelected : null,
                style: FilledButton.styleFrom(
                  backgroundColor: targetColor,
                  foregroundColor: selected
                      ? colors.onPrimaryContainer
                      : null,
                  alignment: Alignment.centerLeft,
                ),
                child: Text(word),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              key: ValueKey('matching-options-$word'),
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in options)
                  ActionChip(
                    key: ValueKey('matching-option-$option'),
                    label: Text(option),
                    onPressed: result == null && selected
                        ? () => onAnswerSelected(option)
                        : null,
                  ),
              ],
            ),
            if (result != null) ...[
              const SizedBox(height: 8),
              Text(
                result! ? 'Correct!' : 'Not quite.',
                key: ValueKey('matching-result-$word'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: result! ? colors.primary : colors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

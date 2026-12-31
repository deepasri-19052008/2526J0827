import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';

class VocabularyFillBlanksScreen extends StatefulWidget {
  const VocabularyFillBlanksScreen({
    super.key,
    required this.words,
    required this.answerPool,
  });

  final List<VocabularyWord> words;
  final List<VocabularyWord> answerPool;

  @override
  State<VocabularyFillBlanksScreen> createState() =>
      _VocabularyFillBlanksScreenState();
}

class _VocabularyFillBlanksScreenState
    extends State<VocabularyFillBlanksScreen> {
  late final List<TextEditingController> _controllers;
  late final List<bool?> _results;
  late final List<String> _wordBank;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.words.length,
      (_) => TextEditingController(),
    );
    _results = List<bool?>.filled(widget.words.length, null);
    final bank = widget.words.map((word) => word.word).toList();
    final extras = widget.answerPool
        .where((word) => !bank.contains(word.word))
        .take(2)
        .map((word) => word.word)
        .toList();
    bank.addAll(extras);
    bank.sort((a, b) => a.compareTo(b));
    _wordBank = bank;
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String _sentenceWithBlank(VocabularyWord word) {
    final pattern = RegExp(RegExp.escape(word.word), caseSensitive: false);
    return word.example.replaceFirst(pattern, '________');
  }

  void _checkAnswer(int index) {
    final answer = _controllers[index].text.trim().toLowerCase();
    final correct = widget.words[index].word.toLowerCase();
    setState(() => _results[index] = answer == correct);
  }

  void _restart() {
    setState(() {
      for (final controller in _controllers) {
        controller.clear();
      }
      for (var index = 0; index < _results.length; index++) {
        _results[index] = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final answered = _results.where((result) => result != null).length;
    final score = _results.where((result) => result == true).length;

    return Scaffold(
      key: const ValueKey('vocabulary-fill-blanks-screen'),
      appBar: AppBar(
        title: const Text('Fill in the blanks'),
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
              key: const ValueKey('fill-blanks-content'),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Complete each sentence',
                  key: const ValueKey('fill-blanks-heading'),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Use a suitable word from the word bank.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  key: const ValueKey('fill-blanks-word-bank'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final word in _wordBank)
                      Chip(
                        key: ValueKey('fill-word-$word'),
                        label: Text(word),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  '$answered of ${widget.words.length} answered  ·  Score $score',
                  key: const ValueKey('fill-blanks-progress'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: widget.words.isEmpty
                      ? 0
                      : answered / widget.words.length,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 20),
                for (var index = 0; index < widget.words.length; index++) ...[
                  _BlankQuestion(
                    key: ValueKey('fill-blank-question-$index'),
                    number: index + 1,
                    sentence: _sentenceWithBlank(widget.words[index]),
                    controller: _controllers[index],
                    result: _results[index],
                    onCheck: () => _checkAnswer(index),
                  ),
                  if (index < widget.words.length - 1)
                    const SizedBox(height: 16),
                ],
                if (answered == widget.words.length &&
                    widget.words.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const ValueKey('fill-blanks-restart'),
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

class _BlankQuestion extends StatelessWidget {
  const _BlankQuestion({
    super.key,
    required this.number,
    required this.sentence,
    required this.controller,
    required this.result,
    required this.onCheck,
  });

  final int number;
  final String sentence;
  final TextEditingController controller;
  final bool? result;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$number. $sentence',
              key: ValueKey('fill-blank-sentence-$number'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: ValueKey('fill-blank-input-$number'),
                    controller: controller,
                    enabled: result == null,
                    textInputAction: TextInputAction.done,
                    onSubmitted: result == null ? (_) => onCheck() : null,
                    decoration: const InputDecoration(
                      labelText: 'Your answer',
                      hintText: 'Type one word',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  key: ValueKey('fill-blank-check-$number'),
                  onPressed: result == null ? onCheck : null,
                  child: const Text('Check'),
                ),
              ],
            ),
            if (result != null) ...[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(
                  result!
                      ? 'Correct!'
                      : 'Not quite. The correct word is shown in the word bank.',
                  key: ValueKey('fill-blank-feedback-$number'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: result! ? colors.primary : colors.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({
    super.key,
    this.onComplete,
  });

  final void Function(int score, int total)? onComplete;

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _ChallengeWord {
  const _ChallengeWord({
    required this.word,
    required this.meaning,
  });

  final String word;
  final String meaning;
}

class _ChallengeQuestion {
  const _ChallengeQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  static const _challengeWords = [
    _ChallengeWord(
      word: 'adaptable',
      meaning: 'Able to adjust easily to new conditions.',
    ),
    _ChallengeWord(
      word: 'concise',
      meaning: 'Expressed clearly using few words.',
    ),
    _ChallengeWord(
      word: 'optimistic',
      meaning: 'Expecting good things to happen.',
    ),
  ];

  static const _questions = [
    _ChallengeQuestion(
      prompt: 'What does “adaptable” mean?',
      options: [
        'Unable to change',
        'Able to adjust easily',
        'Very difficult to notice',
      ],
      correctIndex: 1,
    ),
    _ChallengeQuestion(
      prompt: 'Choose the sentence that uses “concise” correctly.',
      options: [
        'Her concise summary used only the important details.',
        'The route became very concise after sunset.',
        'The room looked concise and wooden.',
      ],
      correctIndex: 0,
    ),
    _ChallengeQuestion(
      prompt: 'An optimistic person is most likely to...',
      options: [
        'Expect good outcomes',
        'Avoid every situation',
        'Repeat the same mistake',
      ],
      correctIndex: 0,
    ),
  ];

  int _questionIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _reportedCompletion = false;

  bool get _isComplete => _questionIndex >= _questions.length;

  void _selectAnswer(int index) {
    if (_selectedIndex != null) return;
    setState(() {
      _selectedIndex = index;
      if (index == _questions[_questionIndex].correctIndex) _score++;
    });
  }

  void _nextQuestion() {
    setState(() {
      _questionIndex++;
      _selectedIndex = null;
      if (_isComplete && !_reportedCompletion) {
        _reportedCompletion = true;
        widget.onComplete?.call(_score, _questions.length);
      }
    });
  }

  void _restart() {
    setState(() {
      _questionIndex = 0;
      _score = 0;
      _selectedIndex = null;
      _reportedCompletion = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      key: const ValueKey('daily-challenge-screen'),
      appBar: AppBar(
        title: const Text('Daily learning challenge'),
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
            child: _isComplete
                ? _buildComplete(context, colors)
                : _buildQuestion(context, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, ColorScheme colors) {
    final question = _questions[_questionIndex];
    final answered = _selectedIndex != null;
    final correct = _selectedIndex == question.correctIndex;

    return ListView(
      key: const ValueKey('daily-challenge-question-content'),
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Today’s vocabulary',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (final item in _challengeWords)
          Card(
            key: ValueKey('challenge-word-${item.word}'),
            child: ListTile(
              leading: const Icon(Icons.auto_awesome_rounded),
              title: Text(item.word),
              subtitle: Text(item.meaning),
            ),
          ),
        const SizedBox(height: 20),
        Text(
          'Question ${_questionIndex + 1} of ${_questions.length}',
          key: const ValueKey('daily-challenge-progress'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: (_questionIndex + 1) / _questions.length,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 20),
        Text(
          question.prompt,
          key: const ValueKey('daily-challenge-question'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        for (var index = 0; index < question.options.length; index++) ...[
          OutlinedButton(
            key: ValueKey('daily-challenge-option-$index'),
            onPressed: answered ? null : () => _selectAnswer(index),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(16),
              backgroundColor: answered && index == question.correctIndex
                  ? colors.primaryContainer
                  : answered && index == _selectedIndex
                  ? colors.errorContainer
                  : null,
            ),
            child: Text(question.options[index]),
          ),
          const SizedBox(height: 10),
        ],
        if (answered) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              correct ? 'Correct!' : 'Not quite.',
              key: const ValueKey('daily-challenge-feedback'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: correct ? colors.primary : colors.error,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('daily-challenge-next'),
            onPressed: _nextQuestion,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
              _questionIndex == _questions.length - 1
                  ? 'Finish challenge'
                  : 'Next question',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildComplete(BuildContext context, ColorScheme colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_rounded,
              size: 64,
              color: colors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Daily challenge complete',
              key: const ValueKey('daily-challenge-complete'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You got $_score out of ${_questions.length} correct.',
              key: const ValueKey('daily-challenge-score'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey('daily-challenge-restart'),
              onPressed: _restart,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Practice again'),
            ),
          ],
        ),
      ),
    );
  }
}

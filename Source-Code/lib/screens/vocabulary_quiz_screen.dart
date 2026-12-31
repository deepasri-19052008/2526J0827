import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';

class VocabularyQuizScreen extends StatefulWidget {
  const VocabularyQuizScreen({
    super.key,
    required this.questions,
    required this.answerPool,
    this.onComplete,
  });

  final List<VocabularyWord> questions;
  final List<VocabularyWord> answerPool;
  final void Function(int correct, int total)? onComplete;

  @override
  State<VocabularyQuizScreen> createState() => _VocabularyQuizScreenState();
}

class _VocabularyQuizScreenState extends State<VocabularyQuizScreen> {
  int _questionIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  final List<VocabularyQuizResult> _results = [];

  VocabularyWord get _question => widget.questions[_questionIndex];

  List<VocabularyWord> get _options {
    final distractors = widget.answerPool
        .where((word) => word.word != _question.word)
        .take(3);
    final options = [_question, ...distractors].toList();
    final rotation = _questionIndex % options.length;
    return [...options.skip(rotation), ...options.take(rotation)];
  }

  void _selectAnswer(VocabularyWord option) {
    if (_selectedAnswer != null) return;
    setState(() {
      _selectedAnswer = option.word;
      final isCorrect = option.word == _question.word;
      if (isCorrect) _score++;
      _results.add(
        VocabularyQuizResult(
          word: _question.word,
          selectedAnswer: option.word,
          correctAnswer: _question.word,
          correct: isCorrect,
        ),
      );
    });
  }

  void _nextQuestion() {
    if (_questionIndex == widget.questions.length - 1) {
      widget.onComplete?.call(_score, widget.questions.length);
    }
    setState(() {
      _questionIndex++;
      _selectedAnswer = null;
    });
  }

  void _restartQuiz() {
    setState(() {
      _questionIndex = 0;
      _score = 0;
      _selectedAnswer = null;
      _results.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isComplete = _questionIndex == widget.questions.length;

    return Scaffold(
      key: const ValueKey('vocabulary-quiz-screen'),
      appBar: AppBar(
        title: const Text('Vocabulary quiz'),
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
            child: isComplete
                ? _QuizComplete(
                    score: _score,
                    total: widget.questions.length,
                    results: _results,
                    onRestart: _restartQuiz,
                  )
                : _buildQuestion(context, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, ColorScheme colors) {
    final question = _question;
    final options = _options;
    final answered = _selectedAnswer != null;
    final isCorrect = _selectedAnswer == question.word;

    return ListView(
      key: const ValueKey('quiz-question-content'),
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Question ${_questionIndex + 1} of ${widget.questions.length}  ·  Score $_score',
          key: const ValueKey('quiz-progress'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: (_questionIndex + 1) / widget.questions.length,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 24),
        Text(
          'What does “${question.word}” mean?',
          key: const ValueKey('quiz-question'),
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose the best answer.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        for (var index = 0; index < options.length; index++) ...[
          _QuizOption(
            key: ValueKey('quiz-option-$index'),
            text: options[index].meaning,
            selected: _selectedAnswer == options[index].word,
            correct: options[index].word == question.word,
            answered: answered,
            onPressed: answered ? null : () => _selectAnswer(options[index]),
          ),
          if (index < options.length - 1) const SizedBox(height: 10),
        ],
        if (answered) ...[
          const SizedBox(height: 18),
          Semantics(
            liveRegion: true,
            child: Text(
              isCorrect
                  ? 'Correct! ${question.easyExplanation}'
                  : 'Not quite. The correct answer is: ${question.meaning}',
              key: const ValueKey('quiz-feedback'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isCorrect ? colors.primary : colors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('quiz-next'),
            onPressed: _nextQuestion,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
              _questionIndex == widget.questions.length - 1
                  ? 'See results'
                  : 'Next question',
            ),
          ),
        ],
      ],
    );
  }
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    super.key,
    required this.text,
    required this.selected,
    required this.correct,
    required this.answered,
    required this.onPressed,
  });

  final String text;
  final bool selected;
  final bool correct;
  final bool answered;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = answered && correct
        ? colors.primaryContainer
        : answered && selected
        ? colors.errorContainer
        : null;
    final foreground = answered && selected && !correct
        ? colors.onErrorContainer
        : null;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(16),
        backgroundColor: background,
        foregroundColor: foreground,
      ),
      child: Row(
        children: [
          Expanded(child: Text(text)),
          if (answered && correct)
            const Icon(
              Icons.check_circle_rounded,
              key: ValueKey('quiz-correct'),
            ),
          if (answered && selected && !correct)
            const Icon(Icons.cancel_rounded, key: ValueKey('quiz-incorrect')),
        ],
      ),
    );
  }
}

class VocabularyQuizResult {
  const VocabularyQuizResult({
    required this.word,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.correct,
  });

  final String word;
  final String selectedAnswer;
  final String correctAnswer;
  final bool correct;
}

class _QuizComplete extends StatelessWidget {
  const _QuizComplete({
    required this.score,
    required this.total,
    required this.results,
    required this.onRestart,
  });

  final int score;
  final int total;
  final List<VocabularyQuizResult> results;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final incorrect =
        results.where((result) => !result.correct).toList();
    final percentage = total == 0 ? 0 : (score * 100 / total).round();
    final suggestion = percentage == 100
        ? 'Excellent work. Review the words once more and try a higher difficulty level.'
        : percentage >= 70
        ? 'Good progress. Review the missed words, then retake the quiz to reinforce them.'
        : 'Review the word meanings and examples, practice with flashcards, then try again.';

    return ListView(
      key: const ValueKey('quiz-results-screen'),
      padding: const EdgeInsets.all(24),
      children: [
        const Center(
          child: Icon(
            Icons.emoji_events_rounded,
            size: 56,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Quiz complete',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'You got $score out of $total correct.',
          key: const ValueKey('quiz-results'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        Wrap(
          key: const ValueKey('quiz-results-summary'),
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            _ResultStat(
              key: const ValueKey('quiz-correct-total'),
              label: 'Correct',
              value: '$score',
              color: colors.primaryContainer,
              foreground: colors.onPrimaryContainer,
            ),
            _ResultStat(
              key: const ValueKey('quiz-incorrect-total'),
              label: 'Incorrect',
              value: '${total - score}',
              color: colors.errorContainer,
              foreground: colors.onErrorContainer,
            ),
            _ResultStat(
              key: const ValueKey('quiz-score-percentage'),
              label: 'Score',
              value: '$percentage%',
              color: colors.secondaryContainer,
              foreground: colors.onSecondaryContainer,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          key: const ValueKey('quiz-improvement-suggestion'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Improvement suggestion',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(suggestion),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('quiz-restart'),
          onPressed: onRestart,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Try again'),
        ),
        const SizedBox(height: 20),
        Text(
          'Answer review',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        for (var index = 0; index < results.length; index++) ...[
          Card(
            key: ValueKey('quiz-result-review-$index'),
            child: ListTile(
              leading: Icon(
                results[index].correct
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: results[index].correct
                    ? colors.primary
                    : colors.error,
              ),
              title: Text(results[index].word),
              subtitle: Text(
                results[index].correct
                    ? 'Correct'
                    : 'Your answer: ${results[index].selectedAnswer}\n'
                        'Correct answer: ${results[index].correctAnswer}',
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (incorrect.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Words to review:',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            key: const ValueKey('quiz-words-to-review'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final result in incorrect)
                Chip(
                  label: Text(result.word),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.foreground,
  });

  final String label;
  final String value;
  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

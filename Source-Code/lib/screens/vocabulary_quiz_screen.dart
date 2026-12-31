import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';

class VocabularyQuizScreen extends StatefulWidget {
  const VocabularyQuizScreen({
    super.key,
    required this.questions,
    required this.answerPool,
  });

  final List<VocabularyWord> questions;
  final List<VocabularyWord> answerPool;

  @override
  State<VocabularyQuizScreen> createState() => _VocabularyQuizScreenState();
}

class _VocabularyQuizScreenState extends State<VocabularyQuizScreen> {
  int _questionIndex = 0;
  int _score = 0;
  String? _selectedAnswer;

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
      if (option.word == _question.word) _score++;
    });
  }

  void _nextQuestion() {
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

class _QuizComplete extends StatelessWidget {
  const _QuizComplete({
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events_rounded, size: 56),
          const SizedBox(height: 16),
          Text(
            'Quiz complete',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'You got $score out of $total correct.',
            key: const ValueKey('quiz-results'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey('quiz-restart'),
            onPressed: onRestart,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

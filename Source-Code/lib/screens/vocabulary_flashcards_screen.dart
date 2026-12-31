import 'dart:math' show pi;

import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';

class VocabularyFlashcardsScreen extends StatefulWidget {
  const VocabularyFlashcardsScreen({super.key, required this.words});

  final List<VocabularyWord> words;

  @override
  State<VocabularyFlashcardsScreen> createState() =>
      _VocabularyFlashcardsScreenState();
}

class _VocabularyFlashcardsScreenState extends State<VocabularyFlashcardsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<double> _flipAnimation = CurvedAnimation(
    parent: _flipController,
    curve: Curves.easeInOut,
  );
  int _currentIndex = 0;

  VocabularyWord get _currentWord => widget.words[_currentIndex];

  void _flip() {
    if (_flipController.isAnimating) return;
    if (_flipController.isCompleted) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
  }

  void _showCard(int index) {
    _flipController.reset();
    setState(() => _currentIndex = index);
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final word = _currentWord;

    return Scaffold(
      key: const ValueKey('vocabulary-flashcards-screen'),
      appBar: AppBar(
        title: const Text('Vocabulary flashcards'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'Card ${_currentIndex + 1} of ${widget.words.length}',
                        key: const ValueKey('flashcard-counter'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: (_currentIndex + 1) / widget.words.length,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: AspectRatio(
                          aspectRatio: 1.12,
                          child: AnimatedBuilder(
                            animation: _flipAnimation,
                            builder: (context, child) {
                              final angle = _flipAnimation.value * pi;
                              final showFront = angle <= pi / 2;
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateY(
                                    showFront ? angle : angle - pi,
                                  ),
                                child: Card(
                                  key: const ValueKey('flashcard-card'),
                                  color: showFront
                                      ? colors.primaryContainer
                                      : colors.secondaryContainer,
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: _flip,
                                    child: Padding(
                                      padding: const EdgeInsets.all(18),
                                      child: Center(
                                        child: showFront
                                            ? _FlashcardFace(
                                                key: const ValueKey(
                                                  'flashcard-word',
                                                ),
                                                label: 'WORD',
                                                title: word.word,
                                                subtitle:
                                                    '${word.pronunciation}  ·  ${word.partOfSpeech}',
                                                icon: Icons.style_rounded,
                                              )
                                            : _FlashcardFace(
                                                key: const ValueKey(
                                                  'flashcard-meaning',
                                                ),
                                                label: 'MEANING',
                                                title: word.meaning,
                                                subtitle: word.easyExplanation,
                                                icon:
                                                    Icons.lightbulb_outline_rounded,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tap the card or flip button to reveal the answer.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        key: const ValueKey('flashcard-previous'),
                        tooltip: 'Previous card',
                        onPressed: _currentIndex == 0
                            ? null
                            : () => _showCard(_currentIndex - 1),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        key: const ValueKey('flashcard-flip-button'),
                        onPressed: _flip,
                        icon: const Icon(Icons.flip_rounded),
                        label: const Text('Flip card'),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        key: const ValueKey('flashcard-next'),
                        tooltip: 'Next card',
                        onPressed: _currentIndex == widget.words.length - 1
                            ? null
                            : () => _showCard(_currentIndex + 1),
                        icon: const Icon(Icons.arrow_forward_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashcardFace extends StatelessWidget {
  const _FlashcardFace({
    super.key,
    required this.label,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String label;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 8),
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}

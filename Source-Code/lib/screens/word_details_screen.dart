import 'package:material_ui/material_ui.dart';

class VocabularyWord {
  const VocabularyWord({
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.meaning,
    required this.example,
    required this.synonyms,
    required this.antonyms,
  });

  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final String meaning;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;
}

class WordDetailsScreen extends StatelessWidget {
  const WordDetailsScreen({super.key, required this.word});

  final VocabularyWord word;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word details'),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: ListView(
          key: const ValueKey('word-details-screen'),
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.word,
                      key: const ValueKey('word-details-name'),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${word.pronunciation}  ·  ${word.partOfSpeech}',
                      key: const ValueKey('word-details-pronunciation'),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _DetailsSection(
              title: 'Meaning',
              icon: Icons.menu_book_rounded,
              child: Text(
                word.meaning,
                key: const ValueKey('word-details-meaning'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            _DetailsSection(
              title: 'Everyday example',
              icon: Icons.chat_bubble_outline_rounded,
              child: Text(
                '“${word.example}”',
                key: const ValueKey('word-details-example'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            _DetailsSection(
              title: 'Part of speech',
              icon: Icons.category_outlined,
              child: Text(
                word.partOfSpeech,
                key: const ValueKey('word-details-part-of-speech'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            _DetailsSection(
              title: 'Synonyms',
              icon: Icons.add_circle_outline_rounded,
              child: Wrap(
                key: const ValueKey('word-details-synonyms'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final synonym in word.synonyms)
                    Chip(label: Text(synonym)),
                ],
              ),
            ),
            _DetailsSection(
              title: 'Antonyms',
              icon: Icons.remove_circle_outline_rounded,
              child: Wrap(
                key: const ValueKey('word-details-antonyms'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final antonym in word.antonyms)
                    Chip(label: Text(antonym)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsSection extends StatelessWidget {
  const _DetailsSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

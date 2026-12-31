import 'package:material_ui/material_ui.dart';

import 'word_details_screen.dart';

class LearningHistoryScreen extends StatefulWidget {
  const LearningHistoryScreen({
    super.key,
    required this.learnedWords,
    required this.savedWords,
    required this.completedActivities,
    this.soundEnabled = true,
    this.soundVolume = 1,
  });

  final List<String> learnedWords;
  final List<VocabularyWord> savedWords;
  final List<LearningActivity> completedActivities;
  final bool soundEnabled;
  final double soundVolume;

  @override
  State<LearningHistoryScreen> createState() =>
      _LearningHistoryScreenState();
}

class LearningActivity {
  const LearningActivity({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

class _LearningHistoryScreenState extends State<LearningHistoryScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final query = _query.toLowerCase();
    final learnedWords = widget.learnedWords
        .where((word) => word.toLowerCase().contains(query))
        .toList();
    final savedWords = widget.savedWords
        .where(
          (word) =>
              word.word.toLowerCase().contains(query) ||
              word.meaning.toLowerCase().contains(query),
        )
        .toList();
    final activities = widget.completedActivities
        .where(
          (activity) =>
              activity.title.toLowerCase().contains(query) ||
              activity.detail.toLowerCase().contains(query),
        )
        .toList();
    final isEmpty =
        learnedWords.isEmpty && savedWords.isEmpty && activities.isEmpty;

    return Scaffold(
      key: const ValueKey('learning-history-screen'),
      appBar: AppBar(
        title: const Text('Learning history'),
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
              key: const ValueKey('learning-history-content'),
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Revisit what you studied',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Review learned words and completed activities.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const ValueKey('learning-history-search'),
                  controller: _searchController,
                  onChanged: (value) =>
                      setState(() => _query = value.trim()),
                  decoration: const InputDecoration(
                    hintText: 'Search history',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                if (isEmpty)
                  Card(
                    key: const ValueKey('learning-history-empty'),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _query.isEmpty
                            ? 'No learning history yet'
                            : 'No history matches "$_query"',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else ...[
                  if (learnedWords.isNotEmpty) ...[
                    Text(
                      'Studied words',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final word in learnedWords)
                      Card(
                        key: ValueKey('history-learned-$word'),
                        child: ListTile(
                          leading: const Icon(Icons.menu_book_rounded),
                          title: Text(word),
                          subtitle: const Text('Daily word · Learned'),
                          trailing: const Icon(Icons.check_circle_rounded),
                        ),
                      ),
                    const SizedBox(height: 16),
                  ],
                  if (savedWords.isNotEmpty) ...[
                    Text(
                      'Saved words',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final word in savedWords)
                      Card(
                        key: ValueKey('history-saved-${word.word}'),
                        child: ListTile(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WordDetailsScreen(
                                  word: word,
                                  isBookmarked: true,
                                  soundEnabled: widget.soundEnabled,
                                  soundVolume: widget.soundVolume,
                                ),
                              ),
                            );
                          },
                          leading: const Icon(Icons.bookmark_rounded),
                          title: Text(word.word),
                          subtitle: Text(word.meaning),
                          trailing: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                    const SizedBox(height: 16),
                  ],
                  if (activities.isNotEmpty) ...[
                    Text(
                      'Completed activities',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (var index = 0;
                        index < activities.length;
                        index++)
                      Card(
                        key: ValueKey('history-activity-$index'),
                        child: ListTile(
                          leading: const Icon(Icons.task_alt_rounded),
                          title: Text(activities[index].title),
                          subtitle: Text(activities[index].detail),
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

class VocabularyConversationScreen extends StatefulWidget {
  const VocabularyConversationScreen({
    super.key,
    required this.words,
  });

  final List<String> words;

  @override
  State<VocabularyConversationScreen> createState() =>
      _VocabularyConversationScreenState();
}

class _ConversationScenario {
  const _ConversationScenario({
    required this.targetWord,
    required this.situation,
    required this.speaker,
    required this.prompt,
    required this.options,
    required this.correctOption,
    required this.explanation,
  });

  final String targetWord;
  final String situation;
  final String speaker;
  final String prompt;
  final List<String> options;
  final int correctOption;
  final String explanation;
}

class _VocabularyConversationScreenState
    extends State<VocabularyConversationScreen> {
  static const _allScenarios = [
    _ConversationScenario(
      targetWord: 'serendipity',
      situation: 'You stop for coffee and discover a wonderful cafe by accident.',
      speaker: 'Friend',
      prompt: 'How did you find this place?',
      options: [
        'It was pure serendipity.',
        'It was a complete routine.',
        'I felt very curious.',
      ],
      correctOption: 0,
      explanation:
          '“Serendipity” is natural when a pleasant discovery happens by chance.',
    ),
    _ConversationScenario(
      targetWord: 'resilient',
      situation: 'A teammate struggles after a project setback.',
      speaker: 'Manager',
      prompt: 'The proposal was rejected. How should we respond?',
      options: [
        'We should stay fragile and stop.',
        'We should be resilient and revise it.',
        'We should remain chaotic.',
      ],
      correctOption: 1,
      explanation:
          '“Resilient” describes recovering and continuing after difficulty.',
    ),
    _ConversationScenario(
      targetWord: 'eloquent',
      situation: 'You hear a clear, persuasive speech at a school event.',
      speaker: 'Student',
      prompt: 'What did you think of Maya’s speech?',
      options: [
        'It was vague and tongue-tied.',
        'It was eloquent and persuasive.',
        'It was very fragile.',
      ],
      correctOption: 1,
      explanation:
          '“Eloquent” is suitable for speech that is fluent and persuasive.',
    ),
    _ConversationScenario(
      targetWord: 'luminous',
      situation: 'A presenter wants the screen easy to read in a dark room.',
      speaker: 'Presenter',
      prompt: 'Can you adjust the display for us?',
      options: [
        'Please make it dim.',
        'Please keep the screen chaotic.',
        'Please make the display luminous.',
      ],
      correctOption: 2,
      explanation:
          '“Luminous” describes something bright or easy to see.',
    ),
    _ConversationScenario(
      targetWord: 'meticulous',
      situation: 'You are checking an important list before a trip.',
      speaker: 'Travel partner',
      prompt: 'Do you need help checking the passports?',
      options: [
        'Yes, please be meticulous with every detail.',
        'Yes, please be careless.',
        'Yes, please be spontaneous.',
      ],
      correctOption: 0,
      explanation:
          '“Meticulous” fits careful, exact attention to small details.',
    ),
    _ConversationScenario(
      targetWord: 'curiosity',
      situation: 'A student wants to understand how a science experiment works.',
      speaker: 'Teacher',
      prompt: 'Why are you asking so many questions?',
      options: [
        'My curiosity wants to understand it.',
        'My indifference wants to understand it.',
        'My itinerary wants to understand it.',
      ],
      correctOption: 0,
      explanation:
          '“Curiosity” expresses a strong desire to learn or know.',
    ),
    _ConversationScenario(
      targetWord: 'tranquil',
      situation: 'A friend wants to relax in a quiet park.',
      speaker: 'Friend',
      prompt: 'What kind of place would you prefer?',
      options: [
        'A chaotic shopping street.',
        'A tranquil garden.',
        'A turbulent station.',
      ],
      correctOption: 1,
      explanation:
          '“Tranquil” is natural for a calm, peaceful place.',
    ),
    _ConversationScenario(
      targetWord: 'routine',
      situation: 'You tell a colleague how you prepare for work.',
      speaker: 'Colleague',
      prompt: 'What do you do each morning?',
      options: [
        'I follow the same routine.',
        'I make everything disordered.',
        'I improvise the whole system.',
      ],
      correctOption: 0,
      explanation:
          '“Routine” describes actions you regularly repeat.',
    ),
    _ConversationScenario(
      targetWord: 'curious',
      situation: 'Your child asks how plants grow.',
      speaker: 'Parent',
      prompt: 'Why do you keep reading about seeds?',
      options: [
        'I am indifferent.',
        'I am curious.',
        'I am meticulous.',
      ],
      correctOption: 1,
      explanation:
          '“Curious” means eager to learn or know about something.',
    ),
    _ConversationScenario(
      targetWord: 'collaborate',
      situation: 'Two departments need to finish one project.',
      speaker: 'Team lead',
      prompt: 'How will we finish this shared project?',
      options: [
        'We will compete separately.',
        'We will collaborate.',
        'We will work alone.',
      ],
      correctOption: 1,
      explanation:
          '“Collaborate” is suitable when people work together toward a goal.',
    ),
    _ConversationScenario(
      targetWord: 'itinerary',
      situation: 'You are organizing a family trip.',
      speaker: 'Family member',
      prompt: 'Where will we go on the first day?',
      options: [
        'Please check the itinerary.',
        'Please check the back end.',
        'Please check the indifference.',
      ],
      correctOption: 0,
      explanation:
          'An “itinerary” is the planned route or schedule for a journey.',
    ),
    _ConversationScenario(
      targetWord: 'interface',
      situation: 'You explain a new app to a first-time user.',
      speaker: 'New user',
      prompt: 'Where can I find the settings?',
      options: [
        'Use the app interface.',
        'Use the internal system.',
        'Use the airport itinerary.',
      ],
      correctOption: 0,
      explanation:
          'The “interface” is the visible part used to interact with an app.',
    ),
    _ConversationScenario(
      targetWord: 'clarify',
      situation: 'A meeting time was written unclearly.',
      speaker: 'Coworker',
      prompt: 'I am not sure when the meeting starts.',
      options: [
        'Could you clarify the time?',
        'Could you obscure the time?',
        'Could you complicate the time?',
      ],
      correctOption: 0,
      explanation:
          '“Clarify” means making information easier to understand.',
    ),
  ];

  int _scenarioIndex = 0;
  int _score = 0;
  int? _selectedOption;

  late final List<_ConversationScenario> _scenarios =
      _allScenarios
          .where(
            (scenario) => widget.words
                .map((word) => word.toLowerCase())
                .contains(scenario.targetWord),
          )
          .toList();

  _ConversationScenario get _scenario => _scenarios[_scenarioIndex];

  void _selectOption(int index) {
    if (_selectedOption != null) return;
    setState(() {
      _selectedOption = index;
      if (index == _scenario.correctOption) _score++;
    });
  }

  void _next() {
    setState(() {
      _scenarioIndex++;
      _selectedOption = null;
    });
  }

  void _restart() {
    setState(() {
      _scenarioIndex = 0;
      _score = 0;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isComplete =
        _scenarios.isEmpty || _scenarioIndex >= _scenarios.length;

    return Scaffold(
      key: const ValueKey('vocabulary-conversation-screen'),
      appBar: AppBar(
        title: const Text('Real-life conversation'),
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
                ? _buildComplete(context, colors)
                : _buildScenario(context, colors),
          ),
        ),
      ),
    );
  }

  Widget _buildScenario(BuildContext context, ColorScheme colors) {
    final scenario = _scenario;
    final answered = _selectedOption != null;
    final isCorrect = _selectedOption == scenario.correctOption;

    return ListView(
      key: const ValueKey('conversation-scenario-content'),
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Situation ${_scenarioIndex + 1} of ${_scenarios.length}',
          key: const ValueKey('conversation-progress'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: (_scenarioIndex + 1) / _scenarios.length,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 20),
        Card(
          key: const ValueKey('conversation-situation'),
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EVERYDAY SITUATION',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  scenario.situation,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${scenario.speaker}: "${scenario.prompt}"',
          key: const ValueKey('conversation-speaker'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose the response that uses ${scenario.targetWord} naturally.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        for (var index = 0; index < scenario.options.length; index++) ...[
          OutlinedButton(
            key: ValueKey('conversation-option-$index'),
            onPressed: answered ? null : () => _selectOption(index),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(16),
              backgroundColor: answered && index == scenario.correctOption
                  ? colors.primaryContainer
                  : answered && index == _selectedOption
                  ? colors.errorContainer
                  : null,
            ),
            child: Row(
              children: [
                Expanded(child: Text(scenario.options[index])),
                if (answered && index == scenario.correctOption)
                  const Icon(Icons.check_circle_rounded),
                if (answered && index == _selectedOption && !isCorrect)
                  const Icon(Icons.cancel_rounded),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (answered) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              isCorrect
                  ? 'Correct! ${scenario.explanation}'
                  : 'Not quite. ${scenario.explanation}',
              key: const ValueKey('conversation-feedback'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isCorrect ? colors.primary : colors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('conversation-next'),
            onPressed: _next,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
              _scenarioIndex == _scenarios.length - 1
                  ? 'See results'
                  : 'Next situation',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildComplete(BuildContext context, ColorScheme colors) {
    if (_scenarios.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'No conversation situations available',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_rounded,
              size: 64,
              color: colors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Conversation practice complete',
              key: const ValueKey('conversation-complete'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'You chose $_score of ${_scenarios.length} naturally.',
              key: const ValueKey('conversation-score'),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const ValueKey('conversation-restart'),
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

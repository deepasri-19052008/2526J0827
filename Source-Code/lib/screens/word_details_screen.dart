import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VocabularyWord {
  const VocabularyWord({
    required this.word,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.meaning,
    required this.easyExplanation,
    required this.example,
    required this.synonyms,
    required this.antonyms,
    required this.topics,
    required this.level,
  });

  final String word;
  final String pronunciation;
  final String partOfSpeech;
  final String meaning;
  final String easyExplanation;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> topics;
  final String level;
}

class WordDetailsScreen extends StatefulWidget {
  const WordDetailsScreen({
    super.key,
    required this.word,
    this.isBookmarked = false,
    this.onBookmarkToggle,
    this.soundEnabled = true,
    this.soundVolume = 1,
  });

  final VocabularyWord word;
  final bool isBookmarked;
  final ValueChanged<VocabularyWord>? onBookmarkToggle;
  final bool soundEnabled;
  final double soundVolume;

  @override
  State<WordDetailsScreen> createState() => _WordDetailsScreenState();
}

class _WordDetailsScreenState extends State<WordDetailsScreen> {
  final _tts = FlutterTts();
  bool _isSpeaking = false;
  bool _isPaused = false;
  late bool _isBookmarked = widget.isBookmarked;

  void _toggleBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
    widget.onBookmarkToggle?.call(widget.word);
  }

  @override
  void initState() {
    super.initState();
    _tts.setStartHandler(() {
      if (!mounted) return;
      setState(() {
        _isSpeaking = true;
        _isPaused = false;
      });
    });
    _tts.setCompletionHandler(() {
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
        _isPaused = false;
      });
    });
    _tts.setPauseHandler(() {
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
        _isPaused = true;
      });
    });
    _tts.setContinueHandler(() {
      if (!mounted) return;
      setState(() {
        _isSpeaking = true;
        _isPaused = false;
      });
    });
    _tts.setCancelHandler(() {
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
        _isPaused = false;
      });
    });
    _tts.setErrorHandler((error) => _showSpeechError(error.toString()));
  }

  Future<void> _playPronunciation() async {
    if (_isSpeaking) return;
    if (!widget.soundEnabled) {
      _showSpeechError('Pronunciation audio is turned off in Settings.');
      return;
    }
    setState(() {
      _isSpeaking = true;
      _isPaused = false;
    });
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(widget.soundVolume.clamp(0, 1));
      await _tts.speak(widget.word.word);
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
        _isPaused = false;
      });
      _showSpeechError(error.message ?? 'Could not play pronunciation.');
    }
  }

  Future<void> _pausePronunciation() async {
    if (!_isSpeaking) return;
    try {
      await _tts.pause();
      if (!mounted) return;
      setState(() {
        _isSpeaking = false;
        _isPaused = true;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showSpeechError(error.message ?? 'Could not pause pronunciation.');
    }
  }

  void _showSpeechError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Pronunciation audio: $message')));
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    super.dispose();
  }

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
                      widget.word.word,
                      key: const ValueKey('word-details-name'),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.word.pronunciation}  ·  ${widget.word.partOfSpeech}',
                      key: const ValueKey('word-details-pronunciation'),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          key: const ValueKey('toggle-word-bookmark'),
                          onPressed: widget.onBookmarkToggle == null
                              ? null
                              : _toggleBookmark,
                          icon: Icon(
                            _isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_add_outlined,
                          ),
                          label: Text(
                            _isBookmarked ? 'Bookmarked' : 'Save word',
                          ),
                        ),
                        FilledButton.tonalIcon(
                          key: const ValueKey('play-pronunciation'),
                          onPressed: _isSpeaking ? null : _playPronunciation,
                          icon: Icon(
                            _isPaused
                                ? Icons.replay_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            _isPaused ? 'Play again' : 'Play pronunciation',
                          ),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey('pause-pronunciation'),
                          onPressed: _isSpeaking ? _pausePronunciation : null,
                          icon: const Icon(Icons.pause_rounded),
                          label: const Text('Pause'),
                        ),
                      ],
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
                widget.word.meaning,
                key: const ValueKey('word-details-meaning'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            _DetailsSection(
              title: 'Easy explanation',
              icon: Icons.lightbulb_outline_rounded,
              child: Text(
                widget.word.easyExplanation,
                key: const ValueKey('word-details-easy-explanation'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            _DetailsSection(
              title: 'Everyday example',
              icon: Icons.chat_bubble_outline_rounded,
              child: Text(
                '“${widget.word.example}”',
                key: const ValueKey('word-details-example'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            _DetailsSection(
              title: 'Part of speech',
              icon: Icons.category_outlined,
              child: Text(
                widget.word.partOfSpeech,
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
                  for (final synonym in widget.word.synonyms)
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
                  for (final antonym in widget.word.antonyms)
                    Chip(label: Text(antonym)),
                ],
              ),
            ),
            _DetailsSection(
              title: 'Topic categories',
              icon: Icons.local_offer_outlined,
              child: Wrap(
                key: const ValueKey('word-details-topics'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final topic in widget.word.topics)
                    Chip(label: Text(topic)),
                ],
              ),
            ),
            _DetailsSection(
              title: 'Learning level',
              icon: Icons.signal_cellular_alt_rounded,
              child: Chip(
                key: const ValueKey('word-details-level'),
                label: Text(widget.word.level),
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

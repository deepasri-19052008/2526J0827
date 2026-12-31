import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_gate.dart';
import 'services/auth_repository.dart';
import 'theme/app_theme.dart';

class WordivaApp extends StatefulWidget {
  const WordivaApp({super.key, this.authRepository, this.firebaseErrorCode});

  final AuthRepository? authRepository;
  final String? firebaseErrorCode;

  @override
  State<WordivaApp> createState() => _WordivaAppState();
}

class _WordivaAppState extends State<WordivaApp> {
  static const _themeModeKey = 'wordiva_theme_mode';
  static const _notificationsKey = 'wordiva_notifications_enabled';
  static const _soundKey = 'wordiva_sound_enabled';
  static const _soundVolumeKey = 'wordiva_sound_volume';

  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  double _soundVolume = 1;
  String? _settingsError;

  @override
  void initState() {
    super.initState();
    unawaited(_loadPreferences());
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final mode = preferences.getString(_themeModeKey);
      if (!mounted) return;
      setState(() {
        _themeMode = switch (mode) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
        _notificationsEnabled =
            preferences.getBool(_notificationsKey) ?? true;
        _soundEnabled = preferences.getBool(_soundKey) ?? true;
        _soundVolume = preferences.getDouble(_soundVolumeKey) ?? 1;
      });
    } on Exception catch (error) {
      _showSettingsError('Could not load preferences: $error');
    }
  }

  Future<void> _savePreference(
    Future<bool> Function(SharedPreferences preferences) save,
  ) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!await save(preferences)) {
        _showSettingsError('Could not save preference: storage declined the update.');
        return;
      }
      if (mounted) setState(() => _settingsError = null);
    } on Exception catch (error) {
      _showSettingsError('Could not save preference: $error');
    }
  }

  void _showSettingsError(String message) {
    if (!mounted) return;
    setState(() => _settingsError = message);
    _messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _setThemeMode(ThemeMode mode) {
    unawaited(
      _savePreference(
        (preferences) => preferences.setString(
          _themeModeKey,
          switch (mode) {
            ThemeMode.light => 'light',
            ThemeMode.dark => 'dark',
            ThemeMode.system => 'system',
          },
        ),
      ),
    );
    setState(() => _themeMode = mode);
  }

  void _setNotificationsEnabled(bool enabled) {
    unawaited(
      _savePreference(
        (preferences) =>
            preferences.setBool(_notificationsKey, enabled),
      ),
    );
    setState(() => _notificationsEnabled = enabled);
  }

  void _setSoundEnabled(bool enabled) {
    unawaited(
      _savePreference(
        (preferences) => preferences.setBool(_soundKey, enabled),
      ),
    );
    setState(() => _soundEnabled = enabled);
  }

  void _setSoundVolume(double volume) {
    unawaited(
      _savePreference(
        (preferences) =>
            preferences.setDouble(_soundVolumeKey, volume),
      ),
    );
    setState(() => _soundVolume = volume);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wordiva',
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: widget.authRepository == null
          ? FirebaseSetupScreen(errorCode: widget.firebaseErrorCode)
          : AuthGate(
              authRepository: widget.authRepository!,
              themeMode: _themeMode,
              notificationsEnabled: _notificationsEnabled,
              soundEnabled: _soundEnabled,
              soundVolume: _soundVolume,
              settingsError: _settingsError,
              onThemeModeChanged: _setThemeMode,
              onNotificationsChanged: _setNotificationsEnabled,
              onSoundChanged: _setSoundEnabled,
              onSoundVolumeChanged: _setSoundVolume,
            ),
    );
  }
}

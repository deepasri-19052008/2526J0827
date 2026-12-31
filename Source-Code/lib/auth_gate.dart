import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/wordiva_logo.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.authRepository,
    required this.themeMode,
    required this.notificationsEnabled,
    required this.soundEnabled,
    required this.soundVolume,
    required this.settingsError,
    required this.onThemeModeChanged,
    required this.onNotificationsChanged,
    required this.onSoundChanged,
    required this.onSoundVolumeChanged,
  });

  final AuthRepository authRepository;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final double soundVolume;
  final String? settingsError;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<double> onSoundVolumeChanged;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<AuthUser?>? _subscription;
  AuthUser? _user;
  Object? _streamError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _listenForAuthChanges();
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authRepository != widget.authRepository) {
      _subscription?.cancel();
      _user = null;
      _isLoading = true;
      _streamError = null;
      _listenForAuthChanges();
    }
  }

  void _listenForAuthChanges() {
    _subscription = widget.authRepository.authStateChanges.listen(
      (user) {
        if (!mounted) return;
        final wasSignedIn = _user != null;
        setState(() {
          _user = user;
          _isLoading = false;
          _streamError = null;
        });
        if (user != null && !wasSignedIn) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(
              context,
              rootNavigator: true,
            ).popUntil((route) => route.isFirst);
          });
        }
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _streamError = error;
          _isLoading = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const _SessionLoadingScreen();
    if (_streamError != null) return const _AuthStateErrorScreen();

    final user = _user;
    if (user != null) {
      return WordivaHomeScreen(
        authRepository: widget.authRepository,
        user: user,
        themeMode: widget.themeMode,
        notificationsEnabled: widget.notificationsEnabled,
        soundEnabled: widget.soundEnabled,
        soundVolume: widget.soundVolume,
        settingsError: widget.settingsError,
        onThemeModeChanged: widget.onThemeModeChanged,
        onNotificationsChanged: widget.onNotificationsChanged,
        onSoundChanged: widget.onSoundChanged,
        onSoundVolumeChanged: widget.onSoundVolumeChanged,
      );
    }

    return LoginScreen(authRepository: widget.authRepository);
  }
}

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const WordivaLogo(size: 64),
            const SizedBox(height: AppSpacing.lg),
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthStateErrorScreen extends StatelessWidget {
  const _AuthStateErrorScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 48),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Could not restore your sign-in session.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Check your device storage and restart Wordiva.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/wordiva_logo.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<AuthUser?>? _subscription;
  AuthUser? _user;
  Object? _streamError;
  bool _isLoading = true;
  bool _showOnboarding = false;
  bool _introComplete = false;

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
      _introComplete = false;
      _showOnboarding = false;
      _listenForAuthChanges();
    }
  }

  void _listenForAuthChanges() {
    _subscription = widget.authRepository.authStateChanges.listen(
      (user) {
        if (!mounted) return;
        setState(() {
          if (_isLoading && user == null) {
            _introComplete = false;
          } else if (_user != null && user == null) {
            _introComplete = true;
            _showOnboarding = false;
          } else if (user != null) {
            _introComplete = true;
          }
          _user = user;
          _isLoading = false;
          _streamError = null;
        });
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

  void _finishSplash() {
    setState(() => _showOnboarding = true);
  }

  void _finishOnboarding() {
    setState(() {
      _introComplete = true;
      _showOnboarding = false;
    });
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
      );
    }

    if (_introComplete) {
      return LoginScreen(authRepository: widget.authRepository);
    }
    if (_showOnboarding) {
      return OnboardingScreen(onComplete: _finishOnboarding);
    }
    return SplashScreen(onFinished: _finishSplash);
  }
}

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, this.errorCode});

  final String? errorCode;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const WordivaLogo(size: 64),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        errorCode == null
                            ? 'Connect Wordiva to Firebase'
                            : 'Firebase could not start',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        errorCode == null
                            ? 'Add your Firebase project values and enable '
                                  'Email/Password sign-in to use accounts.'
                            : 'Initialization failed ($errorCode). Verify the '
                                  'Firebase project settings and try again.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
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
                'Check your connection and restart Wordiva.',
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

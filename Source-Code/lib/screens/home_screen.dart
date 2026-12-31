import 'package:material_ui/material_ui.dart';

import '../services/auth_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/wordiva_logo.dart';

class WordivaHomeScreen extends StatefulWidget {
  const WordivaHomeScreen({
    super.key,
    required this.authRepository,
    required this.user,
  });

  final AuthRepository authRepository;
  final AuthUser user;

  @override
  State<WordivaHomeScreen> createState() => _WordivaHomeScreenState();
}

class _WordivaHomeScreenState extends State<WordivaHomeScreen> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    try {
      await widget.authRepository.signOut();
    } on AuthFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const WordivaLogo(),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Wordiva',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: _isSigningOut ? null : _signOut,
                        icon: _isSigningOut
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.logout_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Signed in as ${widget.user.displayName?.isNotEmpty == true ? widget.user.displayName : widget.user.email}',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'A FRESH SPACE FOR IDEAS',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: colors.primary, letterSpacing: 1.4),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Welcome to Wordiva',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'A more considered workspace for your ideas, words, and what comes next.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _ColorSwatch(color: colors.primary),
                              const SizedBox(width: AppSpacing.sm),
                              _ColorSwatch(color: colors.secondary),
                              const SizedBox(width: AppSpacing.sm),
                              _ColorSwatch(color: colors.tertiary),
                              const Spacer(),
                              Icon(Icons.spa_rounded, color: colors.primary),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Thoughtful by design',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Calm colors, confident type, and room to think.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Your Wordiva space is ready.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Get started'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Designed to feel clear'),
                          content: const Text(
                            'Wordiva pairs a nature-inspired palette with '
                            'readable type, rounded surfaces, and a steady '
                            'spacing rhythm.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Sounds good'),
                            ),
                          ],
                        ),
                      ),
                      child: const Text('Explore the design'),
                    ),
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

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }
}

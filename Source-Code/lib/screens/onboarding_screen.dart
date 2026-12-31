import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/wordiva_logo.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _features = [
    _OnboardingFeature(
      eyebrow: 'PLAN YOUR COLLECTION',
      title: 'See your rainwater potential',
      description:
          'Estimate what your roof could collect and make every rainy day count.',
      icon: Icons.roofing_rounded,
      badgeIcon: Icons.water_drop_rounded,
      badge: 'RAIN READY',
      tint: Color(0xFFDCEFE9),
      accent: Color(0xFF176B5B),
    ),
    _OnboardingFeature(
      eyebrow: 'MAKE ROOM FOR MORE',
      title: 'Plan the right storage',
      description:
          'Use your collection estimate to explore a practical tank size for home.',
      icon: Icons.water_rounded,
      badgeIcon: Icons.straighten_rounded,
      badge: 'SIZED FOR YOU',
      tint: Color(0xFFFFEBD1),
      accent: Color(0xFFB36B14),
    ),
    _OnboardingFeature(
      eyebrow: 'A LITTLE KNOW-HOW',
      title: 'Learn and keep track',
      description:
          'Browse helpful harvesting tips and revisit calculations you have saved.',
      icon: Icons.menu_book_rounded,
      badgeIcon: Icons.bookmark_rounded,
      badge: 'YOUR WATER PLAN',
      tint: Color(0xFFE5E8FF),
      accent: Color(0xFF5869CC),
    ),
  ];

  final _pageController = PageController();
  int _currentPage = 0;

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const WordivaHomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _continue() {
    if (_currentPage == _features.length - 1) {
      _goToHome();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: _currentPage == 0
                            ? null
                            : IconButton(
                                tooltip: 'Previous page',
                                onPressed: () => _pageController.previousPage(
                                  duration: const Duration(milliseconds: 380),
                                  curve: Curves.easeInOutCubic,
                                ),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                      ),
                      const WordivaLogo(size: 38),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Wordiva',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      if (_currentPage < _features.length - 1)
                        TextButton(
                          onPressed: _goToHome,
                          child: const Text('Skip'),
                        )
                      else
                        const SizedBox(width: 48),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _features.length,
                      onPageChanged: (page) =>
                          setState(() => _currentPage = page),
                      itemBuilder: (context, index) => _FeaturePage(
                        feature: _features[index],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${(_currentPage + 1).toString().padLeft(2, '0')}'
                        ' / ${_features.length.toString().padLeft(2, '0')}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                      ),
                      const Spacer(),
                      for (var index = 0; index < _features.length; index++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          width: index == _currentPage ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: index == _currentPage
                                ? colors.primary
                                : colors.outlineVariant,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _continue,
                      icon: Icon(
                        _currentPage == _features.length - 1
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(
                        _currentPage == _features.length - 1
                            ? 'Explore Wordiva'
                            : 'Continue',
                      ),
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

class _OnboardingFeature {
  const _OnboardingFeature({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
    required this.badgeIcon,
    required this.badge,
    required this.tint,
    required this.accent,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final IconData badgeIcon;
  final String badge;
  final Color tint;
  final Color accent;
}

class _FeaturePage extends StatelessWidget {
  const _FeaturePage({required this.feature});

  final _OnboardingFeature feature;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340, maxHeight: 300),
                child: AspectRatio(
                  aspectRatio: 1.18,
                  child: _FeatureIllustration(feature: feature),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            feature.eyebrow,
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              color: feature.accent,
              letterSpacing: 1.25,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            feature.title,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            feature.description,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _FeatureIllustration extends StatelessWidget {
  const _FeatureIllustration({required this.feature});

  final _OnboardingFeature feature;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            color: feature.tint,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        Positioned(
          top: 20,
          right: 24,
          child: _Bubble(
            size: 44,
            color: Colors.white.withValues(alpha: 0.64),
          ),
        ),
        Positioned(
          bottom: 24,
          left: 22,
          child: _Bubble(
            size: 28,
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
        Container(
          width: 132,
          height: 132,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.82),
            shape: BoxShape.circle,
          ),
          child: Icon(feature.icon, size: 76, color: feature.accent),
        ),
        Positioned(
          top: 28,
          left: 24,
          child: _FloatingIcon(
            icon: Icons.water_drop_rounded,
            color: colors.primary,
          ),
        ),
        Positioned(
          right: 18,
          bottom: 28,
          child: _IllustrationBadge(
            icon: feature.badgeIcon,
            label: feature.badge,
            accent: feature.accent,
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _FloatingIcon extends StatelessWidget {
  const _FloatingIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: color),
    );
  }
}

class _IllustrationBadge extends StatelessWidget {
  const _IllustrationBadge({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
          ),
        ],
      ),
    );
  }
}

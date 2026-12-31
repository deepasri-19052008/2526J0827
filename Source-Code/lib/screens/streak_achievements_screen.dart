import 'package:material_ui/material_ui.dart';

import '../services/learning_progress.dart';
import '../theme/app_theme.dart';

enum BadgeFilter { all, unlocked, inProgress }

class StreakAndAchievementsScreen extends StatefulWidget {
  const StreakAndAchievementsScreen({
    super.key,
    required this.progress,
    this.now,
  });

  final LearningProgress progress;
  final DateTime? now;

  @override
  State<StreakAndAchievementsScreen> createState() =>
      _StreakAndAchievementsScreenState();
}

class _StreakAndAchievementsScreenState
    extends State<StreakAndAchievementsScreen> {
  BadgeFilter _filter = BadgeFilter.all;

  DateTime get _today => normalizeLearningDay(widget.now ?? DateTime.now());

  List<LearningBadge> get _visibleBadges {
    switch (_filter) {
      case BadgeFilter.all:
        return kLearningBadges;
      case BadgeFilter.unlocked:
        return kLearningBadges
            .where((badge) => widget.progress.isBadgeUnlocked(badge.id))
            .toList();
      case BadgeFilter.inProgress:
        return kLearningBadges
            .where((badge) => !widget.progress.isBadgeUnlocked(badge.id))
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final streak = widget.progress.currentStreak(_today);
    final learnedToday = widget.progress.activeDays.contains(_today);
    final badges = _visibleBadges;

    return Scaffold(
      key: const ValueKey('streak-achievements-screen'),
      appBar: AppBar(
        title: const Text('Streak & achievements'),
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
              key: const ValueKey('streak-achievements-content'),
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _StreakHeroCard(
                  streak: streak,
                  bestStreak: widget.progress.bestStreak,
                  activeDays: widget.progress.activeDayCount,
                  today: _today,
                  activeDaysSet: widget.progress.activeDays,
                  learnedToday: learnedToday,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _StreakStatCard(
                        key: const ValueKey('streak-best-card'),
                        icon: Icons.emoji_events_rounded,
                        label: 'Best streak',
                        value: '${widget.progress.bestStreak} days',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StreakStatCard(
                        key: const ValueKey('streak-badges-card'),
                        icon: Icons.military_tech_rounded,
                        label: 'Badges earned',
                        value:
                            '${widget.progress.unlockedBadgeCount} / ${kLearningBadges.length}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Achievement badges',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Icon(Icons.military_tech_rounded, color: colors.primary),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Earn badges by learning consistently and practicing every day.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('badge-filter-all'),
                      label: const Text('All'),
                      selected: _filter == BadgeFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = BadgeFilter.all),
                    ),
                    ChoiceChip(
                      key: const ValueKey('badge-filter-unlocked'),
                      label: const Text('Unlocked'),
                      selected: _filter == BadgeFilter.unlocked,
                      onSelected: (_) =>
                          setState(() => _filter = BadgeFilter.unlocked),
                    ),
                    ChoiceChip(
                      key: const ValueKey('badge-filter-in-progress'),
                      label: const Text('In progress'),
                      selected: _filter == BadgeFilter.inProgress,
                      onSelected: (_) =>
                          setState(() => _filter = BadgeFilter.inProgress),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (badges.isEmpty)
                  Card(
                    key: const ValueKey('badge-filter-empty'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        _filter == BadgeFilter.unlocked
                            ? 'No badges unlocked yet. Your first one is close!'
                            : 'You have unlocked every badge. Amazing work!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 560 ? 2 : 1;
                      final itemWidth = columns == 2
                          ? (constraints.maxWidth - AppSpacing.sm) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final badge in badges)
                            SizedBox(
                              width: itemWidth,
                              child: _BadgeCard(
                                badge: badge,
                                progress: widget.progress,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Consistency beats intensity. A few minutes each day keeps your streak growing.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StreakHeroCard extends StatelessWidget {
  const _StreakHeroCard({
    required this.streak,
    required this.bestStreak,
    required this.activeDays,
    required this.today,
    required this.activeDaysSet,
    required this.learnedToday,
  });

  final int streak;
  final int bestStreak;
  final int activeDays;
  final DateTime today;
  final Set<DateTime> activeDaysSet;
  final bool learnedToday;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const ValueKey('streak-hero-card'),
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'CONSISTENT LEARNING',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.local_fire_department_rounded,
                  color: learnedToday
                      ? const Color(0xFFFFD18B)
                      : Colors.white.withValues(alpha: 0.65),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$streak',
                  key: const ValueKey('streak-current-days'),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'day streak',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Best $bestStreak days  •  $activeDays active days',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              key: const ValueKey('streak-week-strip'),
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var offset = 6; offset >= 0; offset--)
                  _buildDayIndicator(
                    context,
                    today.subtract(Duration(days: offset)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              key: const ValueKey('streak-message'),
              learnedToday
                  ? 'You showed up today. Keep the rhythm going!'
                  : 'Learn a word today to keep your streak alive.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayIndicator(BuildContext context, DateTime day) {
    final active = activeDaysSet.contains(day);
    final weekday = ['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1];
    return Column(
      key: ValueKey('streak-day-${formatLearningDay(day)}'),
      children: [
        Text(
          weekday,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.75),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFFFFD18B)
                : Colors.white.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(
            active
                ? Icons.check_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
            color: active
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}

class _StreakStatCard extends StatelessWidget {
  const _StreakStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 21, color: colors.onSecondaryContainer),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.badge,
    required this.progress,
  });

  final LearningBadge badge;
  final LearningProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final unlockedAt = progress.badgeUnlockedAt(badge.id);
    final unlocked = unlockedAt != null;
    final value = badge.progressOf(progress);
    final ratio = badge.target == 0 ? 0.0 : value / badge.target;

    return Card(
      key: ValueKey('badge-card-${badge.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    badge.icon,
                    color: unlocked
                        ? colors.primary
                        : colors.onSurfaceVariant.withValues(alpha: 0.55),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        badge.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        badge.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  unlocked
                      ? Icons.verified_rounded
                      : Icons.lock_outline_rounded,
                  color: unlocked ? colors.primary : colors.outline,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                key: ValueKey('badge-progress-${badge.id}'),
                value: ratio,
                minHeight: 6,
                backgroundColor: colors.surfaceContainerHighest,
                color: unlocked ? colors.primary : colors.tertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  '$value / ${badge.target}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: unlocked ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  unlocked
                      ? 'Unlocked ${formatLearningDay(unlockedAt)}'
                      : 'In progress',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: unlocked ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

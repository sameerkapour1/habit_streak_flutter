import 'package:material_ui/material_ui.dart';

import '../controllers/habit_controller.dart';
import '../models/habit.dart';
import '../theme/habit_palette.dart';
import '../widgets/expressive_components.dart';
import '../widgets/habit_card.dart';
import '../widgets/wavy_progress_indicator.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
    required this.onOpenHabitDetail,
    required this.onDeleteHabit,
  });

  final HabitController controller;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onOpenHabitDetail;
  final ValueChanged<Habit> onDeleteHabit;

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _shortDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDateLabel(DateTime date, DateTime today) {
    final dayName = _weekdays[date.weekday - 1];
    final monthName = _months[date.month - 1];
    if (date == today) return '$dayName, $monthName ${date.day}';
    if (date == today.subtract(const Duration(days: 1))) {
      return 'Yesterday · $monthName ${date.day}';
    }
    return '$dayName · $monthName ${date.day}';
  }

  String _greeting(DateTime date) {
    if (date != controller.today) return 'Review day';
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = controller.today;
    final selected = controller.selectedDate;
    final completed = controller.completedCountOn(selected);
    final scheduled = controller.scheduledCountOn(selected);
    final progress = controller.progressOn(selected);
    final mood = controller.moodOn(selected);
    final filtered = controller.filteredHabitsForDate(selected);

    final grouped = <TimeOfDayBucket, List<Habit>>{};
    for (final bucket in TimeOfDayBucket.values) {
      final items = filtered.where((h) => h.bucket == bucket).toList();
      if (items.isNotEmpty) grouped[bucket] = items;
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        12 + MediaQuery.of(context).padding.top,
        16,
        120 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        // Flexible M3 Expressive editorial header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatDateLabel(selected, today),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _greeting(selected),
                      style: theme.textTheme.headlineLargeEmphasized,
                    ),
                  ],
                ),
              ),
              if (!controller.isViewingToday)
                ActionChip(
                  avatar: const Icon(Icons.today_rounded, size: 16),
                  label: const Text('Today'),
                  onPressed: () => controller.selectDate(today),
                )
              else
                _LiveStreakChip(streak: controller.longestActiveStreak),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (controller.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(ExpressiveRadius.lg),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    controller.errorMessage!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // HERO MOMENT #1: M3 Expressive Progress Card with guaranteed contrast
        _ExpressiveHeroCard(
          completed: completed,
          scheduled: scheduled,
          progress: progress,
          bestActiveStreak: controller.longestActiveStreak,
          isToday: controller.isViewingToday,
          onQuickAdd: onAddHabit,
        ),
        const SizedBox(height: 14),

        // Interactive 7-day selector strip (backfill / inspect recent days)
        _WeekStrip(
          today: today,
          selectedDate: selected,
          controller: controller,
          shortDays: _shortDays,
        ),
        const SizedBox(height: 14),

        // Daily mood check-in chips
        _MoodStrip(
          selectedMood: mood,
          onSelect: (m) => controller.setMoodForDate(selected, m),
        ),
        const SizedBox(height: 16),

        // Connected Button Group filter (M3 Expressive)
        ConnectedButtonGroup<String>(
          compact: true,
          selectedValue: controller.bucketFilter?.name ?? 'all',
          items: const [
            ConnectedGroupItem(value: 'all', label: 'All'),
            ConnectedGroupItem(
              value: 'morning',
              label: 'Morning',
              icon: Icons.wb_sunny_rounded,
            ),
            ConnectedGroupItem(
              value: 'afternoon',
              label: 'Afternoon',
              icon: Icons.wb_cloudy_rounded,
            ),
            ConnectedGroupItem(
              value: 'evening',
              label: 'Evening',
              icon: Icons.nights_stay_rounded,
            ),
          ],
          onSelected: (value) {
            if (value == 'all') {
              controller.setBucketFilter(null);
            } else {
              controller.setBucketFilter(TimeOfDayBucket.fromName(value));
            }
          },
        ),
        const SizedBox(height: 18),

        // Segmented habit groups
        if (filtered.isEmpty)
          _EmptyGroupCard(
            hasAnyHabits: controller.habits.isNotEmpty,
            onAdd: onAddHabit,
            onClearFilter: () => controller.setBucketFilter(null),
          )
        else
          ...grouped.entries.map((entry) {
            final bucket = entry.key;
            final list = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 6, bottom: 8, right: 6),
                    child: Row(
                      children: [
                        Icon(
                          bucket.icon,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          bucket.label,
                          style: theme.textTheme.titleMediumEmphasized?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${list.where((h) => h.isCompletedOn(selected)).length}/${list.length}',
                          style: theme.textTheme.labelMediumEmphasized?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...List.generate(list.length, (index) {
                    final habit = list[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == list.length - 1
                            ? 0
                            : ExpressiveRadius.groupGap,
                      ),
                      child: Dismissible(
                        key: ValueKey('${habit.id}-${formatDateKey(selected)}'),
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 22),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: ExpressiveRadius.groupedCard(
                              isFirst: index == 0,
                              isLast: index == list.length - 1,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 22),
                          decoration: BoxDecoration(
                            color: scheme.errorContainer,
                            borderRadius: ExpressiveRadius.groupedCard(
                              isFirst: index == 0,
                              isLast: index == list.length - 1,
                            ),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: scheme.onErrorContainer,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            controller.hapticLight();
                            if (habit.isCountable) {
                              await controller.incrementOnDate(habit.id, selected);
                            } else {
                              await controller.toggleOnDate(habit.id, selected);
                            }
                            return false;
                          }
                          return true;
                        },
                        onDismissed: (_) => onDeleteHabit(habit),
                        child: HabitCard(
                          habit: habit,
                          date: selected,
                          today: today,
                          isFirst: index == 0,
                          isLast: index == list.length - 1,
                          weekStartsMonday:
                              controller.settings.weekStartsMonday,
                          onTapCard: () => onOpenHabitDetail(habit),
                          onPrimaryAction: () {
                            controller.hapticLight();
                            if (habit.isCountable) {
                              controller.incrementOnDate(habit.id, selected);
                            } else {
                              controller.toggleOnDate(habit.id, selected);
                            }
                          },
                          onDecrement: habit.isCountable
                              ? () {
                                  controller.hapticSelection();
                                  controller.decrementOnDate(habit.id, selected);
                                }
                              : null,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _LiveStreakChip extends StatelessWidget {
  const _LiveStreakChip({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(ExpressiveRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 16,
            color: scheme.onTertiaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            '${streak}d',
            style: theme.textTheme.labelLargeEmphasized?.copyWith(
              color: scheme.onTertiaryContainer,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpressiveHeroCard extends StatelessWidget {
  const _ExpressiveHeroCard({
    required this.completed,
    required this.scheduled,
    required this.progress,
    required this.bestActiveStreak,
    required this.isToday,
    required this.onQuickAdd,
  });

  final int completed;
  final int scheduled;
  final double progress;
  final int bestActiveStreak;
  final bool isToday;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pct = (progress * 100).round();
    final allDone = scheduled > 0 && completed == scheduled;

    // Uses paired M3 tonal container roles so contrast is guaranteed in both
    // light mode and dark mode (fixes the previous dark-mode washout bug!).
    final cardBg = allDone ? scheme.tertiaryContainer : scheme.primaryContainer;
    final cardFg =
        allDone ? scheme.onTertiaryContainer : scheme.onPrimaryContainer;
    final activeArc = allDone ? scheme.tertiary : scheme.primary;
    final trackArc = cardFg.withValues(alpha: 0.16);

    final heroPolygon = HabitPalette.heroShapeForProgress(progress);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(ExpressiveRadius.xlIncreased),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 108,
            height: 108,
            child: Stack(
              alignment: Alignment.center,
              children: [
                WavyCircularProgressIndicator(
                  value: progress,
                  size: 108,
                  strokeWidth: 7.5,
                  amplitude: 2.8,
                  wavelength: 22,
                  color: activeArc,
                  trackColor: trackArc,
                ),
                MorphingShapeBadge(
                  polygon: heroPolygon,
                  color: activeArc.withValues(alpha: allDone ? 0.24 : 0.15),
                  size: 72,
                  rotationRadians: progress * 0.6,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$pct%',
                        style: theme.textTheme.titleLargeEmphasized?.copyWith(
                          color: cardFg,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allDone
                      ? (isToday ? 'Perfect day!' : 'Day complete!')
                      : scheduled == 0
                          ? 'Rest & recharge'
                          : '$completed of $scheduled done',
                  style: theme.textTheme.headlineMediumEmphasized?.copyWith(
                    color: cardFg,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  allDone
                      ? 'Every scheduled habit is locked in.'
                      : bestActiveStreak > 0
                          ? 'Best active streak: $bestActiveStreak ${bestActiveStreak == 1 ? 'day' : 'days'}'
                          : 'Complete one habit to spark a streak.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cardFg.withValues(alpha: 0.84),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: onQuickAdd,
                  style: FilledButton.styleFrom(
                    backgroundColor: activeArc,
                    foregroundColor: allDone ? scheme.onTertiary : scheme.onPrimary,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: Text(
                    'Add habit',
                    style: theme.textTheme.labelMediumEmphasized?.copyWith(
                      color: allDone ? scheme.onTertiary : scheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.today,
    required this.selectedDate,
    required this.controller,
    required this.shortDays,
  });

  final DateTime today;
  final DateTime selectedDate;
  final HabitController controller;
  final List<String> shortDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: List.generate(7, (index) {
        final day = today.subtract(Duration(days: 6 - index));
        final isSelected = day == selectedDate;
        final isToday = day == today;
        final dayProgress = controller.progressOn(day);
        final allDone = dayProgress >= 1.0 && controller.scheduledCountOn(day) > 0;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 6 ? 0 : 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(ExpressiveRadius.lgIncreased),
              onTap: () => controller.selectDate(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? scheme.primary
                      : scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(
                    isSelected
                        ? ExpressiveRadius.full
                        : ExpressiveRadius.lg,
                  ),
                  border: isToday && !isSelected
                      ? Border.all(color: scheme.primary, width: 1.5)
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      shortDays[day.weekday - 1],
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? scheme.onPrimary.withValues(alpha: 0.85)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${day.day}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isSelected ? scheme.onPrimary : scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: allDone ? 12 : 6,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? scheme.onPrimary
                            : allDone
                                ? scheme.primary
                                : dayProgress > 0
                                    ? scheme.primary.withValues(alpha: 0.45)
                                    : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _MoodStrip extends StatelessWidget {
  const _MoodStrip({
    required this.selectedMood,
    required this.onSelect,
  });

  final DailyMood? selectedMood;
  final ValueChanged<DailyMood?> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8, left: 4),
            child: Text(
              'Mood',
              style: theme.textTheme.labelMediumEmphasized?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          ...DailyMood.values.map((mood) {
            final selected = selectedMood == mood;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilterChip(
                selected: selected,
                showCheckmark: false,
                avatar: Icon(
                  mood.icon,
                  size: 15,
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                label: Text(mood.label),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    selected ? ExpressiveRadius.md : ExpressiveRadius.full,
                  ),
                ),
                onSelected: (_) => onSelect(mood),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _EmptyGroupCard extends StatelessWidget {
  const _EmptyGroupCard({
    required this.hasAnyHabits,
    required this.onAdd,
    required this.onClearFilter,
  });

  final bool hasAnyHabits;
  final VoidCallback onAdd;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
      ),
      child: Column(
        children: [
          MorphingShapeBadge(
            polygon: MaterialShapes.clover4Leaf,
            color: scheme.primaryContainer,
            size: 64,
            child: Icon(
              hasAnyHabits
                  ? Icons.filter_alt_off_rounded
                  : Icons.track_changes_rounded,
              color: scheme.onPrimaryContainer,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            hasAnyHabits ? 'Nothing in this slot' : 'Build your rhythm',
            style: theme.textTheme.titleLargeEmphasized,
          ),
          const SizedBox(height: 6),
          Text(
            hasAnyHabits
                ? 'Switch filters to see the rest of your schedule.'
                : 'Add a daily ritual or pick a quick template to begin.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: hasAnyHabits ? onClearFilter : onAdd,
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(ExpressiveRadius.full),
              ),
            ),
            icon: Icon(
              hasAnyHabits ? Icons.clear_all_rounded : Icons.add_rounded,
            ),
            label: Text(hasAnyHabits ? 'Show all habits' : 'Create habit'),
          ),
        ],
      ),
    );
  }
}

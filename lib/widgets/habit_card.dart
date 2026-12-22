import 'package:material_ui/material_ui.dart';

import '../models/habit.dart';
import '../theme/habit_palette.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  static const List<String> _weekdayInitials = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = HabitPalette.colorAt(habit.colorIndex);
    final icon = HabitPalette.iconAt(habit.iconIndex);
    final isDoneToday = habit.isCompletedOn(today);
    final streak = habit.currentStreak(today);
    final lastSeven = habit.lastSevenDaysStatus(today);
    final startDay = dateOnly(today).subtract(const Duration(days: 6));

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDoneToday ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration:
                            isDoneToday ? TextDecoration.lineThrough : null,
                        color: isDoneToday
                            ? theme.colorScheme.onSurfaceVariant
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _StreakPill(streak: streak, accent: accent),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(7, (index) {
                            final completed = lastSeven[index];
                            final day = startDay.add(Duration(days: index));
                            final isTodayDot = index == 6;
                            final label = _weekdayInitials[day.weekday - 1];
                            return Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: completed
                                          ? accent
                                          : theme.colorScheme
                                              .surfaceContainerHighest,
                                      shape: BoxShape.circle,
                                      border: isTodayDot && !completed
                                          ? Border.all(
                                              color: accent,
                                              width: 1.5,
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    label,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 9,
                                      fontWeight: isTodayDot
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isTodayDot
                                          ? theme.colorScheme.onSurface
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Semantics(
                button: true,
                checked: isDoneToday,
                label: isDoneToday
                    ? 'Mark ${habit.title} incomplete'
                    : 'Mark ${habit.title} complete',
                child: IconButton(
                  onPressed: onToggle,
                  tooltip: isDoneToday ? 'Undo today' : 'Complete today',
                  iconSize: 32,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: isDoneToday
                        ? Icon(
                            Icons.check_circle_rounded,
                            key: const ValueKey('done'),
                            color: accent,
                          )
                        : Icon(
                            Icons.radio_button_unchecked_rounded,
                            key: const ValueKey('todo'),
                            color: theme.colorScheme.outline,
                          ),
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Habit options',
                onSelected: (value) {
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({
    required this.streak,
    required this.accent,
  });

  final int streak;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = streak > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: active
            ? accent.withValues(alpha: 0.14)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 14,
            color: active ? accent : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 3),
          Text(
            streak == 1 ? '1 day' : '$streak days',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: active ? accent : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

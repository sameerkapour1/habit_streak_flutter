import 'package:material_ui/material_ui.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_palette.dart';
import 'expressive_components.dart';

Future<void> showHabitDetailSheet({
  required BuildContext context,
  required HabitController controller,
  required String habitId,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _HabitDetailSheet(
      controller: controller,
      habitId: habitId,
      onEdit: onEdit,
      onDelete: onDelete,
    ),
  );
}

class _HabitDetailSheet extends StatelessWidget {
  const _HabitDetailSheet({
    required this.controller,
    required this.habitId,
    required this.onEdit,
    required this.onDelete,
  });

  final HabitController controller;
  final String habitId;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final habitIndex = controller.habits.indexWhere((h) => h.id == habitId);
        if (habitIndex == -1) return const SizedBox.shrink();

        final habit = controller.habits[habitIndex];
        final today = controller.today;
        final selected = controller.selectedDate;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final accent = HabitPalette.harmonizedColorAt(habit.colorIndex, scheme);
        final isFrozen = habit.isFrozenOn(selected);
        final currentStreak = habit.currentStreak(today);
        final bestStreak = habit.bestStreak();
        final rate30 = (habit.completionRate(today, 30) * 100).round();

        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    MorphingShapeBadge(
                      polygon: HabitPalette.shapeAt(habit.shapeIndex),
                      color: accent,
                      size: 64,
                      child: Icon(
                        HabitPalette.iconAt(habit.iconIndex),
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.title,
                            style: theme.textTheme.headlineMediumEmphasized,
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _MetaBadge(
                                icon: habit.bucket.icon,
                                label: habit.bucket.label,
                              ),
                              if (habit.isCountable)
                                _MetaBadge(
                                  icon: Icons.repeat_rounded,
                                  label: '${habit.targetPerDay}/day',
                                ),
                            ],
                          ),
                          if (habit.cue.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              habit.cue,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: 'Current',
                        value: '${currentStreak}d',
                        color: scheme.primaryContainer,
                        textColor: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: 'Best',
                        value: '${bestStreak}d',
                        color: scheme.secondaryContainer,
                        textColor: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: '30d Rate',
                        value: '$rate30%',
                        color: scheme.tertiaryContainer,
                        textColor: scheme.onTertiaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      'Last 28 days',
                      style: theme.textTheme.titleMediumEmphasized,
                    ),
                    const Spacer(),
                    Text(
                      'Tap any day to toggle',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(ExpressiveRadius.outerGroup),
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 28,
                    itemBuilder: (context, index) {
                      final day = today.subtract(Duration(days: 27 - index));
                      final done = habit.isCompletedOn(day);
                      final frozen = habit.isFrozenOn(day);
                      final partial = !done && habit.countOn(day) > 0;
                      final isTodayCell = day == today;

                      return Semantics(
                        button: true,
                        label: '${day.month}/${day.day}',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(ExpressiveRadius.md),
                          onTap: () => controller.toggleOnDate(habit.id, day),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            decoration: BoxDecoration(
                              color: done
                                  ? accent
                                  : frozen
                                      ? scheme.tertiaryContainer
                                      : partial
                                          ? accent.withValues(alpha: 0.35)
                                          : scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                done
                                    ? ExpressiveRadius.md
                                    : ExpressiveRadius.sm,
                              ),
                              border: isTodayCell
                                  ? Border.all(
                                      color: scheme.onSurface,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Center(
                              child: frozen
                                  ? Icon(
                                      Icons.ac_unit_rounded,
                                      size: 14,
                                      color: scheme.onTertiaryContainer,
                                    )
                                  : Text(
                                      '${day.day}',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: isTodayCell || done
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: done
                                            ? Colors.white
                                            : scheme.onSurfaceVariant,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            controller.toggleFreezeOnDate(habit.id, selected),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(ExpressiveRadius.full),
                          ),
                        ),
                        icon: Icon(
                          isFrozen
                              ? Icons.play_arrow_rounded
                              : Icons.ac_unit_rounded,
                          size: 18,
                        ),
                        label: Text(isFrozen ? 'Unpause day' : 'Freeze day'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onEdit();
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(ExpressiveRadius.full),
                          ),
                        ),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Edit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onDelete();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.error,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete habit'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(ExpressiveRadius.lgIncreased),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineMediumEmphasized?.copyWith(
              color: textColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: textColor.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(ExpressiveRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

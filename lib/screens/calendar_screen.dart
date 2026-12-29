import 'package:material_ui/material_ui.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_palette.dart';
import '../widgets/expressive_components.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.controller,
  });

  final HabitController controller;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _focusedDay;
  String? _filterHabitId;

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _headers = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    final today = widget.controller.today;
    _visibleMonth = DateTime(today.year, today.month);
    _focusedDay = today;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = controller.today;

    final filteredHabit = _filterHabitId == null
        ? null
        : controller.habits.where((h) => h.id == _filterHabitId).firstOrNull;

    final accentColor = filteredHabit != null
        ? HabitPalette.harmonizedColorAt(filteredHabit.colorIndex, scheme)
        : scheme.primary;

    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1;
    final totalCells = leadingBlanks + daysInMonth;

    final dayHabits = filteredHabit != null
        ? [filteredHabit]
        : controller.habitsForDate(_focusedDay);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        12 + MediaQuery.of(context).padding.top,
        16,
        120 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'History',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                      style: theme.textTheme.headlineLargeEmphasized,
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => _shiftMonth(-1),
                tooltip: 'Previous month',
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: () => _shiftMonth(1),
                tooltip: 'Next month',
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Habit filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  selected: _filterHabitId == null,
                  showCheckmark: false,
                  label: const Text('All habits'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                  ),
                  onSelected: (_) => setState(() => _filterHabitId = null),
                ),
              ),
              ...controller.habits.map((habit) {
                final selected = _filterHabitId == habit.id;
                final c = HabitPalette.harmonizedColorAt(habit.colorIndex, scheme);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(
                      HabitPalette.iconAt(habit.iconIndex),
                      size: 16,
                      color: c,
                    ),
                    label: Text(habit.title),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        selected ? ExpressiveRadius.md : ExpressiveRadius.full,
                      ),
                    ),
                    onSelected: (_) => setState(() {
                      _filterHabitId = selected ? null : habit.id;
                    }),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Monthly heatmap container
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
          ),
          child: Column(
            children: [
              Row(
                children: _headers
                    .map(
                      (h) => Expanded(
                        child: Center(
                          child: Text(
                            h,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 6,
                ),
                itemCount: totalCells,
                itemBuilder: (context, index) {
                  if (index < leadingBlanks) return const SizedBox.shrink();
                  final dayNum = index - leadingBlanks + 1;
                  final date =
                      DateTime(_visibleMonth.year, _visibleMonth.month, dayNum);
                  final isFuture = date.isAfter(today);
                  final isSelected = date == _focusedDay;
                  final isToday = date == today;

                  final ratio = filteredHabit != null
                      ? filteredHabit.progressOn(date)
                      : controller.progressOn(date);
                  final isFrozen =
                      filteredHabit != null && filteredHabit.isFrozenOn(date);

                  Color cellBg;
                  Color cellFg;
                  if (isFrozen) {
                    cellBg = scheme.tertiaryContainer;
                    cellFg = scheme.onTertiaryContainer;
                  } else if (ratio >= 1.0) {
                    cellBg = accentColor;
                    cellFg = Colors.white;
                  } else if (ratio > 0) {
                    cellBg = accentColor.withValues(alpha: 0.25 + ratio * 0.45);
                    cellFg = scheme.onSurface;
                  } else {
                    cellBg = isFuture
                        ? scheme.surfaceContainer.withValues(alpha: 0.5)
                        : scheme.surfaceContainerHigh;
                    cellFg = isFuture
                        ? scheme.onSurfaceVariant.withValues(alpha: 0.45)
                        : scheme.onSurfaceVariant;
                  }

                  return InkWell(
                    borderRadius: BorderRadius.circular(
                      ratio >= 1.0 ? ExpressiveRadius.md : ExpressiveRadius.full,
                    ),
                    onTap: () {
                      controller.hapticSelection();
                      setState(() => _focusedDay = date);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      decoration: BoxDecoration(
                        color: cellBg,
                        borderRadius: BorderRadius.circular(
                          ratio >= 1.0
                              ? ExpressiveRadius.md
                              : ExpressiveRadius.full,
                        ),
                        border: isSelected
                            ? Border.all(color: scheme.onSurface, width: 2.2)
                            : isToday
                                ? Border.all(color: accentColor, width: 1.8)
                                : null,
                      ),
                      child: Center(
                        child: isFrozen
                            ? Icon(
                                Icons.ac_unit_rounded,
                                size: 14,
                                color: cellFg,
                              )
                            : Text(
                                '$dayNum',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: isToday || isSelected || ratio >= 1
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: cellFg,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  _LegendDot(color: scheme.surfaceContainerHigh, label: 'None'),
                  _LegendDot(
                    color: accentColor.withValues(alpha: 0.45),
                    label: 'Partial',
                  ),
                  _LegendDot(color: accentColor, label: 'Complete'),
                  _LegendDot(color: scheme.tertiaryContainer, label: 'Paused'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Selected day breakdown
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            '${_months[_focusedDay.month - 1]} ${_focusedDay.day} log',
            style: theme.textTheme.titleMediumEmphasized,
          ),
        ),
        if (dayHabits.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(ExpressiveRadius.outerGroup),
            ),
            child: Text(
              'No habits scheduled for this day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...List.generate(dayHabits.length, (index) {
            final habit = dayHabits[index];
            final done = habit.isCompletedOn(_focusedDay);
            final frozen = habit.isFrozenOn(_focusedDay);
            final c = HabitPalette.harmonizedColorAt(habit.colorIndex, scheme);

            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    index == dayHabits.length - 1 ? 0 : ExpressiveRadius.groupGap,
              ),
              child: Material(
                color: scheme.surfaceContainerLow,
                borderRadius: ExpressiveRadius.groupedCard(
                  isFirst: index == 0,
                  isLast: index == dayHabits.length - 1,
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () {
                    controller.hapticLight();
                    controller.toggleOnDate(habit.id, _focusedDay);
                  },
                  leading: MorphingShapeBadge(
                    polygon: done
                        ? HabitPalette.shapeAt(habit.shapeIndex)
                        : MaterialShapes.circle,
                    color: done
                        ? c
                        : frozen
                            ? scheme.tertiaryContainer
                            : c.withValues(alpha: 0.14),
                    size: 40,
                    child: Icon(
                      frozen
                          ? Icons.ac_unit_rounded
                          : HabitPalette.iconAt(habit.iconIndex),
                      color: done
                          ? Colors.white
                          : frozen
                              ? scheme.onTertiaryContainer
                              : c,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    habit.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    done
                        ? 'Completed (${habit.countOn(_focusedDay)}/${habit.targetPerDay})'
                        : frozen
                            ? 'Streak paused'
                            : 'Tap to mark complete',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: Icon(
                    done
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: done ? c : scheme.outline,
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.5),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

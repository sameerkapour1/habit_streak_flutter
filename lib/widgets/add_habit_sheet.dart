import 'package:material_ui/material_ui.dart';

import '../models/habit.dart';
import '../theme/habit_palette.dart';
import 'expressive_components.dart';

class NewHabitDraft {
  const NewHabitDraft({
    required this.title,
    required this.cue,
    required this.bucket,
    required this.colorIndex,
    required this.shapeIndex,
    required this.iconIndex,
    required this.targetPerDay,
    required this.scheduledDays,
  });

  final String title;
  final String cue;
  final TimeOfDayBucket bucket;
  final int colorIndex;
  final int shapeIndex;
  final int iconIndex;
  final int targetPerDay;
  final Set<int> scheduledDays;
}

Future<NewHabitDraft?> showAddHabitSheet(
  BuildContext context, {
  Habit? existing,
  HabitTemplate? initialTemplate,
}) {
  return showModalBottomSheet<NewHabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _AddEditHabitSheet(
      existing: existing,
      initialTemplate: initialTemplate,
    ),
  );
}

class _AddEditHabitSheet extends StatefulWidget {
  const _AddEditHabitSheet({
    this.existing,
    this.initialTemplate,
  });

  final Habit? existing;
  final HabitTemplate? initialTemplate;

  @override
  State<_AddEditHabitSheet> createState() => _AddEditHabitSheetState();
}

class _AddEditHabitSheetState extends State<_AddEditHabitSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _cueController;
  late TimeOfDayBucket _bucket;
  late int _colorIndex;
  late int _shapeIndex;
  late int _iconIndex;
  late int _targetPerDay;
  late Set<int> _scheduledDays;
  String? _validationError;

  static const List<String> _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final t = widget.initialTemplate;
    _titleController = TextEditingController(text: e?.title ?? t?.title ?? '');
    _cueController = TextEditingController(text: e?.cue ?? t?.cue ?? '');
    _bucket = e?.bucket ?? t?.bucket ?? TimeOfDayBucket.morning;
    _colorIndex = e?.colorIndex ?? t?.colorIndex ?? 0;
    _shapeIndex = e?.shapeIndex ?? t?.shapeIndex ?? 0;
    _iconIndex = e?.iconIndex ?? t?.iconIndex ?? 0;
    _targetPerDay = e?.targetPerDay ?? t?.targetPerDay ?? 1;
    _scheduledDays = Set<int>.from(
      e?.scheduledDays ?? const {1, 2, 3, 4, 5, 6, 7},
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _cueController.dispose();
    super.dispose();
  }

  void _applyTemplate(HabitTemplate template) {
    setState(() {
      _titleController.text = template.title;
      _cueController.text = template.cue;
      _bucket = template.bucket;
      _colorIndex = template.colorIndex;
      _shapeIndex = template.shapeIndex;
      _iconIndex = template.iconIndex;
      _targetPerDay = template.targetPerDay;
      _validationError = null;
    });
  }

  void _submit() {
    final trimmed = _titleController.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _validationError = 'Give your habit a short name.');
      return;
    }
    if (_scheduledDays.isEmpty) {
      _scheduledDays = {1, 2, 3, 4, 5, 6, 7};
    }
    Navigator.of(context).pop(
      NewHabitDraft(
        title: trimmed,
        cue: _cueController.text.trim(),
        bucket: _bucket,
        colorIndex: _colorIndex,
        shapeIndex: _shapeIndex,
        iconIndex: _iconIndex,
        targetPerDay: _targetPerDay,
        scheduledDays: Set<int>.from(_scheduledDays),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.harmonizedColorAt(_colorIndex, scheme);
    final isEditing = widget.existing != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                MorphingShapeBadge(
                  polygon: HabitPalette.shapeAt(_shapeIndex),
                  color: accent,
                  size: 54,
                  child: Icon(
                    HabitPalette.iconAt(_iconIndex),
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing ? 'Edit habit' : 'New habit',
                        style: theme.textTheme.headlineMediumEmphasized,
                      ),
                      Text(
                        isEditing
                            ? 'Customize look, goal, and schedule'
                            : 'Shape a daily ritual that sticks',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!isEditing) ...[
              const SizedBox(height: 16),
              Text('Quick templates', style: theme.textTheme.labelLargeEmphasized),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: HabitTemplate.presets.map((template) {
                    final color = HabitPalette.harmonizedColorAt(
                      template.colorIndex,
                      scheme,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: Icon(
                          HabitPalette.iconAt(template.iconIndex),
                          size: 16,
                          color: color,
                        ),
                        label: Text(template.title),
                        onPressed: () => _applyTemplate(template),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 48,
              onChanged: (_) {
                if (_validationError != null) {
                  setState(() => _validationError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g., Morning hydration',
                errorText: _validationError,
                filled: true,
                fillColor: scheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ExpressiveRadius.lg),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _cueController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: 'Cue or note (optional)',
                hintText: 'e.g., Right after coffee',
                filled: true,
                fillColor: scheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ExpressiveRadius.lg),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text('Time of day', style: theme.textTheme.labelLargeEmphasized),
            const SizedBox(height: 8),
            ConnectedButtonGroup<TimeOfDayBucket>(
              compact: true,
              items: TimeOfDayBucket.values
                  .map(
                    (b) => ConnectedGroupItem<TimeOfDayBucket>(
                      value: b,
                      label: b.label,
                      icon: b.icon,
                    ),
                  )
                  .toList(),
              selectedValue: _bucket,
              onSelected: (value) => setState(() => _bucket = value),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Daily target', style: theme.textTheme.labelLargeEmphasized),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                  ),
                  child: Text(
                    _targetPerDay == 1
                        ? 'Once per day'
                        : '$_targetPerDay times / day',
                    style: theme.textTheme.labelMediumEmphasized?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _targetPerDay.toDouble(),
              min: 1,
              max: 12,
              divisions: 11,
              label: '$_targetPerDay',
              onChanged: (value) =>
                  setState(() => _targetPerDay = value.round()),
            ),
            const SizedBox(height: 8),
            Text('Repeat days', style: theme.textTheme.labelLargeEmphasized),
            const SizedBox(height: 8),
            Row(
              children: List.generate(7, (index) {
                final weekday = index + 1;
                final selected = _scheduledDays.contains(weekday);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: index == 6 ? 0 : 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                      onTap: () {
                        setState(() {
                          if (selected && _scheduledDays.length > 1) {
                            _scheduledDays.remove(weekday);
                          } else {
                            _scheduledDays.add(weekday);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected
                              ? accent
                              : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(
                            selected
                                ? ExpressiveRadius.md
                                : ExpressiveRadius.full,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _dayLabels[index],
                            style: theme.textTheme.labelLargeEmphasized?.copyWith(
                              color: selected
                                  ? Colors.white
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text('Color', style: theme.textTheme.labelLargeEmphasized),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(HabitPalette.colors.length, (index) {
                final color = HabitPalette.harmonizedColorAt(index, scheme);
                final selected = index == _colorIndex;
                return GestureDetector(
                  onTap: () => setState(() => _colorIndex = index),
                  child: MorphingShapeBadge(
                    polygon: selected
                        ? MaterialShapes.cookie7Sided
                        : MaterialShapes.circle,
                    color: color,
                    size: 40,
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          )
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text('Expressive shape', style: theme.textTheme.labelLargeEmphasized),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(HabitPalette.shapes.length, (index) {
                final option = HabitPalette.shapes[index];
                final selected = index == _shapeIndex;
                return Tooltip(
                  message: option.name,
                  child: GestureDetector(
                    onTap: () => setState(() => _shapeIndex = index),
                    child: MorphingShapeBadge(
                      polygon: option.polygon,
                      color: selected
                          ? accent.withValues(alpha: 0.24)
                          : scheme.surfaceContainerHigh,
                      size: 42,
                      borderSide: selected
                          ? BorderSide(color: accent, width: 2.2)
                          : BorderSide.none,
                      child: selected
                          ? Icon(Icons.check_rounded, color: accent, size: 18)
                          : null,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text('Icon', style: theme.textTheme.labelLargeEmphasized),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(HabitPalette.icons.length, (index) {
                final selected = index == _iconIndex;
                return InkWell(
                  borderRadius: BorderRadius.circular(ExpressiveRadius.md),
                  onTap: () => setState(() => _iconIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutBack,
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? accent.withValues(alpha: 0.2)
                          : scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(
                        selected
                            ? ExpressiveRadius.full
                            : ExpressiveRadius.md,
                      ),
                      border: Border.all(
                        color: selected ? accent : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      HabitPalette.icons[index],
                      color: selected ? accent : scheme.onSurfaceVariant,
                      size: 22,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                ),
              ),
              icon: Icon(isEditing ? Icons.save_rounded : Icons.add_rounded),
              label: Text(
                isEditing ? 'Save changes' : 'Create habit',
                style: theme.textTheme.labelLargeEmphasized?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

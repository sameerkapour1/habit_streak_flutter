import 'package:material_ui/material_ui.dart';

import '../theme/habit_palette.dart';

class NewHabitDraft {
  const NewHabitDraft({
    required this.title,
    required this.colorIndex,
    required this.iconIndex,
  });

  final String title;
  final int colorIndex;
  final int iconIndex;
}

Future<NewHabitDraft?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<NewHabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => const _AddHabitSheet(),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _titleController = TextEditingController();
  int _selectedColorIndex = 0;
  int _selectedIconIndex = 0;
  String? _validationError;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _titleController.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _validationError = 'Enter a short habit name.');
      return;
    }
    Navigator.of(context).pop(
      NewHabitDraft(
        title: trimmed,
        colorIndex: _selectedColorIndex,
        iconIndex: _selectedIconIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedColor = HabitPalette.colorAt(_selectedColorIndex);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New habit',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 48,
              onChanged: (_) {
                if (_validationError != null) {
                  setState(() => _validationError = null);
                }
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g., Stretch for 10 minutes',
                errorText: _validationError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Color',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(HabitPalette.colors.length, (index) {
                final color = HabitPalette.colors[index];
                final isSelected = index == _selectedColorIndex;
                return Semantics(
                  label: 'Color ${HabitPalette.colorNames[index]}',
                  selected: isSelected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => setState(() => _selectedColorIndex = index),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: theme.colorScheme.onSurface,
                                width: 3,
                              )
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 20,
                            )
                          : null,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text(
              'Icon',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(HabitPalette.icons.length, (index) {
                final isSelected = index == _selectedIconIndex;
                return Semantics(
                  label: 'Icon ${HabitPalette.iconNames[index]}',
                  selected: isSelected,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _selectedIconIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? selectedColor.withValues(alpha: 0.18)
                            : theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              isSelected ? selectedColor : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        HabitPalette.icons[index],
                        color: isSelected
                            ? selectedColor
                            : theme.colorScheme.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: selectedColor,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}

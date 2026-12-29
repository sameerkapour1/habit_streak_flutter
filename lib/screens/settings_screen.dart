import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_palette.dart';
import '../widgets/expressive_components.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = controller.settings;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personalize',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'You',
                style: theme.textTheme.headlineLargeEmphasized,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Appearance group
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text('Appearance', style: theme.textTheme.titleMediumEmphasized),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: ExpressiveRadius.groupedCard(
              isFirst: true,
              isLast: false,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Theme mode', style: theme.textTheme.labelLargeEmphasized),
              const SizedBox(height: 10),
              ConnectedButtonGroup<ThemeMode>(
                selectedValue: settings.themeMode,
                items: const [
                  ConnectedGroupItem(
                    value: ThemeMode.system,
                    label: 'System',
                    icon: Icons.brightness_auto_rounded,
                  ),
                  ConnectedGroupItem(
                    value: ThemeMode.light,
                    label: 'Light',
                    icon: Icons.light_mode_rounded,
                  ),
                  ConnectedGroupItem(
                    value: ThemeMode.dark,
                    label: 'Dark',
                    icon: Icons.dark_mode_rounded,
                  ),
                ],
                onSelected: (mode) {
                  controller.hapticSelection();
                  controller.updateSettings(settings.copyWith(themeMode: mode));
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: ExpressiveRadius.groupGap),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: ExpressiveRadius.groupedCard(
            isFirst: false,
            isLast: false,
          ),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            title: Text(
              'Material You wallpaper color',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Sync accent colors from your Android wallpaper'),
            value: settings.useDynamicColor,
            onChanged: (value) {
              controller.hapticSelection();
              controller.updateSettings(
                settings.copyWith(useDynamicColor: value),
              );
            },
          ),
        ),
        const SizedBox(height: ExpressiveRadius.groupGap),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: ExpressiveRadius.groupedCard(
            isFirst: false,
            isLast: false,
          ),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            title: Text(
              'High contrast',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Sharper M3 Expressive foreground contrast'),
            value: settings.highContrast,
            onChanged: (value) {
              controller.hapticSelection();
              controller.updateSettings(settings.copyWith(highContrast: value));
            },
          ),
        ),
        const SizedBox(height: ExpressiveRadius.groupGap),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: ExpressiveRadius.groupedCard(
              isFirst: false,
              isLast: true,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Expressive palette',
                style: theme.textTheme.labelLargeEmphasized,
              ),
              const SizedBox(height: 2),
              Text(
                settings.useDynamicColor
                    ? 'Turn off wallpaper color above to apply a custom seed.'
                    : 'Choose your brand seed color.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  HabitPalette.brandPalettes.length,
                  (index) {
                    final option = HabitPalette.brandPalettes[index];
                    final selected = settings.paletteIndex == index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          controller.hapticSelection();
                          controller.updateSettings(
                            settings.copyWith(
                              paletteIndex: index,
                              useDynamicColor: false,
                            ),
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MorphingShapeBadge(
                              polygon: selected
                                  ? MaterialShapes.cookie7Sided
                                  : MaterialShapes.circle,
                              color: option.seed,
                              size: 42,
                              child: selected
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              option.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Experience group
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text('Experience', style: theme.textTheme.titleMediumEmphasized),
        ),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: ExpressiveRadius.groupedCard(
            isFirst: true,
            isLast: false,
          ),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            title: Text(
              'Haptic feedback',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Crisp tactile ticks on habit completion'),
            value: settings.hapticsEnabled,
            onChanged: (value) {
              controller.updateSettings(
                settings.copyWith(hapticsEnabled: value),
              );
            },
          ),
        ),
        const SizedBox(height: ExpressiveRadius.groupGap),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: ExpressiveRadius.groupedCard(
            isFirst: false,
            isLast: true,
          ),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            title: Text(
              'Move completed to bottom',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Keep unfinished rituals front and center'),
            value: settings.moveCompletedToBottom,
            onChanged: (value) {
              controller.hapticSelection();
              controller.updateSettings(
                settings.copyWith(moveCompletedToBottom: value),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Data tools group
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text('Data & demo', style: theme.textTheme.titleMediumEmphasized),
        ),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: ExpressiveRadius.groupedCard(
            isFirst: true,
            isLast: false,
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: Icon(Icons.auto_graph_rounded, color: scheme.primary),
            title: Text(
              'Load 28-day sample history',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Preview Insights charts, streaks, and heatmap'),
            onTap: () async {
              await controller.loadSampleHistory();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Loaded 28-day expressive sample history'),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: ExpressiveRadius.groupGap),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: ExpressiveRadius.groupedCard(
            isFirst: false,
            isLast: false,
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: Icon(Icons.copy_all_rounded, color: scheme.secondary),
            title: Text(
              'Copy JSON backup',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Copies habits, moods, and settings to clipboard'),
            onTap: () async {
              final json = controller.exportBackupJson();
              await Clipboard.setData(ClipboardData(text: json));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Backup JSON copied to clipboard'),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: ExpressiveRadius.groupGap),
        Material(
          color: scheme.surfaceContainerLow,
          borderRadius: ExpressiveRadius.groupedCard(
            isFirst: false,
            isLast: true,
          ),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: Icon(Icons.restart_alt_rounded, color: scheme.error),
            title: Text(
              'Reset to starter habits',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: const Text('Restores the 4 initial example rituals'),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Reset habits?'),
                  content: const Text(
                    'This replaces your current habits and mood logs with the 4 starter rituals.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
              if (confirmed != true || !context.mounted) return;
              await controller.resetToStarters();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reset to starter habits')),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // About card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
          ),
          child: Row(
            children: [
              MorphingShapeBadge(
                polygon: MaterialShapes.clover4Leaf,
                color: scheme.primaryContainer,
                size: 48,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: scheme.onPrimaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Habit Streak · M3 Expressive',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Built with Flutter 3.50, material_ui 1.14, official Springs, MaterialShapes & dynamic color.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

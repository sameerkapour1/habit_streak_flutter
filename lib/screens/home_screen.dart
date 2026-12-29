import 'package:material_ui/material_ui.dart';

import '../controllers/habit_controller.dart';
import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/expressive_components.dart';
import '../widgets/habit_detail_sheet.dart';
import 'calendar_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final HabitController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  bool _fabMenuOpen = false;

  static const List<FloatingNavDestination> _destinations = [
    FloatingNavDestination(
      label: 'Today',
      icon: Icons.check_circle_outline_rounded,
      selectedIcon: Icons.check_circle_rounded,
    ),
    FloatingNavDestination(
      label: 'Calendar',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
    ),
    FloatingNavDestination(
      label: 'Insights',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    FloatingNavDestination(
      label: 'You',
      icon: Icons.palette_outlined,
      selectedIcon: Icons.palette_rounded,
    ),
  ];

  Future<void> _openCreateHabit({HabitTemplate? template}) async {
    final draft = await showAddHabitSheet(
      context,
      initialTemplate: template,
    );
    if (draft == null) return;
    await widget.controller.addHabit(
      title: draft.title,
      cue: draft.cue,
      bucket: draft.bucket,
      colorIndex: draft.colorIndex,
      shapeIndex: draft.shapeIndex,
      iconIndex: draft.iconIndex,
      targetPerDay: draft.targetPerDay,
      scheduledDays: draft.scheduledDays,
    );
    if (_selectedTab != 0 && mounted) {
      setState(() => _selectedTab = 0);
    }
  }

  Future<void> _openEditHabit(Habit habit) async {
    final draft = await showAddHabitSheet(context, existing: habit);
    if (draft == null) return;
    await widget.controller.updateHabit(
      habit.copyWith(
        title: draft.title,
        cue: draft.cue,
        bucket: draft.bucket,
        colorIndex: draft.colorIndex,
        shapeIndex: draft.shapeIndex,
        iconIndex: draft.iconIndex,
        targetPerDay: draft.targetPerDay,
        scheduledDays: draft.scheduledDays,
      ),
    );
  }

  Future<void> _openQuickTemplatePicker() async {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final chosen = await showModalBottomSheet<HabitTemplate>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Quick templates',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            ...HabitTemplate.presets.map((template) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    title: Text(template.title),
                    subtitle: Text(
                      '${template.bucket.label} · ${template.targetPerDay == 1 ? 'Once/day' : '${template.targetPerDay}/day'}',
                    ),
                    trailing: const Icon(Icons.add_circle_outline_rounded),
                    onTap: () => Navigator.of(sheetContext).pop(template),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    await _openCreateHabit(template: chosen);
  }

  void _openHabitDetail(Habit habit) {
    showHabitDetailSheet(
      context: context,
      controller: widget.controller,
      habitId: habit.id,
      onEdit: () => _openEditHabit(habit),
      onDelete: () => _confirmDelete(habit),
    );
  }

  Future<void> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('Remove "${habit.title}" and its streak history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _deleteWithUndo(habit);
  }

  Future<void> _deleteWithUndo(Habit habit) async {
    final result = await widget.controller.deleteHabit(habit.id);
    if (result == null || !mounted) return;
    final (removed, index) = result;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 94),
          content: Text('Deleted "${removed.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.controller.restoreHabit(removed, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final bottomInset = MediaQuery.of(context).padding.bottom;
        final pages = [
          TodayScreen(
            controller: controller,
            onAddHabit: _openCreateHabit,
            onOpenHabitDetail: _openHabitDetail,
            onDeleteHabit: _deleteWithUndo,
          ),
          CalendarScreen(controller: controller),
          InsightsScreen(controller: controller),
          SettingsScreen(controller: controller),
        ];

        return PopScope(
          canPop: !_fabMenuOpen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _fabMenuOpen) {
              setState(() => _fabMenuOpen = false);
            }
          },
          child: Scaffold(
            body: controller.isLoading
                ? Center(
                    child: LoadingIndicator.contained(),
                  )
                : Stack(
                    children: [
                      RefreshIndicator(
                        onRefresh: controller.load,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: KeyedSubtree(
                            key: ValueKey(_selectedTab),
                            child: pages[_selectedTab],
                          ),
                        ),
                      ),

                      // Confetti celebration burst when hitting 100%
                      Positioned.fill(
                        child: CelebrationOverlay(
                          triggerToken: controller.celebrationToken,
                        ),
                      ),

                      // Expandable FAB menu overlay
                      if (_fabMenuOpen)
                        ExpressiveFabMenuOverlay(
                          onDismiss: () => setState(() => _fabMenuOpen = false),
                          actions: [
                            FabMenuAction(
                              label: 'New habit',
                              icon: Icons.add_task_rounded,
                              onPressed: _openCreateHabit,
                            ),
                            FabMenuAction(
                              label: 'From template',
                              icon: Icons.auto_awesome_rounded,
                              onPressed: _openQuickTemplatePicker,
                            ),
                            FabMenuAction(
                              label: 'Load demo history',
                              icon: Icons.auto_graph_rounded,
                              onPressed: () async {
                                await controller.loadSampleHistory();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    margin: EdgeInsets.fromLTRB(16, 0, 16, 94),
                                    content: Text('Loaded 28-day sample history'),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                      // Signature M3 Expressive Floating Nav Toolbar + FAB Menu
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 18 + bottomInset,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: FloatingNavToolbar(
                                destinations: _destinations,
                                selectedIndex: _selectedTab,
                                onSelected: (index) {
                                  controller.hapticSelection();
                                  setState(() {
                                    _selectedTab = index;
                                    _fabMenuOpen = false;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            ExpressiveFabMenuButton(
                              expanded: _fabMenuOpen,
                              onToggle: () {
                                controller.hapticSelection();
                                setState(() => _fabMenuOpen = !_fabMenuOpen);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

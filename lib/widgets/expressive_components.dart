import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/habit_palette.dart';

/// Smoothly morphs between any two official [MaterialShapes] polygons using
/// [MaterialShapeBorder] and M3 Expressive spring-like timing.
class MorphingShapeBadge extends StatelessWidget {
  const MorphingShapeBadge({
    super.key,
    required this.polygon,
    required this.color,
    this.size = 48,
    this.child,
    this.borderSide = BorderSide.none,
    this.duration = const Duration(milliseconds: 420),
    this.rotationRadians = 0,
  });

  final RoundedPolygon polygon;
  final Color color;
  final double size;
  final Widget? child;
  final BorderSide borderSide;
  final Duration duration;
  final double rotationRadians;

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: rotationRadians / (math.pi * 2),
      duration: duration,
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutBack,
        width: size,
        height: size,
        decoration: ShapeDecoration(
          color: color,
          shape: MaterialShapeBorder(
            shape: polygon,
            side: borderSide,
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}

/// Applies M3 Expressive spring press feedback driven by official [Springs].
class SpringPress extends StatefulWidget {
  const SpringPress({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.94,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;

  @override
  State<SpringPress> createState() => _SpringPressState();
}

class _SpringPressState extends State<SpringPress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  void _animateTo(double target) {
    final simulation = SpringSimulation(
      Springs.expressiveFastSpatial,
      _controller.value,
      target,
      0.0,
    );
    _controller.animateWith(simulation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: widget.onTap == null ? null : (_) => _animateTo(widget.pressedScale),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              _animateTo(1.0);
              widget.onTap?.call();
            },
      onTapCancel: widget.onTap == null ? null : () => _animateTo(1.0),
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: _controller.value.clamp(0.84, 1.08),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

class ConnectedGroupItem<T> {
  const ConnectedGroupItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Material 3 Expressive connected toggle button group: items sit 3dp apart
/// with rounded outer edges and tight inner edges; the selected item morphs
/// into a full pill.
class ConnectedButtonGroup<T> extends StatelessWidget {
  const ConnectedButtonGroup({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.height = 44,
    this.compact = false,
  });

  final List<ConnectedGroupItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: List.generate(items.length, (index) {
        final item = items[index];
        final isSelected = item.value == selectedValue;
        final isFirst = index == 0;
        final isLast = index == items.length - 1;

        final radius = isSelected
            ? BorderRadius.circular(ExpressiveRadius.full)
            : BorderRadius.horizontal(
                left: Radius.circular(
                  isFirst ? ExpressiveRadius.full : ExpressiveRadius.sm,
                ),
                right: Radius.circular(
                  isLast ? ExpressiveRadius.full : ExpressiveRadius.sm,
                ),
              );

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : ExpressiveRadius.groupGap),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: item.label,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                height: height,
                decoration: BoxDecoration(
                  color: isSelected
                      ? scheme.secondaryContainer
                      : scheme.surfaceContainerHigh,
                  borderRadius: radius,
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: radius,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelected(item.value),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 6 : 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.icon != null) ...[
                            Icon(
                              item.icon,
                              size: compact ? 15 : 17,
                              color: isSelected
                                  ? scheme.onSecondaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                            if (!compact || items.length <= 3)
                              const SizedBox(width: 5),
                          ],
                          Flexible(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (isSelected
                                      ? textTheme.labelLargeEmphasized
                                      : textTheme.labelMedium)
                                  ?.copyWith(
                                color: isSelected
                                    ? scheme.onSecondaryContainer
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class FloatingNavDestination {
  const FloatingNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Signature M3 Expressive floating horizontal pill navigation toolbar.
class FloatingNavToolbar extends StatelessWidget {
  const FloatingNavToolbar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<FloatingNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(ExpressiveRadius.full),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(destinations.length, (index) {
          final dest = destinations[index];
          final selected = index == selectedIndex;
          return Semantics(
            button: true,
            selected: selected,
            label: dest.label,
            child: InkWell(
              borderRadius: BorderRadius.circular(ExpressiveRadius.full),
              onTap: () => onSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                height: 50,
                padding: EdgeInsets.symmetric(
                  horizontal: selected ? 13 : 10,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? dest.selectedIcon : dest.icon,
                      size: 21,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: selected
                          ? Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: Text(
                                dest.label,
                                maxLines: 1,
                                softWrap: false,
                                style: textTheme.labelMediumEmphasized?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class FabMenuAction {
  const FabMenuAction({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

/// Material 3 Expressive expandable FAB menu button.
class ExpressiveFabMenuButton extends StatelessWidget {
  const ExpressiveFabMenuButton({
    super.key,
    required this.expanded,
    required this.onToggle,
    this.heroTooltip = 'Quick actions',
  });

  final bool expanded;
  final VoidCallback onToggle;
  final String heroTooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: heroTooltip,
      child: Material(
        color: expanded ? scheme.primary : scheme.primaryContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            expanded ? ExpressiveRadius.full : ExpressiveRadius.lgIncreased,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              expanded ? ExpressiveRadius.full : ExpressiveRadius.lgIncreased,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.16),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(
              expanded ? ExpressiveRadius.full : ExpressiveRadius.lgIncreased,
            ),
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: expanded ? scheme.primary : scheme.primaryContainer,
                borderRadius: BorderRadius.circular(
                  expanded ? ExpressiveRadius.full : ExpressiveRadius.lgIncreased,
                ),
              ),
              child: AnimatedRotation(
                turns: expanded ? 0.125 : 0.0,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                child: Icon(
                  Icons.add_rounded,
                  size: 28,
                  color: expanded
                      ? scheme.onPrimary
                      : scheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Overlay stack of M3 Expressive pill menu actions revealed by the FAB menu.
class ExpressiveFabMenuOverlay extends StatelessWidget {
  const ExpressiveFabMenuOverlay({
    super.key,
    required this.actions,
    required this.onDismiss,
  });

  final List<FabMenuAction> actions;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onDismiss,
            child: Container(
              color: scheme.scrim.withValues(alpha: 0.32),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 100 + MediaQuery.of(context).padding.bottom,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: List.generate(actions.length, (index) {
              final action = actions[index];
              final delay = (actions.length - 1 - index) * 45;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 260 + delay),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, (1 - value) * 24),
                    child: Transform.scale(
                      scale: 0.8 + 0.2 * value,
                      alignment: Alignment.centerRight,
                      child: Opacity(
                        opacity: value.clamp(0.0, 1.0),
                        child: child,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                    elevation: 2,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(ExpressiveRadius.full),
                      onTap: () {
                        onDismiss();
                        action.onPressed();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              action.icon,
                              size: 20,
                              color: scheme.onSecondaryContainer,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              action.label,
                              style: textTheme.labelLargeEmphasized?.copyWith(
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

/// Joyful, lightweight M3 Expressive celebration burst when hitting 100%.
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    super.key,
    required this.triggerToken,
  });

  final int triggerToken;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _lastToken = 0;

  @override
  void initState() {
    super.initState();
    _lastToken = widget.triggerToken;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
  }

  @override
  void didUpdateWidget(CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerToken != _lastToken) {
      _lastToken = widget.triggerToken;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = [
      scheme.primary,
      scheme.tertiary,
      scheme.secondary,
      scheme.primaryContainer,
      scheme.tertiaryContainer,
    ];

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!_controller.isAnimating) return const SizedBox.shrink();
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
              progress: _controller.value,
              colors: palette,
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.colors,
  });

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 26;
    final origin = Offset(size.width / 2, size.height * 0.22);
    final fade = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);

    for (var i = 0; i < count; i++) {
      final seed = i * 2.3999632; // Golden angle scatter
      final speed = 130.0 + (i % 5) * 48.0;
      final angle = -math.pi / 2 + math.cos(seed) * 1.35;
      final dx = math.cos(angle) * speed * progress;
      final dy = math.sin(angle) * speed * progress + 260.0 * progress * progress;
      final pos = origin + Offset(dx, dy);
      final color = colors[i % colors.length].withValues(alpha: fade * 0.92);
      final paint = Paint()..color = color;

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(seed + progress * 6.0 * (i.isEven ? 1 : -1));
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 5.5, paint);
      } else if (i % 3 == 1) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 12, height: 6),
            const Radius.circular(3),
          ),
          paint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 9, height: 9),
            const Radius.circular(2.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

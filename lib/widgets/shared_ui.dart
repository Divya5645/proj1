import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_core.dart';

/// Editorial BiteBreak brand mark and wordmark.
class BiteBreakLogo extends StatelessWidget {
  const BiteBreakLogo({
    super.key,
    this.showTagline = false,
    this.inverted = false,
    this.compact = false,
  });

  final bool showTagline;
  final bool inverted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textColor = inverted ? AppColors.warmWhite : AppColors.nearBlack;
    final subColor = inverted
        ? AppColors.warmWhite.withValues(alpha: 0.78)
        : AppColors.deepEarthBrown;
    final badgeBg = inverted ? AppColors.warmWhite : AppColors.deepBurgundy;
    final badgeFg = inverted ? AppColors.deepBurgundy : AppColors.warmWhite;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 34 : 38,
          height: compact ? 34 : 38,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(11),
          ),
          child: CustomPaint(painter: _MonogramPainter(color: badgeFg)),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Bite',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: compact ? 19 : 22,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        letterSpacing: -0.4,
                      ),
                    ),
                    TextSpan(
                      text: 'Break',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: compact ? 19 : 22,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                        color: inverted
                            ? AppColors.taupeLight
                            : AppColors.deepBurgundy,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (showTagline)
                Text(
                  'Good food. Better breaks.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: subColor,
                    letterSpacing: 0.2,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonogramPainter extends CustomPainter {
  const _MonogramPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final arch = Path()
      ..moveTo(w * 0.24, h * 0.64)
      ..cubicTo(w * 0.24, h * 0.34, w * 0.76, h * 0.34, w * 0.76, h * 0.64);
    canvas.drawPath(arch, stroke);
    canvas.drawLine(
      Offset(w * 0.19, h * 0.68),
      Offset(w * 0.81, h * 0.68),
      stroke,
    );
    canvas.drawCircle(Offset(w * 0.5, h * 0.27), 2.1, fill);
  }

  @override
  bool shouldRepaint(covariant _MonogramPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Smooth one-shot entrance reveal animation respecting reduced-motion settings.
class RevealAnimation extends StatefulWidget {
  const RevealAnimation({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
    this.offsetY = 16,
    this.reducedMotion = false,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final bool reducedMotion;

  @override
  State<RevealAnimation> createState() => _RevealAnimationState();
}

class _RevealAnimationState extends State<RevealAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 100),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final disableAnimations =
        widget.reducedMotion || MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller.value = 1.0;
      return;
    }

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Interactive press-scale wrapper for tactile micro-interaction feedback.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: (_pressed && !reduced) ? widget.scaleDown : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Editorial section heading with optional eyebrow tag and trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.deepBurgundy,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                title,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontSize: 25,
                  height: 1.15,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(width: 12),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.deepBurgundy,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.deepBurgundy,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 15),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Animated filter pill for categories and budget brackets.
class CategoryChipPill extends StatelessWidget {
  const CategoryChipPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.deepBurgundy : AppColors.pureWarmCard,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: selected
                  ? AppColors.deepBurgundy
                  : AppColors.mutedTaupe.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: selected
                      ? AppColors.warmWhite
                      : AppColors.deepEarthBrown,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.warmWhite : AppColors.nearBlack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared multi-column responsive grid with equal-width rows (avoids GridView clipping).
class ResponsiveCardGrid extends StatelessWidget {
  const ResponsiveCardGrid({
    super.key,
    required this.columns,
    required this.spacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1) SizedBox(height: spacing),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (int i = 0; i < children.length; i += columns) {
      final rowChildren = <Widget>[];
      for (int c = 0; c < columns; c++) {
        if (c > 0) rowChildren.add(SizedBox(width: spacing));
        final idx = i + c;
        rowChildren.add(
          Expanded(
            child: idx < children.length ? children[idx] : const SizedBox(),
          ),
        );
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
      if (i + columns < children.length) {
        rows.add(SizedBox(height: spacing));
      }
    }
    return Column(children: rows);
  }
}

/// Shared adaptive sheet shell: docks bottom on mobile, centered dialog on tablet/desktop.
class ModalSheetShell extends StatelessWidget {
  const ModalSheetShell({
    super.key,
    required this.child,
    this.maxWidthDesktop = 580,
    this.maxHeightFactor = 0.9,
  });

  final Widget child;
  final double maxWidthDesktop;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width > 700;
    return Align(
      alignment: isWide ? Alignment.center : Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isWide ? maxWidthDesktop : size.width,
          maxHeight: size.height * maxHeightFactor,
        ),
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: isWide ? 20 : 0,
            vertical: isWide ? 20 : 0,
          ),
          decoration: BoxDecoration(
            color: AppColors.warmWhite,
            borderRadius: isWide
                ? BorderRadius.circular(26)
                : const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}

/// Shared empty state card for filtered menus, orders, and saved items.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.search_off_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mutedTaupe.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: AppColors.deepEarthBrown),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Animated shopping-bag icon that gently bounces whenever [bumpTick] increments.
class CartBounceIcon extends StatefulWidget {
  const CartBounceIcon({
    super.key,
    required this.bumpTick,
    required this.color,
  });

  final int bumpTick;
  final Color color;

  @override
  State<CartBounceIcon> createState() => _CartBounceIconState();
}

class _CartBounceIconState extends State<CartBounceIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scale = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.24), weight: 45),
        TweenSequenceItem(tween: Tween(begin: 1.24, end: 1.0), weight: 55),
      ],
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void didUpdateWidget(covariant CartBounceIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bumpTick != oldWidget.bumpTick &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Icon(Icons.shopping_bag_outlined, size: 20, color: widget.color),
    );
  }
}

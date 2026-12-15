import 'package:material_ui/material_ui.dart';

import '../core/app_core.dart';
import '../data/mock_data.dart';
import '../services/app_state.dart';
import 'shared_ui.dart';

/// Standard Vegetarian / Non-Vegetarian square indicator.
class VegIndicator extends StatelessWidget {
  const VegIndicator({super.key, required this.isVeg, this.size = 14});

  final bool isVeg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? AppColors.vegGreen : AppColors.nonVegRed;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2.4),
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(color: color, width: 1.3),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// Editorial dish card with hover elevation, subtle image zoom, smart tags,
/// and inline add-to-cart / quantity stepper.
class FoodCard extends StatefulWidget {
  const FoodCard({
    super.key,
    required this.food,
    required this.quantity,
    required this.isFavourite,
    required this.onTap,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
    required this.onToggleFavourite,
  });

  final FoodItem food;
  final int quantity;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onToggleFavourite;

  @override
  State<FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends State<FoodCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final food = widget.food;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: AppColors.pureWarmCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? AppColors.mutedTaupe
                  : AppColors.mutedTaupe.withValues(alpha: 0.35),
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: AppColors.nearBlack.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppColors.nearBlack.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: (_hovered && !reduced) ? 1.045 : 1.0,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      child: Image.asset(
                        food.imageAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: AppColors.surfaceSubtle,
                          child: const Icon(
                            Icons.restaurant_rounded,
                            size: 36,
                            color: AppColors.mutedTaupe,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.nearBlack.withValues(alpha: 0.25),
                              Colors.transparent,
                              AppColors.nearBlack.withValues(alpha: 0.14),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Wrap(
                        spacing: 6,
                        children: [
                          _PhotoPill(
                            icon: Icons.schedule_rounded,
                            label: '~${food.prepMinutes} min',
                          ),
                          if (food.isJainFriendly)
                            const _PhotoPill(
                              label: 'Jain',
                              accent: AppColors.jainGold,
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: AppColors.pureWarmCard.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: widget.onToggleFavourite,
                          customBorder: const CircleBorder(),
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                widget.isFavourite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey(widget.isFavourite),
                                size: 17,
                                color: widget.isFavourite
                                    ? AppColors.deepBurgundy
                                    : AppColors.nearBlack,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!food.isAvailable)
                      Positioned.fill(
                        child: Container(
                          color: AppColors.nearBlack.withValues(alpha: 0.45),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warmWhite,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              'Available from 6:00 PM',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.nearBlack,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        VegIndicator(isVeg: food.isVeg),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            food.canteenName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.deepEarthBrown,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.amberSpice,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          food.rating.toStringAsFixed(1),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.nearBlack,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      food.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      food.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.35,
                        color: AppColors.deepEarthBrown.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '₹${food.priceInr}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                            if (food.isValueCombo)
                              Text(
                                'Value Combo',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.deepBurgundy,
                                  fontSize: 10.5,
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: !food.isAvailable
                              ? Container(
                                  key: const ValueKey('closed'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSubtle,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '6 PM',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                )
                              : widget.quantity == 0
                              ? FilledButton.icon(
                                  key: const ValueKey('add'),
                                  onPressed: widget.onAdd,
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 9,
                                    ),
                                    minimumSize: const Size(0, 36),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.add_rounded, size: 17),
                                  label: const Text('Add'),
                                )
                              : Container(
                                  key: const ValueKey('stepper'),
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.deepBurgundy,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _StepperBtn(
                                        icon: Icons.remove_rounded,
                                        onTap: widget.onDecrement,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                        child: Text(
                                          '${widget.quantity}',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                color: AppColors.warmWhite,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      _StepperBtn(
                                        icon: Icons.add_rounded,
                                        onTap: widget.onIncrement,
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperBtn extends StatelessWidget {
  const _StepperBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        child: Icon(icon, size: 16, color: AppColors.warmWhite),
      ),
    );
  }
}

class _PhotoPill extends StatelessWidget {
  const _PhotoPill({required this.label, this.icon, this.accent});
  final String label;
  final IconData? icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: accent ?? AppColors.deepBurgundy),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: accent ?? AppColors.nearBlack,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens Smart Food Information bottom sheet with allergen disclaimer.
Future<void> showFoodDetailSheet(
  BuildContext context, {
  required FoodItem food,
  required int initialQuantity,
  required VoidCallback onAdd,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _FoodDetailModal(food: food, onAdd: onAdd),
  );
}

class _FoodDetailModal extends StatelessWidget {
  const _FoodDetailModal({required this.food, required this.onAdd});

  final FoodItem food;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ModalSheetShell(
      maxHeightFactor: 0.88,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(food.imageAsset, fit: BoxFit.cover),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: IconButton.filled(
                      onPressed: () => Navigator.of(context).pop(),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.pureWarmCard.withValues(
                          alpha: 0.92,
                        ),
                        foregroundColor: AppColors.nearBlack,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VegIndicator(isVeg: food.isVeg, size: 15),
                          const SizedBox(width: 6),
                          Text(
                            food.isVeg ? 'Pure Veg' : 'Contains Egg',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: food.isVeg
                                  ? AppColors.vegGreen
                                  : AppColors.nonVegRed,
                            ),
                          ),
                        ],
                      ),
                      if (food.isJainFriendly)
                        const _SmartTag(
                          icon: Icons.eco_outlined,
                          label: 'Jain-friendly option',
                          color: AppColors.jainGold,
                        ),
                      _SmartTag(
                        icon: Icons.local_fire_department_outlined,
                        label: 'Spice: ${food.spiceLevel.label}',
                        color: AppColors.amberSpice,
                      ),
                      _SmartTag(
                        icon: food.isAvailable
                            ? Icons.check_circle_outline_rounded
                            : Icons.schedule_rounded,
                        label: food.isAvailable
                            ? 'Available now'
                            : 'Opens 6:00 PM',
                        color: food.isAvailable
                            ? AppColors.openEmerald
                            : AppColors.closedMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    food.name,
                    style: theme.textTheme.displaySmall?.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${food.canteenName} • ${food.servingNote} • ~${food.calories} kcal',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.deepEarthBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(food.description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.pureWarmCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.mutedTaupe.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 18,
                              color: AppColors.deepBurgundy,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Estimated prep: ~${food.prepMinutes} min (+2 min counter handoff)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: AppColors.deepEarthBrown,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    food.allergens.isEmpty
                                        ? 'Common allergens: None listed in sample menu'
                                        : 'Common allergens: ${food.allergens.join(', ')}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.nearBlack,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Demo food info only. Shared kitchen surfaces may contain traces; please verify allergies at the counter.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Item price', style: theme.textTheme.bodySmall),
                          Text(
                            '₹${food.priceInr}',
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontSize: 24,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: FilledButton(
                          onPressed: food.isAvailable
                              ? () {
                                  onAdd();
                                  Navigator.of(context).pop();
                                }
                              : null,
                          child: Text(
                            food.isAvailable
                                ? 'Add to break bag • ₹${food.priceInr}'
                                : 'Available at 6:00 PM',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmartTag extends StatelessWidget {
  const _SmartTag({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Editorial canteen discovery card for "Around your campus".
class CanteenCard extends StatefulWidget {
  const CanteenCard({
    super.key,
    required this.canteen,
    required this.onViewMenu,
    this.isSelected = false,
  });

  final Canteen canteen;
  final VoidCallback onViewMenu;
  final bool isSelected;

  @override
  State<CanteenCard> createState() => _CanteenCardState();
}

class _CanteenCardState extends State<CanteenCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canteen = widget.canteen;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: AppColors.pureWarmCard,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: widget.isSelected
                ? AppColors.deepBurgundy
                : (_hovered
                      ? AppColors.mutedTaupe
                      : AppColors.mutedTaupe.withValues(alpha: 0.35)),
            width: widget.isSelected ? 1.6 : 1,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: AppColors.nearBlack.withValues(alpha: 0.08),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ]
              : [],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedScale(
                    scale: (_hovered && !reduced) ? 1.04 : 1.0,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    child: Image.asset(canteen.imageAsset, fit: BoxFit.cover),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.nearBlack.withValues(alpha: 0.15),
                            Colors.transparent,
                            AppColors.nearBlack.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: canteen.isOpen
                            ? AppColors.openEmerald
                            : AppColors.nearBlack.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: canteen.isOpen
                                  ? const Color(0xFF8FF7B1)
                                  : AppColors.taupeLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            canteen.isOpen ? 'Open now' : 'Closed • Opens 6 PM',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.warmWhite,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 14,
                    right: 14,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            canteen.locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.warmWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.pureWarmCard.withValues(
                              alpha: 0.94,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppColors.amberSpice,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                canteen.rating.toStringAsFixed(1),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.nearBlack,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    canteen.name,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    canteen.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetaChip(
                        icon: Icons.schedule_rounded,
                        label: '~${canteen.waitMinutes} min wait',
                      ),
                      _MetaChip(
                        icon: Icons.currency_rupee_rounded,
                        label: canteen.priceRange.replaceAll('₹', ''),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: widget.onViewMenu,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.deepBurgundy,
                        side: BorderSide(
                          color: AppColors.deepBurgundy.withValues(alpha: 0.45),
                        ),
                      ),
                      child: const Text('View menu'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: AppColors.deepEarthBrown),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.nearBlack,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Deterministic mock QR-style Digital Pickup Pass for confirmed demo orders.
class DigitalPickupPass extends StatelessWidget {
  const DigitalPickupPass({
    super.key,
    required this.order,
    this.compact = false,
  });

  final BiteOrder order;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mutedTaupe.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: AppColors.nearBlack.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            color: AppColors.deepBurgundy,
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmWhite.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'FRONTEND DEMO PICKUP PASS',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.warmWhite,
                          letterSpacing: 0.8,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.orderCode,
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: AppColors.warmWhite,
                        fontSize: 30,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.stage.title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.deepBurgundy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _TicketNotchDivider(),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, compact ? 16 : 22),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: compact ? 88 : 112,
                      height: compact ? 88 : 112,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.mutedTaupe.withValues(alpha: 0.45),
                        ),
                      ),
                      child: CustomPaint(
                        painter: _MockQrPainter(seed: order.orderCode),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PassField(
                            label: 'CANTEEN COUNTER',
                            value: order.canteenName,
                          ),
                          const SizedBox(height: 10),
                          _PassField(
                            label: 'PICKUP SLOT',
                            value: order.pickupSlot,
                          ),
                          const SizedBox(height: 10),
                          _PassField(
                            label: 'ITEMS & DEMO TOTAL',
                            value:
                                '${order.totalItemCount} item${order.totalItemCount == 1 ? '' : 's'} • ₹${order.totalInr}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warmWhite,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Demo verification token • Show this pass at the express pickup counter (no real payment or backend scan).',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                    textAlign: TextAlign.center,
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

class _PassField extends StatelessWidget {
  const _PassField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            letterSpacing: 0.9,
            color: AppColors.deepEarthBrown,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _TicketNotchDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = (constraints.maxWidth / 10).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    count,
                    (_) => Container(
                      width: 5,
                      height: 1.4,
                      color: AppColors.mutedTaupe.withValues(alpha: 0.55),
                    ),
                  ),
                );
              },
            ),
          ),
          const Positioned(
            left: -9,
            child: CircleAvatar(
              radius: 9,
              backgroundColor: AppColors.warmWhite,
            ),
          ),
          const Positioned(
            right: -9,
            child: CircleAvatar(
              radius: 9,
              backgroundColor: AppColors.warmWhite,
            ),
          ),
        ],
      ),
    );
  }
}

class _MockQrPainter extends CustomPainter {
  const _MockQrPainter({required this.seed});
  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 15;
    final cell = size.width / grid;
    final paint = Paint()..color = AppColors.nearBlack;
    final accentPaint = Paint()..color = AppColors.deepBurgundy;

    void drawFinder(int ox, int oy) {
      for (int y = 0; y < 5; y++) {
        for (int x = 0; x < 5; x++) {
          final isBorder = x == 0 || y == 0 || x == 4 || y == 4;
          final isCenter = x == 2 && y == 2;
          if (isBorder || isCenter) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(
                  (ox + x) * cell + 0.4,
                  (oy + y) * cell + 0.4,
                  cell - 0.8,
                  cell - 0.8,
                ),
                const Radius.circular(1.2),
              ),
              isCenter ? accentPaint : paint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(grid - 5, 0);
    drawFinder(0, grid - 5);

    var hash = seed.codeUnits.fold<int>(17, (acc, c) => acc * 31 + c);
    for (int y = 0; y < grid; y++) {
      for (int x = 0; x < grid; x++) {
        final inTopLeft = x < 6 && y < 6;
        final inTopRight = x >= grid - 6 && y < 6;
        final inBottomLeft = x < 6 && y >= grid - 6;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        hash = (hash * 1103515245 + 12345) & 0x7fffffff;
        if ((hash % 11) < 5) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                x * cell + 0.5,
                y * cell + 0.5,
                cell - 1.0,
                cell - 1.0,
              ),
              const Radius.circular(1),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MockQrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}

/// Opens the functional local cart sheet with pickup canteen/slot selection.
Future<void> showCartSheet(
  BuildContext context, {
  required AppState appState,
  required VoidCallback onViewLiveTracking,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>
        _CartSheet(appState: appState, onViewLiveTracking: onViewLiveTracking),
  );
}

class _CartSheet extends StatefulWidget {
  const _CartSheet({required this.appState, required this.onViewLiveTracking});

  final AppState appState;
  final VoidCallback onViewLiveTracking;

  @override
  State<_CartSheet> createState() => _CartSheetState();
}

class _CartSheetState extends State<_CartSheet> {
  BiteOrder? _confirmedOrder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final state = widget.appState;
        return ModalSheetShell(
          maxWidthDesktop: 560,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            child: _confirmedOrder != null
                ? _OrderConfirmationView(
                    key: const ValueKey('confirmed'),
                    order: _confirmedOrder!,
                    onTrackOrder: () {
                      Navigator.of(context).pop();
                      widget.onViewLiveTracking();
                    },
                    onDone: () => Navigator.of(context).pop(),
                  )
                : state.cartItems.isEmpty
                ? _EmptyCartView(
                    key: const ValueKey('empty'),
                    onBrowse: () {
                      Navigator.of(context).pop();
                      state.setTabIndex(1);
                    },
                  )
                : _PopulatedCartView(
                    key: const ValueKey('populated'),
                    state: state,
                    onConfirm: () {
                      final order = state.placeDemoOrder();
                      setState(() => _confirmedOrder = order);
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Your break bag',
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              color: AppColors.burgundyTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 34,
              color: AppColors.deepBurgundy,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Nothing in your bag yet',
            style: theme.textTheme.displaySmall?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a masala dosa, kulhad chai, or grain bowl before the lecture bell rings.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onBrowse,
              child: const Text('Explore campus menu'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopulatedCartView extends StatelessWidget {
  const _PopulatedCartView({
    super.key,
    required this.state,
    required this.onConfirm,
  });

  final AppState state;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final openCanteens = MockData.canteens.where((c) => c.isOpen).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your break bag',
                      style: theme.textTheme.headlineMedium,
                    ),
                    Text(
                      '${state.cartItemCount} item${state.cartItemCount == 1 ? '' : 's'} • Zero pickup fees',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...state.cartItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.pureWarmCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.mutedTaupe.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              item.food.imageAsset,
                              width: 62,
                              height: 62,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.food.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.food.canteenName} • ~${item.food.prepMinutes} min',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '₹${item.lineTotalInr}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.deepBurgundy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    state.removeFromCart(item.food.id),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.deepEarthBrown,
                                ),
                                tooltip: 'Remove item',
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.warmWhite,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.mutedTaupe.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () =>
                                          state.decrementFromCart(item.food.id),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.remove_rounded,
                                          size: 15,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        '${item.quantity}',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: AppColors.nearBlack,
                                            ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => state.addToCart(item.food),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.add_rounded,
                                          size: 15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Pickup canteen', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: openCanteens.map((canteen) {
                    final selected =
                        state.selectedPickupCanteenId == canteen.id;
                    return ChoiceChip(
                      label: Text('${canteen.name} (~${canteen.waitMinutes}m)'),
                      selected: selected,
                      selectedColor: AppColors.deepBurgundy,
                      backgroundColor: AppColors.pureWarmCard,
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: selected
                            ? AppColors.warmWhite
                            : AppColors.nearBlack,
                      ),
                      onSelected: (_) => state.setPickupCanteen(canteen.id),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text('Pickup time slot', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MockData.pickupSlots.map((slot) {
                    final selected = state.selectedPickupSlot == slot;
                    return ChoiceChip(
                      label: Text(slot),
                      selected: selected,
                      selectedColor: AppColors.deepBurgundy,
                      backgroundColor: AppColors.pureWarmCard,
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: selected
                            ? AppColors.warmWhite
                            : AppColors.nearBlack,
                      ),
                      onSelected: (_) => state.setPickupSlot(slot),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.pureWarmCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.mutedTaupe.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      _BillRow(
                        label: 'Subtotal',
                        value: '₹${state.cartSubtotalInr}',
                      ),
                      const SizedBox(height: 6),
                      const _BillRow(
                        label: 'Campus self-pickup fee',
                        value: '₹0',
                      ),
                      const Divider(height: 18),
                      _BillRow(
                        label: 'Demo total',
                        value: '₹${state.cartTotalInr}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: BoxDecoration(
            color: AppColors.pureWarmCard,
            border: Border(
              top: BorderSide(
                color: AppColors.mutedTaupe.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onConfirm,
                icon: const Icon(Icons.qr_code_2_rounded, size: 19),
                label: Text('Confirm Demo Order • ₹${state.cartTotalInr}'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: bold
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: bold
              ? theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.deepBurgundy,
                  fontWeight: FontWeight.w700,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.nearBlack,
                  fontWeight: FontWeight.w600,
                ),
        ),
      ],
    );
  }
}

class _OrderConfirmationView extends StatelessWidget {
  const _OrderConfirmationView({
    super.key,
    required this.order,
    required this.onTrackOrder,
    required this.onDone,
  });

  final BiteOrder order;
  final VoidCallback onTrackOrder;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.6, end: 1.0),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.openEmerald,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.warmWhite,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Demo order confirmed!',
                  style: theme.textTheme.displaySmall?.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your Digital Pickup Pass is ready. No real payment was charged.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                DigitalPickupPass(order: order, compact: true),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          decoration: BoxDecoration(
            color: AppColors.pureWarmCard,
            border: Border(
              top: BorderSide(
                color: AppColors.mutedTaupe.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDone,
                    child: const Text('Keep browsing'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onTrackOrder,
                    child: const Text('Track live status'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

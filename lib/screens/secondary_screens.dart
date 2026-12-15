import 'package:material_ui/material_ui.dart';

import '../core/app_core.dart';
import '../data/mock_data.dart';
import '../services/app_state.dart';
import '../widgets/food_and_order_widgets.dart';
import '../widgets/shared_ui.dart';

/// Full Explore screen combining search, categories, dietary/budget filters,
/// canteen discovery, and all available campus dishes.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.appState.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final theme = Theme.of(context);
    final foods = state.filteredFoods;
    final canteens = state.filteredCanteens;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pad = width >= 1024 ? 36.0 : (width >= 680 ? 24.0 : 18.0);
        final foodCols = width >= 1120 ? 3 : (width >= 640 ? 2 : 1);
        final canteenCols = width >= 960 ? 2 : 1;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                pad,
                22,
                pad,
                width < 720 && state.cartItemCount > 0 ? 104 : 36,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore Campus Food',
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontSize: width < 640 ? 28 : 34,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Search across every campus counter, filter by budget or dietary need.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: state.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search dishes, canteens, or categories (e.g. momos, chai)...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.deepBurgundy,
                      ),
                      suffixIcon: state.searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                state.setSearchQuery('');
                              },
                              icon: const Icon(Icons.close_rounded, size: 19),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: FoodCategory.values.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChipPill(
                            label: cat.label,
                            selected: state.selectedCategory == cat,
                            onTap: () => state.setCategory(cat),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...BudgetFilter.values.map((budget) {
                        final active = state.selectedBudget == budget;
                        return FilterChip(
                          label: Text(budget.label),
                          selected: active,
                          selectedColor: AppColors.burgundyTint,
                          checkmarkColor: AppColors.deepBurgundy,
                          labelStyle: theme.textTheme.labelMedium?.copyWith(
                            color: active
                                ? AppColors.deepBurgundy
                                : AppColors.nearBlack,
                          ),
                          onSelected: (_) => state.setBudgetFilter(budget),
                        );
                      }),
                      FilterChip(
                        label: const Text('Pure Veg'),
                        selected: state.vegOnly,
                        selectedColor: AppColors.burgundyTint,
                        checkmarkColor: AppColors.vegGreen,
                        onSelected: (_) => state.toggleVegOnly(),
                      ),
                      FilterChip(
                        label: const Text('Jain-friendly'),
                        selected: state.jainOnly,
                        selectedColor: AppColors.burgundyTint,
                        checkmarkColor: AppColors.jainGold,
                        onSelected: (_) => state.toggleJainOnly(),
                      ),
                      if (state.selectedCanteenFilterId != null ||
                          state.searchQuery.isNotEmpty ||
                          state.selectedCategory != FoodCategory.all ||
                          state.selectedBudget != BudgetFilter.all ||
                          state.vegOnly ||
                          state.jainOnly)
                        ActionChip(
                          label: const Text('Clear all'),
                          onPressed: () {
                            _searchController.clear();
                            state.clearMenuFilters();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(
                    eyebrow: 'CANTEENS',
                    title: 'Pick a counter',
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChipPill(
                            label: 'All Canteens',
                            selected: state.selectedCanteenFilterId == null,
                            onTap: () => state.setCanteenFilter(null),
                          ),
                        ),
                        ...MockData.canteens.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CategoryChipPill(
                              label: c.name,
                              selected: state.selectedCanteenFilterId == c.id,
                              onTap: () => state.setCanteenFilter(c.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  SectionHeader(
                    eyebrow: '${foods.length} ITEMS AVAILABLE',
                    title: 'Campus menu',
                  ),
                  const SizedBox(height: 14),
                  if (foods.isEmpty)
                    EmptyStateCard(
                      title: 'No matching items found',
                      subtitle:
                          'Try clearing one of your budget or dietary filters.',
                      actionLabel: 'Reset filters',
                      onAction: () {
                        _searchController.clear();
                        state.clearMenuFilters();
                      },
                    )
                  else
                    ResponsiveCardGrid(
                      columns: foodCols,
                      spacing: 16,
                      children: foods.map((food) {
                        return FoodCard(
                          food: food,
                          quantity: state.quantityOf(food.id),
                          isFavourite: state.isFavourite(food.id),
                          onTap: () => showFoodDetailSheet(
                            context,
                            food: food,
                            initialQuantity: state.quantityOf(food.id),
                            onAdd: () => state.addToCart(food),
                          ),
                          onAdd: () => state.addToCart(food),
                          onIncrement: () => state.addToCart(food),
                          onDecrement: () => state.decrementFromCart(food.id),
                          onToggleFavourite: () =>
                              state.toggleFavourite(food.id),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 34),
                  const SectionHeader(
                    eyebrow: 'DIRECTORY',
                    title: 'All campus kitchens',
                  ),
                  const SizedBox(height: 14),
                  ResponsiveCardGrid(
                    columns: canteenCols,
                    spacing: 16,
                    children: canteens
                        .map(
                          (canteen) => CanteenCard(
                            canteen: canteen,
                            isSelected:
                                state.selectedCanteenFilterId == canteen.id,
                            onViewMenu: () =>
                                state.setCanteenFilter(canteen.id),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Orders screen showing active demo order, pickup pass, and 1-tap Reorder.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.appState,
    required this.onOpenCart,
    required this.onExplore,
  });

  final AppState appState;
  final VoidCallback onOpenCart;
  final VoidCallback onExplore;

  void _openTracking(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderTrackingScreen(appState: appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = appState.activeOrder;
    final past = appState.pastOrders;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pad = width >= 1024 ? 36.0 : (width >= 680 ? 24.0 : 18.0);
        final isWide = width >= 920;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                pad,
                22,
                pad,
                width < 720 && appState.cartItemCount > 0 ? 104 : 36,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Orders & Pickup Pass',
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontSize: width < 640 ? 28 : 34,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track your current canteen preparation and reorder past favourites in one tap.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  if (active != null) ...[
                    const SectionHeader(
                      eyebrow: 'CURRENT DEMO ORDER',
                      title: 'Active break pickup',
                    ),
                    const SizedBox(height: 12),
                    isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 11,
                                child: _ActiveOrderSummaryCard(
                                  order: active,
                                  onTrack: () => _openTracking(context),
                                  onAdvance: appState.advanceActiveOrderStage,
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                flex: 9,
                                child: DigitalPickupPass(
                                  order: active,
                                  compact: true,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              _ActiveOrderSummaryCard(
                                order: active,
                                onTrack: () => _openTracking(context),
                                onAdvance: appState.advanceActiveOrderStage,
                              ),
                              const SizedBox(height: 16),
                              DigitalPickupPass(order: active, compact: true),
                            ],
                          ),
                    const SizedBox(height: 32),
                  ] else ...[
                    EmptyStateCard(
                      icon: Icons.receipt_long_outlined,
                      title: 'No active orders right now',
                      subtitle: 'Place a demo order from the menu to generate a live tracker and pickup pass.',
                      actionLabel: 'Browse campus menu',
                      onAction: onExplore,
                    ),
                    const SizedBox(height: 28),
                  ],
                  const SectionHeader(
                    eyebrow: 'REORDER IN ONE TAP',
                    title: 'Previous orders',
                  ),
                  const SizedBox(height: 12),
                  ...past.map(
                    (order) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PastOrderCard(
                        order: order,
                        onReorder: () {
                          final added = appState.reorderPastOrder(order);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added $added item${added == 1 ? '' : 's'} from ${order.orderCode} to your break bag',
                              ),
                              action: SnackBarAction(
                                label: 'Open bag',
                                textColor: AppColors.taupeLight,
                                onPressed: onOpenCart,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActiveOrderSummaryCard extends StatelessWidget {
  const _ActiveOrderSummaryCard({
    required this.order,
    required this.onTrack,
    required this.onAdvance,
  });

  final BiteOrder order;
  final VoidCallback onTrack;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stages = OrderStage.values;
    final currentIdx = stages.indexOf(order.stage);
    final progress = (currentIdx + 1) / stages.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.mutedTaupe.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.orderCode,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.deepBurgundy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '• ${order.placedAtLabel}',
                style: theme.textTheme.bodySmall,
              ),
              const Spacer(),
              Text(
                '₹${order.totalInr}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            order.stage.title,
            style: theme.textTheme.displaySmall?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 3),
          Text(
            '${order.canteenName} • ${order.pickupSlot}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Container(
              height: 8,
              color: AppColors.surfaceSubtle,
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOutCubic,
                builder: (context, val, _) => FractionallySizedBox(
                  widthFactor: val,
                  child: Container(color: AppColors.deepBurgundy),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: order.items
                .map(
                  (i) => Chip(
                    label: Text('${i.quantity}× ${i.food.name}'),
                    backgroundColor: AppColors.warmWhite,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onTrack,
                  icon: const Icon(Icons.timeline_rounded, size: 18),
                  label: const Text('Live tracking'),
                ),
              ),
              if (currentIdx < stages.length - 1) ...[
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: onAdvance,
                  child: const Text('Next stage'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PastOrderCard extends StatelessWidget {
  const _PastOrderCard({required this.order, required this.onReorder});

  final BiteOrder order;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.mutedTaupe.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.burgundyTint,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: AppColors.deepBurgundy,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.canteenName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '₹${order.totalInr}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBurgundy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${order.orderCode} • ${order.placedAtLabel}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  order.items
                      .map((e) => '${e.quantity}× ${e.food.name}')
                      .join(', '),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.nearBlack,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onReorder,
                  icon: const Icon(Icons.replay_rounded, size: 17),
                  label: const Text('Reorder to bag'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dedicated Live Order Tracking screen featuring animated 4-stage progression.
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final order = appState.activeOrder;
        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Live Order Tracking')),
            body: const Center(child: Text('No active demo order found.')),
          );
        }

        final stages = OrderStage.values;
        final currentIdx = stages.indexOf(order.stage);
        final progress = (currentIdx + 1) / stages.length;

        return Scaffold(
          appBar: AppBar(title: Text('Tracking • ${order.orderCode}')),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 880;
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: constraints.maxWidth >= 680 ? 28 : 18,
                      vertical: 20,
                    ),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 11,
                                child: _TrackingTimelineCard(
                                  order: order,
                                  progress: progress,
                                  currentIdx: currentIdx,
                                  onAdvance: appState.advanceActiveOrderStage,
                                  onSelectStage: appState.setActiveOrderStage,
                                ),
                              ),
                              const SizedBox(width: 22),
                              Expanded(
                                flex: 9,
                                child: DigitalPickupPass(order: order),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _TrackingTimelineCard(
                                order: order,
                                progress: progress,
                                currentIdx: currentIdx,
                                onAdvance: appState.advanceActiveOrderStage,
                                onSelectStage: appState.setActiveOrderStage,
                              ),
                              const SizedBox(height: 20),
                              DigitalPickupPass(order: order),
                              const SizedBox(height: 24),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TrackingTimelineCard extends StatelessWidget {
  const _TrackingTimelineCard({
    required this.order,
    required this.progress,
    required this.currentIdx,
    required this.onAdvance,
    required this.onSelectStage,
  });

  final BiteOrder order;
  final double progress;
  final int currentIdx;
  final VoidCallback onAdvance;
  final ValueChanged<OrderStage> onSelectStage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stages = OrderStage.values;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.mutedTaupe.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.burgundyTint,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  'LIVE DEMO TRACKER',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.deepBurgundy,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Text(
                order.isScheduled
                    ? order.pickupSlot
                    : 'Est. ~${order.estimatedReadyMinutes} min',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.deepBurgundy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Text(
              order.stage.title,
              key: ValueKey(order.stage),
              style: theme.textTheme.displaySmall?.copyWith(fontSize: 28),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${order.canteenName} • ${order.stage.subtitle}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Container(
              height: 10,
              color: AppColors.surfaceSubtle,
              alignment: Alignment.centerLeft,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    widthFactor: value,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.deepBurgundy,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 22),
          ...List.generate(stages.length, (i) {
            final stage = stages[i];
            final reached = i <= currentIdx;
            final isCurrent = i == currentIdx;
            return InkWell(
              onTap: () => onSelectStage(stage),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: reached
                            ? AppColors.deepBurgundy
                            : AppColors.surfaceSubtle,
                        shape: BoxShape.circle,
                        border: isCurrent
                            ? Border.all(color: AppColors.mutedTaupe, width: 3)
                            : null,
                      ),
                      child: Icon(
                        reached ? Icons.check_rounded : Icons.circle_outlined,
                        size: 14,
                        color: reached
                            ? AppColors.warmWhite
                            : AppColors.deepEarthBrown,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stage.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: isCurrent
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: reached
                                  ? AppColors.nearBlack
                                  : AppColors.deepEarthBrown,
                            ),
                          ),
                          Text(
                            stage.subtitle,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.burgundyTint,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          'Now',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.deepBurgundy,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
          const Divider(height: 26),
          Text('Order items', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${item.quantity}×',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.deepBurgundy,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.food.name,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  Text(
                    '₹${item.lineTotalInr}',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: currentIdx < stages.length - 1 ? onAdvance : null,
              icon: const Icon(Icons.fast_forward_rounded, size: 18),
              label: Text(
                currentIdx < stages.length - 1
                    ? 'Simulate next stage (${stages[currentIdx + 1].title})'
                    : 'Order collected — Demo complete',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Student profile screen with academic info, favourites, reorders, and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onOpenAuth,
    required this.onOpenCart,
  });

  final AppState appState;
  final VoidCallback onOpenAuth;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = appState.profile;
    final favourites = appState.favouriteFoods;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final pad = width >= 1024 ? 36.0 : (width >= 680 ? 24.0 : 18.0);

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                pad,
                22,
                pad,
                width < 720 && appState.cartItemCount > 0 ? 104 : 36,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Student Profile',
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontSize: width < 640 ? 28 : 34,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.deepBurgundy,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.warmWhite,
                              child: Text(
                                profile.initials,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: AppColors.deepBurgundy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    appState.isLoggedIn
                                        ? profile.name
                                        : 'Guest Student (Signed Out)',
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(color: AppColors.warmWhite),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.collegeEmail,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.taupeLight,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${profile.department} • ${profile.semester}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.warmWhite.withValues(
                                        alpha: 0.78,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        OutlinedButton(
                          onPressed: onOpenAuth,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.warmWhite,
                            side: BorderSide(
                              color: AppColors.taupeLight.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          child: Text(
                            appState.isLoggedIn
                                ? 'Switch / Sign in'
                                : 'Sign in',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SectionHeader(
                    eyebrow: '${favourites.length} SAVED',
                    title: 'Favourite campus bites',
                  ),
                  const SizedBox(height: 12),
                  if (favourites.isEmpty)
                    const EmptyStateCard(
                      icon: Icons.favorite_border_rounded,
                      title: 'No favourite bites yet',
                      subtitle: 'Tap the heart icon on any dish to save it here for quick break ordering.',
                    )
                  else
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: favourites.map((food) {
                        return SizedBox(
                          width: width >= 680 ? 310 : width - (pad * 2),
                          child: InkWell(
                            onTap: () => showFoodDetailSheet(
                              context,
                              food: food,
                              initialQuantity: appState.quantityOf(food.id),
                              onAdd: () => appState.addToCart(food),
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.pureWarmCard,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.mutedTaupe.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      food.imageAsset,
                                      width: 58,
                                      height: 58,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          food.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        Text(
                                          '₹${food.priceInr} • ~${food.prepMinutes}m',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      appState.addToCart(food);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Added ${food.name} to bag',
                                              ),
                                              action: SnackBarAction(
                                                label: 'View bag',
                                                textColor: AppColors.taupeLight,
                                                onPressed: onOpenCart,
                                              ),
                                            ),
                                          );
                                    },
                                    icon: const Icon(
                                      Icons.add_circle_rounded,
                                      color: AppColors.deepBurgundy,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 28),
                  const SectionHeader(
                    eyebrow: 'RECENT HISTORY',
                    title: 'Previous orders',
                  ),
                  const SizedBox(height: 12),
                  ...appState.pastOrders.map(
                    (order) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        tileColor: AppColors.pureWarmCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: AppColors.mutedTaupe.withValues(alpha: 0.35),
                          ),
                        ),
                        title: Text(
                          '${order.orderCode} • ${order.canteenName}',
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${order.placedAtLabel} • ₹${order.totalInr}',
                        ),
                        trailing: TextButton(
                          onPressed: () {
                            appState.reorderPastOrder(order);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Items added back to bag'),
                              ),
                            );
                          },
                          child: const Text('Reorder'),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const SectionHeader(
                    eyebrow: 'PREFERENCES',
                    title: 'App settings',
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: AppColors.pureWarmCard,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: AppColors.mutedTaupe.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Lecture-break pickup reminders'),
                          subtitle: const Text(
                            'Demo notification preference before scheduled slots',
                          ),
                          activeThumbColor: AppColors.deepBurgundy,
                          value: profile.breakNotificationsEnabled,
                          onChanged: (val) => appState.updateProfile(
                            breakNotificationsEnabled: val,
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: const Text('Reduce motion animations'),
                          subtitle: const Text(
                            'Disables entrance transitions across screens',
                          ),
                          activeThumbColor: AppColors.deepBurgundy,
                          value: profile.reducedMotionOverride,
                          onChanged: (val) => appState.updateProfile(
                            reducedMotionOverride: val,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          title: const Text('Dietary preference'),
                          subtitle: Text(profile.dietaryPreference),
                          trailing: DropdownButton<String>(
                            value: profile.dietaryPreference,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(
                                value: 'Veg & Eggetarian',
                                child: Text('Veg & Eggetarian'),
                              ),
                              DropdownMenuItem(
                                value: 'Pure Vegetarian',
                                child: Text('Pure Vegetarian'),
                              ),
                              DropdownMenuItem(
                                value: 'Jain-friendly',
                                child: Text('Jain-friendly'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                appState.updateProfile(dietaryPreference: val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Polished Login & Signup screen with form validation and demo login.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController(
    text: 'aarav.k24@campus.edu.in',
  );
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isSignup = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final email = _emailController.text.trim();
    final name = _isSignup
        ? _nameController.text.trim()
        : email.split('@').first.replaceAll('.', ' ').toUpperCase();

    widget.appState.signInDemo(
      name: _isSignup ? name : widget.appState.profile.name,
      email: email,
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSignup
              ? 'Welcome to BiteBreak, $name! (Frontend demo account)'
              : 'Signed in as $email (Frontend demo)',
        ),
      ),
    );
  }

  void _demoLogin() {
    widget.appState.signInDemo(
      name: 'Aarav Kulkarni',
      email: 'aarav.k24@campus.edu.in',
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signed in with Demo Student account (Aarav Kulkarni)'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.warmWhite,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to Home',
        ),
        title: const Text('Back to Home'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 860;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 940 : 460),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.pureWarmCard,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.mutedTaupe.withValues(alpha: 0.4),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: isWide
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 5, child: _BrandEditorialPanel()),
                              Expanded(
                                flex: 6,
                                child: Padding(
                                  padding: const EdgeInsets.all(36),
                                  child: _buildForm(theme),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: _buildForm(theme),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildForm(ThemeData theme) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const BiteBreakLogo(compact: true),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Column(
              key: ValueKey(_isSignup),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isSignup ? 'Create student pass' : 'Welcome back',
                  style: theme.textTheme.displaySmall?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 4),
                Text(
                  _isSignup
                      ? 'Use your college email for express campus counter pickup.'
                      : 'Sign in to access saved favourites and scheduled break orders.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.warmWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.mutedTaupe.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _AuthTogglePill(
                    label: 'Login',
                    selected: !_isSignup,
                    onTap: () => setState(() => _isSignup = false),
                  ),
                ),
                Expanded(
                  child: _AuthTogglePill(
                    label: 'Sign up',
                    selected: _isSignup,
                    onTap: () => setState(() => _isSignup = true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_isSignup) ...[
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Student name',
                hintText: 'e.g. Riya Sharma',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (val) {
                if (!_isSignup) return null;
                if (val == null || val.trim().length < 2) {
                  return 'Please enter your full name';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'College email',
              hintText: 'name@campus.edu.in',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
            validator: (val) {
              final v = val?.trim() ?? '';
              if (v.isEmpty || !v.contains('@') || !v.contains('.')) {
                return 'Enter a valid college email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: _isSignup
                ? TextInputAction.next
                : TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (val) {
              if (val == null || val.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          if (_isSignup) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _confirmController,
              obscureText: _obscureConfirm,
              decoration: InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: const Icon(Icons.lock_reset_rounded),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (val) {
                if (!_isSignup) return null;
                if (val != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              child: Text(_isSignup ? 'Create Demo Account' : 'Login'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _demoLogin,
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text('Instant Demo Student Login'),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Return to Home without signing in'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthTogglePill extends StatelessWidget {
  const _AuthTogglePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.deepBurgundy : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? AppColors.warmWhite : AppColors.nearBlack,
          ),
        ),
      ),
    );
  }
}

class _BrandEditorialPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: AppColors.deepBurgundy,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BiteBreakLogo(inverted: true, showTagline: true),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.asset(
                'assets/images/canteen_courtyard.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Skip the counter rush between lectures.',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.warmWhite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Frontend demo authentication — no real credentials or server required.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.taupeLight,
            ),
          ),
        ],
      ),
    );
  }
}

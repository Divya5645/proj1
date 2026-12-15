import 'package:material_ui/material_ui.dart';

import '../core/app_core.dart';
import '../data/mock_data.dart';
import '../services/app_state.dart';
import '../widgets/food_and_order_widgets.dart';
import '../widgets/shared_ui.dart';

/// BiteBreak Home Screen — editorial food-tech showcase.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.appState,
    required this.onOpenCart,
    required this.onNavigateToExplore,
    required this.onNavigateToOrders,
    required this.onNavigateToProfile,
  });

  final AppState appState;
  final VoidCallback onOpenCart;
  final VoidCallback onNavigateToExplore;
  final VoidCallback onNavigateToOrders;
  final VoidCallback onNavigateToProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _menuSectionKey = GlobalKey();
  final GlobalKey _budgetSectionKey = GlobalKey();

  bool _searchFocused = false;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.appState.searchQuery;
    _searchFocus.addListener(() {
      if (mounted) setState(() => _searchFocused = _searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _showCampusPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select campus pickup zone',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            ...MockData.campusLocations.map(
              (campus) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.deepBurgundy,
                ),
                title: Text(campus),
                trailing: widget.appState.selectedCampus == campus
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.deepBurgundy,
                      )
                    : null,
                onTap: () {
                  widget.appState.setCampus(campus);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final reducedMotion = state.profile.reducedMotionOverride;
    final filteredMenu = state.filteredFoods;
    final budgetDishes = _budgetFilteredDishes(state.selectedBudget);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPad = width >= 1024
            ? 36.0
            : (width >= 680 ? 24.0 : 18.0);
        final foodCols = width >= 1120 ? 3 : (width >= 640 ? 2 : 1);
        final canteenCols = width >= 660 ? 2 : 1;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                18,
                horizontalPad,
                width < 720 && state.cartItemCount > 0 ? 104 : 36,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, state, width),
                  const SizedBox(height: 18),
                  _buildSearchBar(context, state),
                  const SizedBox(height: 22),
                  HeroSection(
                    reducedMotion: reducedMotion,
                    onExploreMenu: () => _scrollToSection(_menuSectionKey),
                    onOpenBreakMode: () =>
                        showClassBreakModeSheet(context, appState: state),
                  ),
                  const SizedBox(height: 32),
                  RevealAnimation(
                    reducedMotion: reducedMotion,
                    child: const SectionHeader(
                      eyebrow: 'BUILT FOR LECTURE GAPS',
                      title: 'Make your break count',
                      subtitle: 'Student-first tools designed around 10-minute transitions and tight budgets.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSmartFeaturesGrid(context, state, width),
                  const SizedBox(height: 32),
                  RevealAnimation(
                    reducedMotion: reducedMotion,
                    child: const SectionHeader(
                      eyebrow: 'BROWSE BY MOOD',
                      title: 'Food categories',
                    ),
                  ),
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 32),
                  RevealAnimation(
                    reducedMotion: reducedMotion,
                    child: SectionHeader(
                      eyebrow: 'CAMPUS KITCHENS',
                      title: 'Around your campus',
                      subtitle: 'Live wait estimates and express pickup counters near your block.',
                      actionLabel: 'Explore all',
                      onAction: widget.onNavigateToExplore,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ResponsiveCardGrid(
                    columns: canteenCols,
                    spacing: 16,
                    children: state.filteredCanteens.asMap().entries.map((
                      entry,
                    ) {
                      final canteen = entry.value;
                      return RevealAnimation(
                        reducedMotion: reducedMotion,
                        delay: Duration(milliseconds: 70 * entry.key),
                        child: CanteenCard(
                          canteen: canteen,
                          isSelected:
                              state.selectedCanteenFilterId == canteen.id,
                          onViewMenu: () {
                            state.setCanteenFilter(canteen.id);
                            _scrollToSection(_menuSectionKey);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 34),
                  Container(
                    key: _menuSectionKey,
                    child: RevealAnimation(
                      reducedMotion: reducedMotion,
                      child: SectionHeader(
                        eyebrow: state.classBreakMinutes != null
                            ? 'CLASS BREAK MODE • ≤ ${state.classBreakMinutes} MIN'
                            : 'MOST ORDERED TODAY',
                        title: 'Student favourites',
                        subtitle: _activeFilterSummary(state),
                        actionLabel: _hasActiveFilters(state)
                            ? 'Reset filters'
                            : 'See all',
                        onAction: () {
                          if (_hasActiveFilters(state)) {
                            _searchController.clear();
                            state.clearMenuFilters();
                          } else {
                            widget.onNavigateToExplore();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (filteredMenu.isEmpty)
                    EmptyStateCard(
                      title: 'No dishes match your active filters',
                      subtitle: 'Try increasing your Class Break duration or resetting filters.',
                      actionLabel: 'Reset all filters',
                      onAction: () {
                        _searchController.clear();
                        state.clearMenuFilters();
                      },
                    )
                  else
                    ResponsiveCardGrid(
                      columns: foodCols,
                      spacing: 16,
                      children: filteredMenu.asMap().entries.map((entry) {
                        final food = entry.value;
                        return RevealAnimation(
                          reducedMotion: reducedMotion,
                          delay: Duration(milliseconds: (entry.key % 6) * 55),
                          child: FoodCard(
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
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 36),
                  Container(
                    key: _budgetSectionKey,
                    child: RevealAnimation(
                      reducedMotion: reducedMotion,
                      child: const SectionHeader(
                        eyebrow: 'STUDENT WALLET FRIENDLY',
                        title: 'Good food, easy on your pocket',
                        subtitle: 'Filter quick bites under ₹50, ₹100, or campus value combos.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: BudgetFilter.values.map((filter) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChipPill(
                            label: filter.label,
                            selected: state.selectedBudget == filter,
                            onTap: () => state.setBudgetFilter(filter),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ResponsiveCardGrid(
                    columns: foodCols,
                    spacing: 16,
                    children: budgetDishes.take(6).map((food) {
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
                        onToggleFavourite: () => state.toggleFavourite(food.id),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool _hasActiveFilters(AppState state) {
    return state.selectedCanteenFilterId != null ||
        state.classBreakMinutes != null ||
        state.quickPickupOnly ||
        state.searchQuery.isNotEmpty ||
        state.selectedCategory != FoodCategory.all;
  }

  Widget _buildCampusPill(ThemeData theme, AppState state) {
    return InkWell(
      onTap: _showCampusPicker,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.pureWarmCard,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: AppColors.mutedTaupe.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 16,
              color: AppColors.deepBurgundy,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                state.selectedCampus,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.nearBlack,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.deepEarthBrown,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppState state, double width) {
    final theme = Theme.of(context);
    final compact = width < 680;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (width < 1024) ...[
              BiteBreakLogo(compact: compact),
              const SizedBox(width: 10),
            ],
            if (!compact) ...[
              Flexible(child: _buildCampusPill(theme, state)),
              const SizedBox(width: 10),
            ],
            const Spacer(),
            if (width < 720) ...[
              IconButton.filledTonal(
                onPressed: widget.onOpenCart,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.pureWarmCard,
                  foregroundColor: AppColors.nearBlack,
                  side: BorderSide(
                    color: AppColors.mutedTaupe.withValues(alpha: 0.45),
                  ),
                ),
                icon: Badge(
                  isLabelVisible: state.cartItemCount > 0,
                  label: Text('${state.cartItemCount}'),
                  backgroundColor: AppColors.deepBurgundy,
                  child: CartBounceIcon(
                    bumpTick: state.cartBumpTick,
                    color: AppColors.nearBlack,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            InkWell(
              onTap: widget.onNavigateToProfile,
              borderRadius: BorderRadius.circular(100),
              child: CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.deepBurgundy,
                child: Text(
                  state.profile.initials,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.warmWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (compact) ...[
          const SizedBox(height: 12),
          _buildCampusPill(theme, state),
        ],
        const SizedBox(height: 18),
        Text(
          'Hey, hungry?',
          style: theme.textTheme.displayMedium?.copyWith(
            fontSize: compact ? 28 : 34,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your next break deserves something good.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.deepEarthBrown,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, AppState state) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _searchFocused
              ? AppColors.deepBurgundy
              : AppColors.mutedTaupe.withValues(alpha: 0.45),
          width: _searchFocused ? 1.5 : 1,
        ),
        boxShadow: _searchFocused
            ? [
                BoxShadow(
                  color: AppColors.deepBurgundy.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        onChanged: state.setSearchQuery,
        decoration: InputDecoration(
          hintText: 'Search masala dosa, Courtyard Kitchen, or snacks...',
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
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildSmartFeaturesGrid(
    BuildContext context,
    AppState state,
    double width,
  ) {
    final cols = width >= 980 ? 4 : 2;
    return ResponsiveCardGrid(
      columns: cols,
      spacing: 12,
      children: [
        _SmartFeatureTile(
          icon: Icons.hourglass_bottom_rounded,
          title: 'Class Break Mode',
          subtitle: state.classBreakMinutes != null
              ? 'Active: ≤ ${state.classBreakMinutes} min'
              : 'Match food to 10–30 min gaps',
          active: state.classBreakMinutes != null,
          onTap: () => showClassBreakModeSheet(context, appState: state),
        ),
        _SmartFeatureTile(
          icon: Icons.flash_on_rounded,
          title: 'Quick Pickup',
          subtitle: state.quickPickupOnly
              ? 'Showing ≤ 7 min bites'
              : 'Counter-ready in ~5–7 min',
          active: state.quickPickupOnly,
          onTap: () {
            state.toggleQuickPickupOnly();
            _scrollToSection(_menuSectionKey);
          },
        ),
        _SmartFeatureTile(
          icon: Icons.savings_outlined,
          title: 'Budget Bites',
          subtitle: 'Meals under ₹50 & combos',
          active: state.selectedBudget != BudgetFilter.all,
          onTap: () {
            state.setBudgetFilter(BudgetFilter.under100);
            _scrollToSection(_budgetSectionKey);
          },
        ),
        _SmartFeatureTile(
          icon: Icons.calendar_today_rounded,
          title: 'Scheduled Pickup',
          subtitle: 'Reserve slot before class',
          active: false,
          onTap: () => showScheduledPickupSheet(
            context,
            appState: state,
            onViewOrders: widget.onNavigateToOrders,
          ),
        ),
      ],
    );
  }

  String _activeFilterSummary(AppState state) {
    final parts = <String>[];
    if (state.selectedCanteenFilterId != null) {
      parts.add(
        MockData.canteens
            .firstWhere((c) => c.id == state.selectedCanteenFilterId)
            .name,
      );
    }
    if (state.selectedCategory != FoodCategory.all) {
      parts.add(state.selectedCategory.label);
    }
    if (state.quickPickupOnly) parts.add('Quick Pickup (≤7m)');
    if (state.classBreakMinutes != null) {
      parts.add('Break ≤${state.classBreakMinutes}m');
    }
    if (parts.isEmpty) {
      return 'Tap any dish for ingredients, spice meter, and allergen details.';
    }
    return 'Filtered by: ${parts.join(' • ')}';
  }

  List<FoodItem> _budgetFilteredDishes(BudgetFilter budget) {
    return MockData.foodItems.where((item) {
      switch (budget) {
        case BudgetFilter.all:
          return item.priceInr <= 135;
        case BudgetFilter.under50:
          return item.priceInr <= 50;
        case BudgetFilter.under100:
          return item.priceInr <= 100;
        case BudgetFilter.combos:
          return item.isValueCombo;
      }
    }).toList();
  }
}

class _SmartFeatureTile extends StatelessWidget {
  const _SmartFeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: active ? AppColors.deepBurgundy : AppColors.pureWarmCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active
                ? AppColors.deepBurgundy
                : AppColors.mutedTaupe.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: active
                    ? AppColors.warmWhite.withValues(alpha: 0.16)
                    : AppColors.burgundyTint,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                size: 20,
                color: active ? AppColors.warmWhite : AppColors.deepBurgundy,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: active ? AppColors.warmWhite : AppColors.nearBlack,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: active
                    ? AppColors.warmWhite.withValues(alpha: 0.85)
                    : AppColors.deepEarthBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Editorial burgundy & warm-white hero showcase with 5-step staggered entrance.
class HeroSection extends StatefulWidget {
  const HeroSection({
    super.key,
    required this.onExploreMenu,
    required this.onOpenBreakMode,
    this.reducedMotion = false,
  });

  final VoidCallback onExploreMenu;
  final VoidCallback onOpenBreakMode;
  final bool reducedMotion;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _headingFade;
  late final Animation<Offset> _headingSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _ctaFade;
  late final Animation<double> _ctaScale;
  late final Animation<double> _imageFade;
  late final Animation<double> _imageScale;
  late final Animation<double> _badgeFade;
  late final Animation<Offset> _badgeSlide;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _headingFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.48, curve: Curves.easeOutCubic),
    );
    _headingSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_headingFade);

    _subtitleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.62, curve: Curves.easeOutCubic),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_subtitleFade);

    _ctaFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.76, curve: Curves.easeOutCubic),
    );
    _ctaScale = Tween<double>(begin: 0.94, end: 1.0).animate(_ctaFade);

    _imageFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.75, curve: Curves.easeOutCubic),
    );
    _imageScale = Tween<double>(begin: 1.06, end: 1.0).animate(_imageFade);

    _badgeFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.54, 1.0, curve: Curves.easeOutCubic),
    );
    _badgeSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(_badgeFade);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final disable =
        widget.reducedMotion || MediaQuery.disableAnimationsOf(context);
    if (disable) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.deepBurgundy,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppColors.mutedTaupe.withValues(alpha: 0.3),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: isWide
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 11,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(36, 36, 28, 36),
                          child: _buildCopyColumn(theme, isWide: true),
                        ),
                      ),
                      Expanded(
                        flex: 10,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 20, 20, 20),
                          child: _buildHeroVisual(theme, aspectRatio: 4 / 3),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
                      child: _buildCopyColumn(theme, isWide: false),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: _buildHeroVisual(theme, aspectRatio: 16 / 11),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildCopyColumn(ThemeData theme, {required bool isWide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FadeTransition(
          opacity: _headingFade,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.warmWhite.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: AppColors.taupeLight.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              'CAMPUS EXPRESS PICKUP',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.taupeLight,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FadeTransition(
          opacity: _headingFade,
          child: SlideTransition(
            position: _headingSlide,
            child: Text(
              'Your break.\nYour food.\nYour time.',
              style: theme.textTheme.displayLarge?.copyWith(
                color: AppColors.warmWhite,
                fontSize: isWide ? 46 : 34,
                height: 1.06,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeTransition(
          opacity: _subtitleFade,
          child: SlideTransition(
            position: _subtitleSlide,
            child: Text(
              'Order ahead, skip the queue and enjoy your break.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.warmWhite.withValues(alpha: 0.86),
                fontSize: isWide ? 16 : 14.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        FadeTransition(
          opacity: _ctaFade,
          child: ScaleTransition(
            scale: _ctaScale,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                PressScale(
                  onTap: widget.onExploreMenu,
                  child: FilledButton.icon(
                    onPressed: widget.onExploreMenu,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.warmWhite,
                      foregroundColor: AppColors.deepBurgundy,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 15,
                      ),
                    ),
                    icon: const Icon(Icons.restaurant_menu_rounded, size: 18),
                    label: const Text('Explore menu'),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: widget.onOpenBreakMode,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warmWhite,
                    side: BorderSide(
                      color: AppColors.taupeLight.withValues(alpha: 0.55),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                  ),
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: const Text('15-min break mode'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroVisual(ThemeData theme, {required double aspectRatio}) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: _imageFade,
            child: ScaleTransition(
              scale: _imageScale,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.asset(
                  'assets/images/hero_spread.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 14,
            child: FadeTransition(
              opacity: _badgeFade,
              child: SlideTransition(
                position: _badgeSlide,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pureWarmCard.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.mutedTaupe.withValues(alpha: 0.45),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.nearBlack.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.burgundyTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.schedule_rounded,
                          color: AppColors.deepBurgundy,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ready in 8 min',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            'Est. Courtyard express counter',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Class Break Mode sheet (10, 15, 20, or 30 min gap).
Future<void> showClassBreakModeSheet(
  BuildContext context, {
  required AppState appState,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ClassBreakModeModal(appState: appState),
  );
}

class _ClassBreakModeModal extends StatefulWidget {
  const _ClassBreakModeModal({required this.appState});
  final AppState appState;

  @override
  State<_ClassBreakModeModal> createState() => _ClassBreakModeModalState();
}

class _ClassBreakModeModalState extends State<_ClassBreakModeModal> {
  late int _selectedMinutes;

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.appState.classBreakMinutes ?? 15;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final matching =
        MockData.foodItems
            .where(
              (f) =>
                  f.isAvailable && f.estimatedTotalMinutes <= _selectedMinutes,
            )
            .toList()
          ..sort(
            (a, b) =>
                a.estimatedTotalMinutes.compareTo(b.estimatedTotalMinutes),
          );

    return ModalSheetShell(
      maxHeightFactor: 0.88,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 12, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.burgundyTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.hourglass_bottom_rounded,
                    color: AppColors.deepBurgundy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Class Break Mode',
                        style: theme.textTheme.headlineMedium,
                      ),
                      Text(
                        'Pick how long you have between lectures',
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
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: MockData.classBreakDurations.map((mins) {
                      final active = _selectedMinutes == mins;
                      return ChoiceChip(
                        label: Text('$mins min break'),
                        selected: active,
                        selectedColor: AppColors.deepBurgundy,
                        backgroundColor: AppColors.pureWarmCard,
                        labelStyle: theme.textTheme.labelLarge?.copyWith(
                          color: active
                              ? AppColors.warmWhite
                              : AppColors.nearBlack,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedMinutes = mins),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.pureWarmCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.mutedTaupe.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AppColors.deepEarthBrown,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Showing ${matching.length} dishes with estimated prep + counter pickup within $_selectedMinutes min. Peak lecture rush can vary actual wait times.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...matching.map(
                    (food) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.pureWarmCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.mutedTaupe.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                food.imageAsset,
                                width: 54,
                                height: 54,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    food.name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Est. ~${food.estimatedTotalMinutes} min total • ${food.canteenName}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${food.priceInr}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.deepBurgundy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () {
                                    widget.appState.addToCart(food);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Added ${food.name} to break bag',
                                        ),
                                        duration: const Duration(
                                          milliseconds: 1400,
                                        ),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.deepBurgundy,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '+ Add',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: AppColors.warmWhite,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  if (widget.appState.classBreakMinutes != null) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.appState.setClassBreakMinutes(null);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Clear filter'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () {
                        widget.appState.setClassBreakMinutes(_selectedMinutes);
                        Navigator.of(context).pop();
                      },
                      child: Text('Filter menu (≤ $_selectedMinutes min)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the Scheduled Pickup planner modal.
Future<void> showScheduledPickupSheet(
  BuildContext context, {
  required AppState appState,
  required VoidCallback onViewOrders,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>
        _ScheduledPickupModal(appState: appState, onViewOrders: onViewOrders),
  );
}

class _ScheduledPickupModal extends StatefulWidget {
  const _ScheduledPickupModal({
    required this.appState,
    required this.onViewOrders,
  });

  final AppState appState;
  final VoidCallback onViewOrders;

  @override
  State<_ScheduledPickupModal> createState() => _ScheduledPickupModalState();
}

class _ScheduledPickupModalState extends State<_ScheduledPickupModal> {
  late Canteen _canteen;
  late String _slot;
  late FoodItem _selectedDish;
  BiteOrder? _confirmedOrder;

  @override
  void initState() {
    super.initState();
    _canteen = MockData.canteens.firstWhere((c) => c.isOpen);
    _slot = MockData.pickupSlots[1];
    _selectedDish = _dishesFor(_canteen.id).first;
  }

  List<FoodItem> _dishesFor(String canteenId) => MockData.foodItems
      .where((f) => f.canteenId == canteenId && f.isAvailable)
      .toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final openCanteens = MockData.canteens.where((c) => c.isOpen).toList();
    final canteenDishes = _dishesFor(_canteen.id);

    return ModalSheetShell(
      child: _confirmedOrder != null
          ? SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_available_rounded,
                    size: 42,
                    color: AppColors.openEmerald,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pickup slot reserved (Demo)',
                    style: theme.textTheme.displaySmall?.copyWith(fontSize: 23),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Estimated prep begins shortly before your slot.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  DigitalPickupPass(order: _confirmedOrder!, compact: true),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Done'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            widget.onViewOrders();
                          },
                          child: const Text('View live order'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 12, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.burgundyTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today_rounded,
                          color: AppColors.deepBurgundy,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scheduled Pickup',
                              style: theme.textTheme.headlineMedium,
                            ),
                            Text(
                              'Pre-book your meal before your next break',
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
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Choose campus canteen',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: openCanteens.map((c) {
                            final selected = c.id == _canteen.id;
                            return ChoiceChip(
                              label: Text(c.name),
                              selected: selected,
                              selectedColor: AppColors.deepBurgundy,
                              backgroundColor: AppColors.pureWarmCard,
                              labelStyle: theme.textTheme.labelMedium?.copyWith(
                                color: selected
                                    ? AppColors.warmWhite
                                    : AppColors.nearBlack,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  _canteen = c;
                                  _selectedDish = _dishesFor(c.id).first;
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '2. Select pickup window',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: MockData.pickupSlots.skip(1).map((slot) {
                            final selected = slot == _slot;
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
                              onSelected: (_) => setState(() => _slot = slot),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '3. Pick signature item for scheduled order',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        ...canteenDishes.map((dish) {
                          final selected = dish.id == _selectedDish.id;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              onTap: () => setState(() => _selectedDish = dish),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.pureWarmCard,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.deepBurgundy
                                        : AppColors.mutedTaupe.withValues(
                                            alpha: 0.35,
                                          ),
                                    width: selected ? 1.6 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.asset(
                                        dish.imageAsset,
                                        width: 48,
                                        height: 48,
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
                                            dish.name,
                                            style: theme.textTheme.titleMedium,
                                          ),
                                          Text(
                                            'Est. prep ~${dish.prepMinutes} min • ₹${dish.priceInr}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      selected
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_off,
                                      color: selected
                                          ? AppColors.deepBurgundy
                                          : AppColors.mutedTaupe,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final order = widget.appState
                              .placeScheduledQuickOrder(
                                dish: _selectedDish,
                                canteen: _canteen,
                                slot: _slot,
                              );
                          setState(() => _confirmedOrder = order);
                        },
                        child: Text(
                          'Confirm Scheduled Demo Order • ₹${_selectedDish.priceInr}',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

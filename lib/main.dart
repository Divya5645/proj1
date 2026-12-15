import 'package:material_ui/material_ui.dart';

import 'core/app_core.dart';
import 'screens/home_screen.dart';
import 'screens/secondary_screens.dart';
import 'services/app_state.dart';
import 'widgets/food_and_order_widgets.dart';
import 'widgets/shared_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BiteBreakApp());
}

/// Root MaterialApp and adaptive navigation shell for BiteBreak.
class BiteBreakApp extends StatefulWidget {
  const BiteBreakApp({super.key});

  @override
  State<BiteBreakApp> createState() => _BiteBreakAppState();
}

class _BiteBreakAppState extends State<BiteBreakApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BiteBreak • Good food. Better breaks.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) => _BiteBreakShell(appState: _appState),
      ),
    );
  }
}

class _BiteBreakShell extends StatelessWidget {
  const _BiteBreakShell({required this.appState});
  final AppState appState;

  void _openCart(BuildContext context) {
    showCartSheet(
      context,
      appState: appState,
      onViewLiveTracking: () {
        appState.setTabIndex(2);
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderTrackingScreen(appState: appState),
          ),
        );
      },
    );
  }

  void _openAuth(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AuthScreen(appState: appState)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        appState: appState,
        onOpenCart: () => _openCart(context),
        onNavigateToExplore: () => appState.setTabIndex(1),
        onNavigateToOrders: () => appState.setTabIndex(2),
        onNavigateToProfile: () => appState.setTabIndex(3),
      ),
      ExploreScreen(appState: appState),
      OrdersScreen(
        appState: appState,
        onOpenCart: () => _openCart(context),
        onExplore: () => appState.setTabIndex(1),
      ),
      ProfileScreen(
        appState: appState,
        onOpenAuth: () => _openAuth(context),
        onOpenCart: () => _openCart(context),
      ),
    ];

    return _AdaptiveNavScaffold(
      appState: appState,
      onOpenCart: () => _openCart(context),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        child: KeyedSubtree(
          key: ValueKey(appState.currentTabIndex),
          child: pages[appState.currentTabIndex],
        ),
      ),
    );
  }
}

class _NavDestinationItem {
  const _NavDestinationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const List<_NavDestinationItem> _destinations = [
  _NavDestinationItem(
    label: 'Home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  _NavDestinationItem(
    label: 'Explore',
    icon: Icons.explore_outlined,
    activeIcon: Icons.explore_rounded,
  ),
  _NavDestinationItem(
    label: 'Orders',
    icon: Icons.receipt_long_outlined,
    activeIcon: Icons.receipt_long_rounded,
  ),
  _NavDestinationItem(
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
  ),
];

class _AdaptiveNavScaffold extends StatelessWidget {
  const _AdaptiveNavScaffold({
    required this.appState,
    required this.body,
    required this.onOpenCart,
  });

  final AppState appState;
  final Widget body;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= 1024) {
          return Scaffold(
            body: Row(
              children: [
                _DesktopSidebar(appState: appState, onOpenCart: onOpenCart),
                VerticalDivider(
                  width: 1,
                  color: AppColors.mutedTaupe.withValues(alpha: 0.3),
                ),
                Expanded(child: body),
              ],
            ),
          );
        }
        if (width >= 720) {
          return Scaffold(
            body: Row(
              children: [
                _TabletRail(appState: appState, onOpenCart: onOpenCart),
                VerticalDivider(
                  width: 1,
                  color: AppColors.mutedTaupe.withValues(alpha: 0.3),
                ),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          body: Stack(
            children: [
              body,
              if (appState.cartItemCount > 0)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 12,
                  child: _FloatingMobileCartBar(
                    appState: appState,
                    onTap: onOpenCart,
                  ),
                ),
            ],
          ),
          bottomNavigationBar: _MobileBottomNav(
            currentIndex: appState.currentTabIndex,
            onSelect: appState.setTabIndex,
            hasActiveOrder: appState.activeOrder != null,
          ),
        );
      },
    );
  }
}

class _MobileBottomNav extends StatelessWidget {
  const _MobileBottomNav({
    required this.currentIndex,
    required this.onSelect,
    required this.hasActiveOrder,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool hasActiveOrder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWarmCard,
        border: Border(
          top: BorderSide(color: AppColors.mutedTaupe.withValues(alpha: 0.35)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(_destinations.length, (i) {
              final item = _destinations[i];
              final selected = i == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(i),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.burgundyTint
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 22,
                              color: selected
                                  ? AppColors.deepBurgundy
                                  : AppColors.deepEarthBrown,
                            ),
                            if (i == 2 && hasActiveOrder)
                              const Positioned(
                                top: -1,
                                right: -3,
                                child: CircleAvatar(
                                  radius: 3.5,
                                  backgroundColor: AppColors.deepBurgundy,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: selected
                                ? AppColors.deepBurgundy
                                : AppColors.deepEarthBrown,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _FloatingMobileCartBar extends StatelessWidget {
  const _FloatingMobileCartBar({required this.appState, required this.onTap});

  final AppState appState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.deepBurgundy,
      borderRadius: BorderRadius.circular(16),
      elevation: 6,
      shadowColor: AppColors.nearBlack.withValues(alpha: 0.25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CartBounceIcon(
                bumpTick: appState.cartBumpTick,
                color: AppColors.warmWhite,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${appState.cartItemCount} item${appState.cartItemCount == 1 ? '' : 's'} in break bag',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.warmWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      appState.selectedPickupCanteen.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.warmWhite.withValues(alpha: 0.8),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'View bag • ₹${appState.cartTotalInr}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.deepBurgundy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabletRail extends StatelessWidget {
  const _TabletRail({required this.appState, required this.onOpenCart});

  final AppState appState;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      color: AppColors.pureWarmCard,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.deepBurgundy,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              'B',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(color: AppColors.warmWhite),
            ),
          ),
          const SizedBox(height: 28),
          ...List.generate(_destinations.length, (i) {
            final item = _destinations[i];
            final selected = i == appState.currentTabIndex;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: InkWell(
                onTap: () => appState.setTabIndex(i),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 62,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.burgundyTint
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        selected ? item.activeIcon : item.icon,
                        color: selected
                            ? AppColors.deepBurgundy
                            : AppColors.deepEarthBrown,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: selected
                              ? AppColors.deepBurgundy
                              : AppColors.deepEarthBrown,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          IconButton.filled(
            onPressed: onOpenCart,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.deepBurgundy,
              foregroundColor: AppColors.warmWhite,
              padding: const EdgeInsets.all(14),
            ),
            icon: Badge(
              isLabelVisible: appState.cartItemCount > 0,
              label: Text('${appState.cartItemCount}'),
              backgroundColor: AppColors.nearBlack,
              child: CartBounceIcon(
                bumpTick: appState.cartBumpTick,
                color: AppColors.warmWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({required this.appState, required this.onOpenCart});

  final AppState appState;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 264,
      color: AppColors.pureWarmCard,
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BiteBreakLogo(showTagline: true),
          const SizedBox(height: 28),
          Text(
            'NAVIGATION',
            style: theme.textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              color: AppColors.deepEarthBrown,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(_destinations.length, (i) {
            final item = _destinations[i];
            final selected = i == appState.currentTabIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () => appState.setTabIndex(i),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.deepBurgundy
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected ? item.activeIcon : item.icon,
                        size: 20,
                        color: selected
                            ? AppColors.warmWhite
                            : AppColors.deepEarthBrown,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: selected
                                ? AppColors.warmWhite
                                : AppColors.nearBlack,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (i == 2 && appState.activeOrder != null)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.warmWhite
                                : AppColors.deepBurgundy,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          if (appState.activeOrder != null) ...[
            InkWell(
              onTap: () => appState.setTabIndex(2),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.mutedTaupe.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.openEmerald,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          appState.activeOrder!.orderCode,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.deepBurgundy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appState.activeOrder!.stage.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      appState.activeOrder!.canteenName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onOpenCart,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
              ),
              child: Row(
                children: [
                  CartBounceIcon(
                    bumpTick: appState.cartBumpTick,
                    color: AppColors.warmWhite,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      appState.cartItemCount == 0
                          ? 'Break Bag'
                          : 'Bag (${appState.cartItemCount}) • ₹${appState.cartTotalInr}',
                      overflow: TextOverflow.ellipsis,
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

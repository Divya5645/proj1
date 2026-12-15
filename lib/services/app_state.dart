import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/app_core.dart';
import '../data/mock_data.dart';

/// Central local state container for BiteBreak.
class AppState extends ChangeNotifier {
  AppState() {
    _activeOrder = MockData.initialActiveOrder;
    _pastOrders.addAll(MockData.initialPastOrders);
    _favouriteIds.addAll({'masala_dosa', 'veg_momos', 'chai_bun'});
  }

  int _currentTabIndex = 0;
  String _selectedCampus = MockData.campusLocations.first;
  String _searchQuery = '';
  FoodCategory _selectedCategory = FoodCategory.all;
  BudgetFilter _selectedBudget = BudgetFilter.all;
  String? _selectedCanteenFilterId;
  int? _classBreakMinutes;
  bool _quickPickupOnly = false;
  bool _vegOnly = false;
  bool _jainOnly = false;

  final List<CartItem> _cartItems = [];
  String _selectedPickupCanteenId = MockData.canteens.first.id;
  String _selectedPickupSlot = MockData.pickupSlots.first;
  int _cartBumpTick = 0;

  BiteOrder? _activeOrder;
  final List<BiteOrder> _pastOrders = [];

  StudentProfile _profile = MockData.defaultProfile;
  final Set<String> _favouriteIds = {};
  bool _isLoggedIn = true;

  int get currentTabIndex => _currentTabIndex;
  String get selectedCampus => _selectedCampus;
  String get searchQuery => _searchQuery;
  FoodCategory get selectedCategory => _selectedCategory;
  BudgetFilter get selectedBudget => _selectedBudget;
  String? get selectedCanteenFilterId => _selectedCanteenFilterId;
  int? get classBreakMinutes => _classBreakMinutes;
  bool get quickPickupOnly => _quickPickupOnly;
  bool get vegOnly => _vegOnly;
  bool get jainOnly => _jainOnly;

  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  String get selectedPickupCanteenId => _selectedPickupCanteenId;
  String get selectedPickupSlot => _selectedPickupSlot;
  int get cartBumpTick => _cartBumpTick;
  BiteOrder? get activeOrder => _activeOrder;
  List<BiteOrder> get pastOrders => List.unmodifiable(_pastOrders);
  StudentProfile get profile => _profile;
  Set<String> get favouriteIds => Set.unmodifiable(_favouriteIds);
  bool get isLoggedIn => _isLoggedIn;

  int get cartItemCount =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  int get cartSubtotalInr =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.lineTotalInr);

  int get cartTotalInr => cartSubtotalInr;

  Canteen get selectedPickupCanteen => MockData.canteens.firstWhere(
    (c) => c.id == _selectedPickupCanteenId,
    orElse: () => MockData.canteens.first,
  );

  List<FoodItem> get favouriteFoods => MockData.foodItems
      .where((item) => _favouriteIds.contains(item.id))
      .toList();

  List<FoodItem> get filteredFoods {
    final query = _searchQuery.trim().toLowerCase();
    return MockData.foodItems.where((item) {
      if (_selectedCategory != FoodCategory.all &&
          item.category != _selectedCategory) {
        return false;
      }
      if (_selectedCanteenFilterId != null &&
          item.canteenId != _selectedCanteenFilterId) {
        return false;
      }
      if (_vegOnly && !item.isVeg) return false;
      if (_jainOnly && !item.isJainFriendly) return false;
      if (_quickPickupOnly && item.estimatedTotalMinutes > 7) return false;
      if (_classBreakMinutes != null &&
          item.estimatedTotalMinutes > _classBreakMinutes!) {
        return false;
      }

      switch (_selectedBudget) {
        case BudgetFilter.all:
          break;
        case BudgetFilter.under50:
          if (item.priceInr > 50) return false;
          break;
        case BudgetFilter.under100:
          if (item.priceInr > 100) return false;
          break;
        case BudgetFilter.combos:
          if (!item.isValueCombo) return false;
          break;
      }

      if (query.isNotEmpty) {
        final matchesName = item.name.toLowerCase().contains(query);
        final matchesCanteen = item.canteenName.toLowerCase().contains(query);
        final matchesCategory = item.category.label.toLowerCase().contains(
          query,
        );
        final matchesDesc = item.description.toLowerCase().contains(query);
        if (!matchesName &&
            !matchesCanteen &&
            !matchesCategory &&
            !matchesDesc) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<Canteen> get filteredCanteens {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return MockData.canteens;
    return MockData.canteens.where((c) {
      return c.name.toLowerCase().contains(query) ||
          c.tagline.toLowerCase().contains(query) ||
          c.specialties.any((s) => s.toLowerCase().contains(query));
    }).toList();
  }

  int quantityOf(String foodId) {
    final index = _cartItems.indexWhere((e) => e.food.id == foodId);
    return index == -1 ? 0 : _cartItems[index].quantity;
  }

  bool isFavourite(String foodId) => _favouriteIds.contains(foodId);

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void setCampus(String campus) {
    _selectedCampus = campus;
    _profile = _profile.copyWith(campusName: campus);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(FoodCategory category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setBudgetFilter(BudgetFilter budget) {
    _selectedBudget = budget;
    notifyListeners();
  }

  void setCanteenFilter(String? canteenId) {
    _selectedCanteenFilterId = canteenId;
    if (canteenId != null) _selectedPickupCanteenId = canteenId;
    notifyListeners();
  }

  void setClassBreakMinutes(int? minutes) {
    _classBreakMinutes = minutes;
    notifyListeners();
  }

  void toggleQuickPickupOnly() {
    _quickPickupOnly = !_quickPickupOnly;
    notifyListeners();
  }

  void toggleVegOnly() {
    _vegOnly = !_vegOnly;
    notifyListeners();
  }

  void toggleJainOnly() {
    _jainOnly = !_jainOnly;
    notifyListeners();
  }

  void clearMenuFilters() {
    _searchQuery = '';
    _selectedCategory = FoodCategory.all;
    _selectedBudget = BudgetFilter.all;
    _selectedCanteenFilterId = null;
    _classBreakMinutes = null;
    _quickPickupOnly = false;
    _vegOnly = false;
    _jainOnly = false;
    notifyListeners();
  }

  void addToCart(FoodItem food) {
    if (!food.isAvailable) return;
    final index = _cartItems.indexWhere((e) => e.food.id == food.id);
    if (index == -1) {
      _cartItems.add(CartItem(food: food, quantity: 1));
      if (_cartItems.length == 1) _selectedPickupCanteenId = food.canteenId;
    } else {
      _cartItems[index] = _cartItems[index].copyWith(
        quantity: _cartItems[index].quantity + 1,
      );
    }
    _cartBumpTick++;
    notifyListeners();
  }

  void decrementFromCart(String foodId) {
    final index = _cartItems.indexWhere((e) => e.food.id == foodId);
    if (index == -1) return;
    final current = _cartItems[index];
    if (current.quantity <= 1) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index] = current.copyWith(quantity: current.quantity - 1);
    }
    _cartBumpTick++;
    notifyListeners();
  }

  void removeFromCart(String foodId) {
    _cartItems.removeWhere((e) => e.food.id == foodId);
    _cartBumpTick++;
    notifyListeners();
  }

  void setPickupCanteen(String canteenId) {
    _selectedPickupCanteenId = canteenId;
    notifyListeners();
  }

  void setPickupSlot(String slot) {
    _selectedPickupSlot = slot;
    notifyListeners();
  }

  BiteOrder placeDemoOrder({bool isScheduled = false}) {
    final randomCode = 500 + Random().nextInt(499);
    final maxPrep = _cartItems.isEmpty
        ? 8
        : _cartItems
              .map((e) => e.food.estimatedTotalMinutes)
              .reduce((a, b) => a > b ? a : b);

    if (_activeOrder != null && _activeOrder!.stage != OrderStage.collected) {
      _pastOrders.insert(
        0,
        _activeOrder!.copyWith(stage: OrderStage.collected),
      );
    }

    final newOrder = BiteOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderCode: 'BB-$randomCode',
      canteenId: selectedPickupCanteen.id,
      canteenName: selectedPickupCanteen.name,
      pickupSlot: _selectedPickupSlot,
      items: List<CartItem>.from(_cartItems),
      subtotalInr: cartSubtotalInr,
      totalInr: cartTotalInr,
      stage: OrderStage.placed,
      placedAtLabel: 'Just now',
      estimatedReadyMinutes: maxPrep,
      isScheduled:
          isScheduled || _selectedPickupSlot != MockData.pickupSlots.first,
    );

    _activeOrder = newOrder;
    _cartItems.clear();
    _cartBumpTick++;
    notifyListeners();
    return newOrder;
  }

  BiteOrder placeScheduledQuickOrder({
    required FoodItem dish,
    required Canteen canteen,
    required String slot,
  }) {
    if (_activeOrder != null && _activeOrder!.stage != OrderStage.collected) {
      _pastOrders.insert(
        0,
        _activeOrder!.copyWith(stage: OrderStage.collected),
      );
    }
    final randomCode = 500 + Random().nextInt(499);
    final newOrder = BiteOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      orderCode: 'BB-$randomCode',
      canteenId: canteen.id,
      canteenName: canteen.name,
      pickupSlot: slot,
      items: [CartItem(food: dish, quantity: 1)],
      subtotalInr: dish.priceInr,
      totalInr: dish.priceInr,
      stage: OrderStage.placed,
      placedAtLabel: 'Scheduled now',
      estimatedReadyMinutes: dish.estimatedTotalMinutes,
      isScheduled: true,
    );
    _activeOrder = newOrder;
    notifyListeners();
    return newOrder;
  }

  void advanceActiveOrderStage() {
    if (_activeOrder == null) return;
    final stages = OrderStage.values;
    final currentIdx = stages.indexOf(_activeOrder!.stage);
    if (currentIdx < stages.length - 1) {
      _activeOrder = _activeOrder!.copyWith(stage: stages[currentIdx + 1]);
      notifyListeners();
    }
  }

  void setActiveOrderStage(OrderStage stage) {
    if (_activeOrder == null) return;
    _activeOrder = _activeOrder!.copyWith(stage: stage);
    notifyListeners();
  }

  int reorderPastOrder(BiteOrder order) {
    int added = 0;
    for (final cartItem in order.items) {
      if (!cartItem.food.isAvailable) continue;
      for (int i = 0; i < cartItem.quantity; i++) {
        addToCart(cartItem.food);
        added++;
      }
    }
    _selectedPickupCanteenId = order.canteenId;
    notifyListeners();
    return added;
  }

  void toggleFavourite(String foodId) {
    if (_favouriteIds.contains(foodId)) {
      _favouriteIds.remove(foodId);
    } else {
      _favouriteIds.add(foodId);
    }
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? collegeEmail,
    String? dietaryPreference,
    bool? breakNotificationsEnabled,
    bool? reducedMotionOverride,
  }) {
    _profile = _profile.copyWith(
      name: name,
      collegeEmail: collegeEmail,
      dietaryPreference: dietaryPreference,
      breakNotificationsEnabled: breakNotificationsEnabled,
      reducedMotionOverride: reducedMotionOverride,
    );
    notifyListeners();
  }

  void signInDemo({required String name, required String email}) {
    _profile = _profile.copyWith(name: name, collegeEmail: email);
    _isLoggedIn = true;
    notifyListeners();
  }

  void signOutDemo() {
    _isLoggedIn = false;
    notifyListeners();
  }
}

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Brand colour palette for BiteBreak.
///
/// Warm White canvas (#F2F4F3), Deep Burgundy primary (#49111C), Near Black ink
/// (#0A0908), Muted Taupe borders (#A9927D), and Deep Earth Brown copy (#5E503F).
abstract final class AppColors {
  static const Color deepBurgundy = Color(0xFF49111C);
  static const Color burgundySoft = Color(0xFF641B29);
  static const Color burgundyTint = Color(0xFFF5ECEE);

  static const Color nearBlack = Color(0xFF0A0908);
  static const Color warmWhite = Color(0xFFF2F4F3);
  static const Color pureWarmCard = Color(0xFFFAFBF9);
  static const Color surfaceSubtle = Color(0xFFE9ECEA);

  static const Color mutedTaupe = Color(0xFFA9927D);
  static const Color taupeLight = Color(0xFFD6C9BC);
  static const Color deepEarthBrown = Color(0xFF5E503F);

  static const Color vegGreen = Color(0xFF2E6F40);
  static const Color nonVegRed = Color(0xFF9E2A2B);
  static const Color openEmerald = Color(0xFF285E3D);
  static const Color closedMuted = Color(0xFF7A6F64);
  static const Color amberSpice = Color(0xFFB5651D);
  static const Color jainGold = Color(0xFF8C6D23);
}

/// Material 3 theme and typography system using Playfair Display & DM Sans.
abstract final class AppTheme {
  static TextTheme get _baseTextTheme {
    final bodyTheme = GoogleFonts.dmSansTextTheme();
    return bodyTheme.copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -0.8,
        color: AppColors.nearBlack,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.5,
        color: AppColors.nearBlack,
      ),
      displaySmall: GoogleFonts.playfairDisplay(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 1.18,
        letterSpacing: -0.3,
        color: AppColors.nearBlack,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.24,
        color: AppColors.nearBlack,
      ),
      headlineSmall: GoogleFonts.dmSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.2,
        color: AppColors.nearBlack,
      ),
      titleLarge: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: AppColors.nearBlack,
      ),
      titleMedium: GoogleFonts.dmSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AppColors.nearBlack,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.nearBlack,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.deepEarthBrown,
      ),
      bodySmall: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: AppColors.deepEarthBrown,
      ),
      labelLarge: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.warmWhite,
      ),
      labelMedium: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: AppColors.deepEarthBrown,
      ),
      labelSmall: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppColors.deepEarthBrown,
      ),
    );
  }

  static ThemeData get lightTheme {
    final textTheme = _baseTextTheme;
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.deepBurgundy,
      onPrimary: AppColors.warmWhite,
      primaryContainer: AppColors.burgundyTint,
      onPrimaryContainer: AppColors.deepBurgundy,
      secondary: AppColors.deepEarthBrown,
      onSecondary: AppColors.warmWhite,
      secondaryContainer: AppColors.surfaceSubtle,
      onSecondaryContainer: AppColors.nearBlack,
      tertiary: AppColors.mutedTaupe,
      onTertiary: AppColors.nearBlack,
      error: AppColors.nonVegRed,
      onError: AppColors.warmWhite,
      surface: AppColors.warmWhite,
      onSurface: AppColors.nearBlack,
      surfaceContainerHighest: AppColors.pureWarmCard,
      onSurfaceVariant: AppColors.deepEarthBrown,
      outline: AppColors.mutedTaupe,
      outlineVariant: AppColors.taupeLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmWhite,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.warmWhite,
        foregroundColor: AppColors.nearBlack,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.pureWarmCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.mutedTaupe.withValues(alpha: 0.35)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepBurgundy,
          foregroundColor: AppColors.warmWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.nearBlack,
          side: const BorderSide(color: AppColors.mutedTaupe),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pureWarmCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: GoogleFonts.dmSans(
          color: AppColors.deepEarthBrown.withValues(alpha: 0.72),
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.mutedTaupe.withValues(alpha: 0.45),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: AppColors.mutedTaupe.withValues(alpha: 0.45),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.deepBurgundy,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.nonVegRed),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.mutedTaupe.withValues(alpha: 0.3),
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.nearBlack,
        contentTextStyle: GoogleFonts.dmSans(
          color: AppColors.warmWhite,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Categories displayed across Home and Explore.
enum FoodCategory {
  all('All'),
  breakfast('Breakfast'),
  meals('Meals'),
  snacks('Snacks'),
  beverages('Beverages'),
  desserts('Desserts'),
  healthy('Healthy');

  const FoodCategory(this.label);
  final String label;
}

/// Spice intensity indicator for student food clarity.
enum SpiceLevel {
  mild('Mild'),
  medium('Medium'),
  spicy('Spicy');

  const SpiceLevel(this.label);
  final String label;
}

/// Budget bracket filters for "Good food, easy on your pocket".
enum BudgetFilter {
  all('All Prices'),
  under50('Under ₹50'),
  under100('Under ₹100'),
  combos('Value Combos');

  const BudgetFilter(this.label);
  final String label;
}

/// Four-stage live order progression for campus counter pickup.
enum OrderStage {
  placed('Order placed', 'Sent to canteen counter'),
  preparing('Preparing', 'Freshly being cooked'),
  ready('Ready for pickup', 'Waiting at express counter'),
  collected('Collected', 'Enjoy your break!');

  const OrderStage(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

/// Represents a menu dish served by a campus canteen.
@immutable
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.priceInr,
    required this.imageAsset,
    required this.canteenId,
    required this.canteenName,
    required this.category,
    required this.prepMinutes,
    required this.rating,
    required this.reviewCount,
    required this.isVeg,
    this.isJainFriendly = false,
    this.isValueCombo = false,
    this.isAvailable = true,
    this.isPopular = false,
    this.spiceLevel = SpiceLevel.mild,
    this.allergens = const [],
    this.calories = 320,
    this.servingNote = 'Single serving',
  });

  final String id;
  final String name;
  final String description;
  final int priceInr;
  final String imageAsset;
  final String canteenId;
  final String canteenName;
  final FoodCategory category;
  final int prepMinutes;
  final double rating;
  final int reviewCount;
  final bool isVeg;
  final bool isJainFriendly;
  final bool isValueCombo;
  final bool isAvailable;
  final bool isPopular;
  final SpiceLevel spiceLevel;
  final List<String> allergens;
  final int calories;
  final String servingNote;

  int get estimatedTotalMinutes => prepMinutes + 2;
}

/// Represents a fictional college campus canteen on BiteBreak.
@immutable
class Canteen {
  const Canteen({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.locationLabel,
    required this.imageAsset,
    required this.isOpen,
    required this.waitMinutes,
    required this.priceRange,
    required this.rating,
    required this.specialties,
    required this.openHours,
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final String locationLabel;
  final String imageAsset;
  final bool isOpen;
  final int waitMinutes;
  final String priceRange;
  final double rating;
  final List<String> specialties;
  final String openHours;
}

/// An item currently in the student's local cart.
@immutable
class CartItem {
  const CartItem({required this.food, required this.quantity});

  final FoodItem food;
  final int quantity;

  int get lineTotalInr => food.priceInr * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(food: food, quantity: quantity ?? this.quantity);
  }
}

/// Represents a local demo order (active or past).
@immutable
class BiteOrder {
  const BiteOrder({
    required this.id,
    required this.orderCode,
    required this.canteenId,
    required this.canteenName,
    required this.pickupSlot,
    required this.items,
    required this.subtotalInr,
    required this.totalInr,
    required this.stage,
    required this.placedAtLabel,
    required this.estimatedReadyMinutes,
    this.isScheduled = false,
  });

  final String id;
  final String orderCode;
  final String canteenId;
  final String canteenName;
  final String pickupSlot;
  final List<CartItem> items;
  final int subtotalInr;
  final int totalInr;
  final OrderStage stage;
  final String placedAtLabel;
  final int estimatedReadyMinutes;
  final bool isScheduled;

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  BiteOrder copyWith({OrderStage? stage}) {
    return BiteOrder(
      id: id,
      orderCode: orderCode,
      canteenId: canteenId,
      canteenName: canteenName,
      pickupSlot: pickupSlot,
      items: items,
      subtotalInr: subtotalInr,
      totalInr: totalInr,
      stage: stage ?? this.stage,
      placedAtLabel: placedAtLabel,
      estimatedReadyMinutes: estimatedReadyMinutes,
      isScheduled: isScheduled,
    );
  }
}

/// Local student profile state for BiteBreak demo.
@immutable
class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.collegeEmail,
    required this.campusName,
    required this.department,
    required this.semester,
    this.dietaryPreference = 'Veg & Eggetarian',
    this.breakNotificationsEnabled = true,
    this.reducedMotionOverride = false,
  });

  final String name;
  final String collegeEmail;
  final String campusName;
  final String department;
  final String semester;
  final String dietaryPreference;
  final bool breakNotificationsEnabled;
  final bool reducedMotionOverride;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'BB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  StudentProfile copyWith({
    String? name,
    String? collegeEmail,
    String? campusName,
    String? department,
    String? semester,
    String? dietaryPreference,
    bool? breakNotificationsEnabled,
    bool? reducedMotionOverride,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      collegeEmail: collegeEmail ?? this.collegeEmail,
      campusName: campusName ?? this.campusName,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
      breakNotificationsEnabled:
          breakNotificationsEnabled ?? this.breakNotificationsEnabled,
      reducedMotionOverride:
          reducedMotionOverride ?? this.reducedMotionOverride,
    );
  }
}

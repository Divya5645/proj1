import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bitebreak/main.dart';

void main() {
  testWidgets(
    'BiteBreak renders cleanly across 360, 390, 768, 1024, and 1440px and navigates all tabs',
    (WidgetTester tester) async {
      const sizes = [
        Size(360, 800),
        Size(390, 844),
        Size(768, 1024),
        Size(1024, 800),
        Size(1440, 900),
      ];

      for (final size in sizes) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(const BiteBreakApp());
        await tester.pump(const Duration(milliseconds: 1100));

        expect(find.text('Hey, hungry?'), findsOneWidget);
        expect(find.text('Around your campus'), findsOneWidget);

        await tester.tap(find.text('Explore').first);
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Explore Campus Food'), findsOneWidget);

        await tester.tap(find.text('Orders').first);
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Orders & Pickup Pass'), findsOneWidget);

        await tester.tap(find.text('Profile').first);
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Student Profile'), findsOneWidget);

        await tester.tap(find.text('Home').first);
        await tester.pump(const Duration(milliseconds: 350));
      }

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'BiteBreak supports adding items, opening break bag, confirming demo order, and live tracking',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(const BiteBreakApp());
      await tester.pump(const Duration(milliseconds: 1100));

      final addButtons = find.widgetWithText(FilledButton, 'Add');
      expect(addButtons, findsWidgets);
      await tester.ensureVisible(addButtons.first);
      await tester.tap(addButtons.first);
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.textContaining('1 item in break bag'), findsOneWidget);

      await tester.tap(find.textContaining('View bag'));
      await tester.pumpAndSettle();

      expect(find.text('Your break bag'), findsOneWidget);
      await tester.tap(find.textContaining('Confirm Demo Order'));
      await tester.pumpAndSettle();

      expect(find.text('Demo order confirmed!'), findsOneWidget);
      expect(find.text('FRONTEND DEMO PICKUP PASS'), findsOneWidget);

      await tester.tap(find.text('Track live status'));
      await tester.pumpAndSettle();

      expect(find.text('LIVE DEMO TRACKER'), findsOneWidget);
      expect(find.text('Order placed'), findsWidgets);

      // Advance live tracking stage
      await tester.ensureVisible(find.textContaining('Simulate next stage'));
      await tester.tap(find.textContaining('Simulate next stage'));
      await tester.pumpAndSettle();
      expect(find.text('Preparing'), findsWidgets);

      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'Search, Class Break Mode, Smart Food Info, Reorder, and Auth work smoothly',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      await tester.pumpWidget(const BiteBreakApp());
      await tester.pump(const Duration(milliseconds: 1100));

      // Search filters food items
      final searchField = find.byType(TextField).first;
      await tester.enterText(searchField, 'Momos');
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Himalayan Steamed Momos'), findsWidgets);

      // Clear search
      await tester.enterText(searchField, '');
      await tester.pump(const Duration(milliseconds: 250));

      // Open Smart Food Info modal on a dish
      await tester.ensureVisible(find.text('Crispy Ghee Masala Dosa').first);
      await tester.tap(find.text('Crispy Ghee Masala Dosa').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Common allergens:'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Open Class Break Mode
      await tester.ensureVisible(find.text('Class Break Mode').first);
      await tester.tap(find.text('Class Break Mode').first);
      await tester.pumpAndSettle();
      expect(find.text('10 min break'), findsOneWidget);
      await tester.tap(find.text('10 min break'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Filter menu'));
      await tester.pumpAndSettle();
      expect(find.textContaining('CLASS BREAK MODE'), findsOneWidget);

      // Navigate to Orders and test Reorder
      await tester.tap(find.text('Orders').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Reorder to bag').first);
      await tester.tap(find.text('Reorder to bag').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('to your break bag'), findsOneWidget);

      // Navigate to Profile -> Auth screen -> Instant Demo Login
      await tester.tap(find.text('Profile').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Switch / Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      await tester.tap(find.text('Instant Demo Student Login'));
      await tester.pumpAndSettle();
      expect(find.text('Student Profile'), findsOneWidget);

      await tester.binding.setSurfaceSize(null);
    },
  );
}

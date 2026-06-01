import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tablenowapp/models/rustic_models.dart';
import 'package:tablenowapp/providers/app_state.dart';
import 'package:tablenowapp/screens/auth/login_screen.dart';
import 'package:tablenowapp/screens/customer/booking_screen.dart';
import 'package:tablenowapp/screens/customer/menu_screen.dart';

void main() {
  group('Rustic Kitchen business rules', () {
    test('legacy Firestore numeric strings are parsed safely', () {
      final item = MenuItemModel2.fromMap('legacy-item', {
        'price': '55,000',
        'rating': '4.6',
        'totalReviews': '12',
      });

      expect(item.price, 55000);
      expect(item.rating, 4.6);
      expect(item.totalReviews, 12);
    });

    test('cart calculates subtotal, discount, and total', () {
      final state = AppState(useFirebase: false);
      state.addToCart(
        state.menuItems.firstWhere((item) => item.id == 'combo-fuji'),
      );
      expect(state.cartSubtotal, 549000);
      expect(state.cartDiscount, 54900);
      expect(state.cartTotal, 494100);
    });

    test('admin confirm booking reserves table', () {
      final state = AppState(useFirebase: false);
      final booking = state.pendingBookings.first;
      state.updateBookingStatus(booking, 'confirmed');
      expect(
        state.bookings.firstWhere((item) => item.id == booking.id).status,
        'confirmed',
      );
      expect(
        state.tables.firstWhere((table) => table.id == booking.tableId).status,
        'reserved',
      );
    });

    test('availableTablesFor filters by capacity and status', () {
      final state = AppState(useFirebase: false);
      final tables = state.availableTablesFor(4);
      expect(
        tables.every(
          (table) => table.status == 'available' && table.capacity >= 4,
        ),
        isTrue,
      );
    });
  });

  testWidgets('LoginScreen shows Firebase authentication actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(useFirebase: false),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Rustic\nKitchen'), findsOneWidget);
    expect(find.text('Sign In'), findsNWidgets(2));
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text("Don't have an account? Register"), findsOneWidget);
    expect(find.text('Open Admin Demo'), findsNothing);
  });

  testWidgets('LoginScreen lays out correctly on a wide desktop viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(useFirebase: false),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(tester.takeException(), isNull);
    expect(find.text('Sign In'), findsNWidgets(2));
  });

  testWidgets('Password reset dialog keeps its email controller alive', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(useFirebase: false),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Forgot password?'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Reset Password'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).last,
      'guest@example.com',
    );
    await tester.tap(find.text('Send Reset Email'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('Reset Password'), findsNothing);
  });

  testWidgets('BookingScreen shows reservation CTA', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(useFirebase: false),
        child: const MaterialApp(home: BookingScreenRustic()),
      ),
    );

    expect(find.text('Reserve a Table'), findsOneWidget);
    expect(find.text('When are you joining us?'), findsOneWidget);
    expect(find.text('SELECT DATE'), findsOneWidget);
    expect(find.text('DINING SERVICE'), findsOneWidget);
  });

  testWidgets('MenuScreen fits desktop cards without overflow', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(useFirebase: false),
        child: const MaterialApp(home: MenuScreenRustic()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('Discover our menu'), findsOneWidget);
  });
}

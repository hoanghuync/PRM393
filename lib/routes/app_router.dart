import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_state.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/feedback_management_screen.dart';
import '../screens/admin/manage_menu_screen.dart';
import '../screens/admin/reservation_management_screen.dart';
import '../screens/admin/table_management_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/customer/booking_screen.dart';
import '../screens/customer/cart_screen.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/customer/menu_item_detail_screen.dart';
import '../screens/customer/menu_screen.dart';
import '../screens/customer/profile_screen.dart';
import '../screens/customer/wishlist_screen.dart';

class AppRouter {
  static CustomTransitionPage<void> _page(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        child: child,
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(.025, .015),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      );

  static GoRouter router(AppState state) => GoRouter(
    initialLocation: '/login',
    refreshListenable: state,
    redirect: (context, routerState) {
      final loggedIn = state.isAuthenticated;
      final atLogin = routerState.matchedLocation == '/login';
      if (!loggedIn && !atLogin) return '/login';
      if (loggedIn && atLogin) return state.isAdmin ? '/admin' : '/home';
      // Guard admin routes: redirect non-admin users to /home
      final isAdminRoute = routerState.matchedLocation.startsWith('/admin');
      if (loggedIn && isAdminRoute && !state.isAdmin) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _page(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) =>
            _page(state, const CustomerHomeScreen()),
      ),
      GoRoute(
        path: '/menu',
        pageBuilder: (context, state) => _page(state, const MenuScreenRustic()),
      ),
      GoRoute(
        path: '/menu/:itemId',
        pageBuilder: (context, state) => _page(
          state,
          MenuItemDetailScreen(itemId: state.pathParameters['itemId']!),
        ),
      ),
      GoRoute(
        path: '/cart',
        pageBuilder: (context, state) => _page(state, const CartScreen()),
      ),
      GoRoute(
        path: '/booking',
        pageBuilder: (context, state) =>
            _page(state, const BookingScreenRustic()),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) =>
            _page(state, const ProfileScreenRustic()),
      ),
      GoRoute(
        path: '/wishlist',
        pageBuilder: (context, state) => _page(state, const WishlistScreen()),
      ),
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) =>
            _page(state, const AdminDashboardScreenRustic()),
      ),
      GoRoute(
        path: '/admin/menu',
        pageBuilder: (context, state) => _page(state, const ManageMenuScreen()),
      ),
      GoRoute(
        path: '/admin/reservations',
        pageBuilder: (context, state) =>
            _page(state, const ReservationManagementScreen()),
      ),
      GoRoute(
        path: '/admin/feedback',
        pageBuilder: (context, state) =>
            _page(state, const FeedbackManagementScreen()),
      ),
      GoRoute(
        path: '/admin/tables',
        pageBuilder: (context, state) =>
            _page(state, const TableManagementScreen()),
      ),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Route not found'))),
  );
}

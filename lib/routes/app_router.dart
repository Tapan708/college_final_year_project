// lib/routes/app_router.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/home/screens/home_shell.dart';
import '../features/home/screens/home_screen.dart';
import '../features/hotels/screens/hotel_detail_screen.dart';
import '../features/hotels/screens/package_detail_screen.dart';
import '../features/hotels/screens/search_screen.dart';
import '../features/bookings/screens/booking_form_screen.dart';
import '../features/bookings/screens/booking_summary_screen.dart';
import '../features/bookings/screens/my_bookings_screen.dart';
import '../features/payments/screens/my_payments_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../services/supabase_service.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final user = SupabaseService.currentUser;
      final isLoggedIn = user != null;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/splash';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && state.matchedLocation == '/splash') return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/search',
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: '/my-bookings',
            builder: (context, state) => const MyBookingsScreen(),
          ),
          GoRoute(
            path: '/my-payments',
            builder: (context, state) => const MyPaymentsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/hotel/:hotelId',
        builder: (context, state) =>
            HotelDetailScreen(hotelId: state.pathParameters['hotelId']!),
      ),
      GoRoute(
        path: '/package/:packageId',
        builder: (context, state) =>
            PackageDetailScreen(packageId: state.pathParameters['packageId']!),
      ),
      GoRoute(
        path: '/book/:packageId',
        builder: (context, state) =>
            BookingFormScreen(packageId: state.pathParameters['packageId']!),
      ),
      GoRoute(
        path: '/booking-summary',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingSummaryScreen(data: extra);
        },
      ),
      // GoRoute(
      //   path: '/booking-details/:bookingId',
      //   builder: (context, state) =>
      //       BookingDetailsScreen(bookingId: state.pathParameters['bookingId']!),
      // ),
    ],
  );
});

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/orders/presentation/pages/admin_screen.dart'; // استيراد شاشة المدير
import '../../features/orders/presentation/pages/profile_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/orders/presentation/pages/custom_order_screen.dart';
import '../../features/orders/presentation/pages/order_tracking_screen.dart';

class AppRouter {
  static GoRouter create({
    required VoidCallback onToggleTheme,
    required VoidCallback onToggleLocale,
  }) => GoRouter(
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => HomeScreen(
          onToggleTheme: onToggleTheme,
          onToggleLocale: onToggleLocale,
        ),
      ),
      GoRoute(
        path: '/custom-order',
        name: 'custom-order',
        builder: (context, state) => CustomOrderScreen(
          initialStoreName: state.uri.queryParameters['store'],
        ),
      ),
      GoRoute(
        path: '/tracking/:orderId',
        name: 'tracking',
        builder: (context, state) =>
            OrderTrackingScreen(orderId: state.pathParameters['orderId']!),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/admin-stores',
        name: 'admin-stores',
        builder: (context, state) => const AdminLoginScreen(),
      ),
    ],
  );
}
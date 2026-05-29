import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'features/pharmacy/models/pharmacy_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'core/services/firebase_service.dart';
import 'features/auth/auth_screen.dart';
import 'features/home/home_screen.dart';
import 'features/pharmacy/pharmacy_screen.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/auth/models/user_model.dart';
import 'features/pharmacist_dashboard/dashboard_screen.dart';
import 'features/pharmacist_dashboard/pharmacy_orders_screen.dart';
import 'features/pharmacist_dashboard/pharmacy_profile_screen.dart';
import 'features/pharmacist_dashboard/pharmacy_history_screen.dart';
import 'features/pharmacist_dashboard/pharmacy_stock_screen.dart';
import 'features/admin_dashboard/admin_dashboard_screen.dart';
import 'core/services/database_seed_service.dart';
import 'features/home/duty_pharmacies_screen.dart';
import 'features/prescription/views/send_prescription_screen.dart';
import 'features/prescription/views/my_prescriptions_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  
  // Auto-generate collections and seed data
  await DatabaseSeedService.seedDatabase();
  
  runApp(
    BlocProvider(
      create: (context) => AuthBloc(),
      child: const MyApp(),
    ),
  );
}

// Global Navigator Key for context access if needed
final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

// Setup role-based routing
final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/auth',
  redirect: (context, state) {
    final authState = context.read<AuthBloc>().state;
    final isLoggingIn = state.matchedLocation == '/auth';

    if (authState.status == AuthStatus.loading) return null;

    if (authState.status == AuthStatus.unauthenticated) {
      return isLoggingIn ? null : '/auth';
    }

    if (authState.status == AuthStatus.authenticated) {
      if (isLoggingIn) {
        final role = authState.user?.role;
        switch (role) {
          case UserRole.admin:
            return '/admin';
          case UserRole.pharmacist:
            return '/pharmacist';
          case UserRole.patient:
          default:
            return '/';
        }
      }
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/auth',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/pharmacist',
      builder: (context, state) => const PharmacistDashboard(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboard(),
    ),
    GoRoute(
      path: '/pharmacies',
      builder: (context, state) => const PharmacyScreen(),
    ),
    GoRoute(
      path: '/duty-pharmacies',
      builder: (context, state) => const DutyPharmaciesScreen(),
    ),
    GoRoute(
      path: '/send-prescription',
      builder: (context, state) => const SendPrescriptionScreen(),
    ),
    GoRoute(
      path: '/my-requests',
      builder: (context, state) => const MyPrescriptionsScreen(),
    ),
    GoRoute(
      path: '/pharmacy-orders',
      builder: (context, state) {
        final pharmacyId = state.extra as String;
        return PharmacyOrdersScreen(pharmacyId: pharmacyId);
      },
    ),
    GoRoute(
      path: '/pharmacy-profile',
      builder: (context, state) {
        final pharmacy = state.extra as PharmacyModel;
        return PharmacyProfileScreen(pharmacy: pharmacy);
      },
    ),
    GoRoute(
      path: '/pharmacy-history',
      builder: (context, state) {
        final pharmacyId = state.extra as String;
        return PharmacyHistoryScreen(pharmacyId: pharmacyId);
      },
    ),
    GoRoute(
      path: '/pharmacy-stock',
      builder: (context, state) => const PharmacyStockScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Force refresh router on auth state change
        GoRouter.of(_rootNavigatorKey.currentContext!).refresh();
      },
      child: MaterialApp.router(
        title: 'Allopharm',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        routerConfig: _router,
      ),
    );
  }
}

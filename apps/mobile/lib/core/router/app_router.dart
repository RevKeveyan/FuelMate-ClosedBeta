import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/activity_screen.dart';
import '../../features/profile/screens/settings_screen.dart';
import '../../features/stations/screens/map_screen.dart';
import '../../features/stations/screens/station_detail_screen.dart';
import '../../features/stations/screens/update_price_screen.dart';
import '../../features/favorites/screens/favorites_screen.dart';
import '../../features/cars/screens/cars_screen.dart';
import '../../features/fuel_journal/screens/fuel_journal_screen.dart';
import '../../features/statistics/screens/statistics_screen.dart';

bool _requiresAuth(String path) {
  if (path.contains('/update-price')) return true;
  const protected = {
    '/fuel-journal',
    '/cars',
    '/statistics',
    '/activity',
    '/favorites',
    '/settings',
  };
  return protected.contains(path);
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: auth.isAuthenticated || auth.isGuest ? '/home' : '/login',
    redirect: (context, state) {
      final path = state.uri.path;
      if (!auth.isAuthenticated && _requiresAuth(path)) {
        return '/login';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const MapScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
          GoRoute(
            path: '/stations/:id',
            builder: (_, state) => StationDetailScreen(stationId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/stations/:id/update-price',
            builder: (_, state) => UpdatePriceScreen(stationId: state.pathParameters['id']!),
          ),
          GoRoute(path: '/fuel-journal', builder: (_, __) => const FuelJournalScreen()),
          GoRoute(path: '/activity', builder: (_, __) => const ActivityScreen()),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
          GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen()),
          GoRoute(path: '/cars', builder: (_, __) => const CarsScreen()),
          GoRoute(path: '/statistics', builder: (_, __) => const StatisticsScreen()),
        ],
      ),
    ],
  );
});

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexFromLocation(GoRouterState.of(context).uri.path),
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/profile');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Map'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  int _indexFromLocation(String path) {
    if (path.startsWith('/profile') ||
        path.startsWith('/fuel') ||
        path.startsWith('/activity') ||
        path.startsWith('/settings') ||
        path.startsWith('/favorites') ||
        path.startsWith('/cars') ||
        path.startsWith('/statistics')) {
      return 1;
    }
    return 0;
  }
}

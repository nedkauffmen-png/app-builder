import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/game_state_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/logistics_screen.dart';
import 'screens/hub_screen.dart';
import 'theme/app_theme.dart';

// ─── Router ────────────────────────────────────────────────────────────────

final _router = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) => _AppShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: DashboardScreen()),
        ),
        GoRoute(
          path: '/logistics',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: LogisticsScreen()),
        ),
        GoRoute(
          path: '/hub',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HubScreen()),
        ),
      ],
    ),
  ],
);

// ─── Root Widget ───────────────────────────────────────────────────────────

class GalaxyFleetApp extends ConsumerWidget {
  const GalaxyFleetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kick off anonymous sign-in as soon as the app launches.
    ref.listen<AsyncValue<String?>>(authStateProvider, (_, next) {
      next.whenData((uid) {
        if (uid == null) {
          ref.read(gameStateProvider.notifier).signIn();
        }
      });
    });

    return MaterialApp.router(
      title: 'Galaxy Fleet Executive',
      theme: AppTheme.dark,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return MediaQuery(
          // Prevent system font-size scaling from breaking layouts.
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.of(context).textScaler.scale(1.0).clamp(0.85, 1.15),
            ),
          ),
          child: child!,
        );
      },
    );
  }
}

// ─── App Shell (Bottom Nav) ────────────────────────────────────────────────

class _AppShell extends StatelessWidget {
  final Widget child;
  const _AppShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Scaffold(
      body: child,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: AppTheme.bgCardBorder),
          NavigationBar(
            selectedIndex: _indexForPath(location),
            onDestinationSelected: (i) => _navigate(context, i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.rocket_launch_outlined),
                selectedIcon: Icon(Icons.rocket_launch_rounded),
                label: 'Logistics',
              ),
              NavigationDestination(
                icon: Icon(Icons.groups_outlined),
                selectedIcon: Icon(Icons.groups_rounded),
                label: 'Hub',
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _indexForPath(String path) {
    if (path.startsWith('/logistics')) return 1;
    if (path.startsWith('/hub')) return 2;
    return 0;
  }

  void _navigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
      case 1:
        context.go('/logistics');
      case 2:
        context.go('/hub');
    }
  }
}

// ─── Mono Text Style Helper ────────────────────────────────────────────────

extension SciFiTextStyle on TextStyle {
  TextStyle get orbitron => copyWith(
        fontFamily: GoogleFonts.orbitron().fontFamily,
      );
}

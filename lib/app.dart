import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/blueprint_model.dart';
import 'models/sector_model.dart';
import 'providers/game_state_provider.dart';
import 'screens/home_screen.dart';
import 'screens/pricing_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/logistics_screen.dart';
import 'screens/ship_yard_screen.dart';
import 'screens/galaxy_map_screen.dart';
import 'screens/hub_screen.dart';
import 'screens/combat_terminal_screen.dart';
import 'theme/app_theme.dart';

// ─── Router Definition ─────────────────────────────────────────────────────

final _router = GoRouter(
  // Landing page is the home screen; authenticated users can deep-link
  // directly into the shell via any /dashboard, /logistics, etc. path.
  initialLocation: '/',
  routes: [
    // ── Home page (full-screen, no bottom nav) ────────────────────────────
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),

    // ── Pricing page (full-screen, no bottom nav) ─────────────────────────
    GoRoute(
      path: '/pricing',
      builder: (context, state) => const PricingScreen(),
    ),

    // ── Main shell (5-tab bottom nav) ─────────────────────────────────────
    ShellRoute(
      builder: (context, state, child) => _AppShell(
        currentLocation: state.uri.path,
        child: child,
      ),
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
          path: '/shipyard',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ShipYardScreen()),
        ),
        GoRoute(
          path: '/galaxy',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: GalaxyMapScreen()),
        ),
        GoRoute(
          path: '/hub',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HubScreen()),
        ),
      ],
    ),

    // ── Combat Terminal (full-screen, no bottom nav) ───────────────────────
    GoRoute(
      path: '/combat',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final fleet = extra['fleet'] as BlueprintModel? ??
            BlueprintModel.defaultBlueprint;
        final sector = extra['sector'] as SectorModel? ??
            SectorModel.galaxyMap.first;
        return CombatTerminalScreen(playerFleet: fleet, sector: sector);
      },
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
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(
            MediaQuery.of(context).textScaler.scale(1.0).clamp(0.85, 1.15),
          ),
        ),
        child: child!,
      ),
    );
  }
}

// ─── App Shell ─────────────────────────────────────────────────────────────

class _AppShell extends StatelessWidget {
  final String currentLocation;
  final Widget child;

  const _AppShell({required this.currentLocation, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: AppTheme.bgCardBorder),
          NavigationBar(
            selectedIndex: _indexFor(currentLocation),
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
                icon: Icon(Icons.precision_manufacturing_outlined),
                selectedIcon: Icon(Icons.precision_manufacturing_rounded),
                label: 'Ship Yard',
              ),
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map_rounded),
                label: 'Galaxy',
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

  int _indexFor(String path) {
    if (path.startsWith('/logistics')) return 1;
    if (path.startsWith('/shipyard')) return 2;
    if (path.startsWith('/galaxy')) return 3;
    if (path.startsWith('/hub')) return 4;
    return 0;
  }

  void _navigate(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
      case 1:
        context.go('/logistics');
      case 2:
        context.go('/shipyard');
      case 3:
        context.go('/galaxy');
      case 4:
        context.go('/hub');
    }
  }
}

// ─── Mono Text Style Helper ────────────────────────────────────────────────

extension SciFiTextStyle on TextStyle {
  TextStyle get orbitron =>
      copyWith(fontFamily: GoogleFonts.orbitron().fontFamily);
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import 'features/bookings/booking_screen.dart';
import 'features/bookings/bookings_screen.dart';
import 'features/demo/demo_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/new_booking/new_booking_screen.dart';
import 'features/new_booking/review_screen.dart';
import 'features/setup/setup_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Runs the redirect again when a demo is created or left.
  final demoId = ValueNotifier(ref.read(demoIdProvider));
  ref.listen(demoIdProvider, (_, next) => demoId.value = next);

  final router = GoRouter(
    initialLocation: '/explore',
    refreshListenable: demoId,
    redirect: (context, state) {
      final isSetup = state.matchedLocation == '/setup';
      if (demoId.value == null) return isSetup ? null : '/setup';
      return isSetup ? '/explore' : null;
    },
    routes: [
      GoRoute(path: '/setup', builder: (_, _) => const SetupScreen()),
      GoRoute(
        path: '/book/:serviceId',
        builder: (_, state) =>
            NewBookingScreen(serviceId: state.pathParameters['serviceId']!),
      ),
      GoRoute(
        path: '/book/:serviceId/review',
        builder: (_, state) =>
            ReviewScreen(serviceId: state.pathParameters['serviceId']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (_, _) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (_, _) => const BookingsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) =>
                        BookingScreen(bookingId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/demo', builder: (_, _) => const DemoScreen()),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    demoId.dispose();
  });
  return router;
});

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outline,
              width: 1.5,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            // Tapping the open tab again goes back to its first screen.
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
            NavigationDestination(
              icon: Icon(Icons.event_note),
              label: 'Bookings',
            ),
            NavigationDestination(icon: Icon(Icons.link), label: 'Demo'),
          ],
        ),
      ),
    );
  }
}

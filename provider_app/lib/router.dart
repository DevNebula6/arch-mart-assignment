import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import 'features/demo/demo_screen.dart';
import 'features/requests/request_screen.dart';
import 'features/requests/requests_screen.dart';
import 'features/setup/setup_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Runs the redirect again when a demo is joined or left.
  final demoId = ValueNotifier(ref.read(demoIdProvider));
  ref.listen(demoIdProvider, (_, next) => demoId.value = next);

  final router = GoRouter(
    initialLocation: '/inbox',
    refreshListenable: demoId,
    redirect: (context, state) {
      final isSetup = state.matchedLocation == '/setup';
      if (demoId.value == null) return isSetup ? null : '/setup';
      return isSetup ? '/inbox' : null;
    },
    routes: [
      GoRoute(path: '/setup', builder: (_, _) => const SetupScreen()),
      GoRoute(path: '/demo', builder: (_, _) => const DemoScreen()),
      GoRoute(
        path: '/requests/:id',
        builder: (_, state) =>
            RequestScreen(bookingId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                builder: (_, _) => RequestsScreen(
                  title: 'Visit requests',
                  message: 'Accept the visits you can take.',
                  image: Art.clipboard,
                  emptyTitle: 'No new requests',
                  emptyMessage: 'Refresh to check for new visits.',
                  filter: (status) => status == BookingStatus.requested,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/active',
                builder: (_, _) => RequestsScreen(
                  title: 'Active visits',
                  message: 'Jobs you have accepted or started.',
                  image: Art.toolbox,
                  emptyTitle: 'No active visits',
                  emptyMessage: 'Visits you accept will show here.',
                  filter: (status) => status.isActive,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (_, _) => RequestsScreen(
                  title: 'History',
                  message: 'Every visit that is closed.',
                  image: Art.stamper,
                  emptyTitle: 'No past visits',
                  emptyMessage: 'Finished and declined visits will show here.',
                  filter: (status) => status.isClosed,
                ),
              ),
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
          onDestinationSelected: shell.goBranch,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
            NavigationDestination(icon: Icon(Icons.build), label: 'Active'),
            NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          ],
        ),
      ),
    );
  }
}

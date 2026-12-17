import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> refresh() =>
        refreshWithMessage(context, () => ref.refresh(bookingsProvider.future));

    return Scaffold(
      appBar: ArtHeader(
        title: 'My bookings',
        message: 'Follow each visit from request to repair.',
        image: Art.toolbox,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: refresh,
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(bookingsProvider),
        onRetry: () => ref.invalidate(bookingsProvider),
        builder: (bookings) => RefreshIndicator(
          onRefresh: refresh,
          child: bookings.isEmpty
              ? MessageView(
                  image: Art.clipboard,
                  title: 'No bookings yet',
                  message: 'Choose a service to request your first visit.',
                  buttonLabel: 'Browse services',
                  onPressed: () => context.go('/explore'),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final booking in bookings)
                      BookingSlip(
                        booking: booking,
                        onTap: () => context.go('/bookings/${booking.id}'),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

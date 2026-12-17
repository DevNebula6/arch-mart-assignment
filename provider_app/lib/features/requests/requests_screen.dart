import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

/// Lists the bookings that match [filter]. Used for all three tabs.
class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({
    super.key,
    required this.title,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.filter,
  });

  final String title;
  final String emptyTitle;
  final String emptyMessage;
  final bool Function(BookingStatus status) filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> refresh() =>
        refreshWithMessage(context, () => ref.refresh(bookingsProvider.future));

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: refresh,
          ),
          IconButton(
            icon: const Icon(Icons.link),
            tooltip: 'Demo',
            onPressed: () => context.push('/demo'),
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(bookingsProvider),
        onRetry: () => ref.invalidate(bookingsProvider),
        builder: (allBookings) {
          final bookings = allBookings
              .where((booking) => filter(booking.status))
              .toList();

          return RefreshIndicator(
            onRefresh: refresh,
            child: bookings.isEmpty
                ? MessageView(
                    icon: Icons.inbox,
                    title: emptyTitle,
                    message: emptyMessage,
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final booking in bookings)
                        _RequestCard(booking: booking),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(booking.serviceName),
        subtitle: Text('${booking.areaName}\n${booking.slotLabel}'),
        isThreeLine: true,
        trailing: StatusChip(booking.status),
        onTap: () => context.push('/requests/${booking.id}'),
      ),
    );
  }
}

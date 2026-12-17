import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

import 'booking_progress.dart';

class BookingScreen extends ConsumerWidget {
  const BookingScreen({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this visit?'),
        content: const Text('The provider will not be able to accept it.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep visit'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel visit'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref
        .read(bookingActionProvider(bookingId).notifier)
        .send(BookingAction.cancel, booking.version);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = ref.watch(bookingActionProvider(bookingId));

    Future<void> refresh() {
      ref.invalidate(bookingsProvider);
      return refreshWithMessage(
        context,
        () => ref.refresh(bookingProvider(bookingId).future),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track your visit'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: action.isLoading ? null : refresh,
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(bookingProvider(bookingId)),
        onRetry: () => ref.invalidate(bookingProvider(bookingId)),
        builder: (booking) => RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(booking.status),
              ),
              BookingProgress(status: booking.status),
              const SizedBox(height: 16),
              BookingDetailsCard(booking),
              const SizedBox(height: 16),
              if (action.hasError) ...[
                Text(errorMessage(action.error!)),
                const SizedBox(height: 16),
              ],
              if (booking.status == BookingStatus.requested)
                TextButton(
                  onPressed: action.isLoading
                      ? null
                      : () => _cancel(context, ref, booking),
                  child: Text(
                    action.isLoading ? 'Cancelling...' : 'Cancel visit',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

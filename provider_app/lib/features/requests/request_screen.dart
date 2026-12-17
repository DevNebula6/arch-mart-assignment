import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class RequestScreen extends ConsumerWidget {
  const RequestScreen({super.key, required this.bookingId});

  final String bookingId;

  void _send(WidgetRef ref, Booking booking, BookingAction action) {
    ref
        .read(bookingActionProvider(bookingId).notifier)
        .send(action, booking.version);
  }

  Future<void> _decline(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Decline this request?'),
        content: const Text('The customer will see that it was declined.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep request'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    _send(ref, booking, BookingAction.decline);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider(bookingId));
    final action = ref.watch(bookingActionProvider(bookingId));
    final isBusy = booking.isLoading || action.isLoading;

    Future<void> refresh() {
      ref.invalidate(bookingsProvider);
      return refreshWithMessage(
        context,
        () => ref.refresh(bookingProvider(bookingId).future),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: isBusy ? null : refresh,
          ),
        ],
      ),
      body: AsyncView(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(bookingId)),
        builder: (booking) => RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              BookingJobCard(booking: booking, copyName: 'Provider copy'),
            ],
          ),
        ),
      ),
      bottomNavigationBar: booking.hasValue
          ? _buildActions(context, ref, booking.requireValue, action, isBusy)
          : null,
    );
  }

  Widget? _buildActions(
    BuildContext context,
    WidgetRef ref,
    Booking booking,
    AsyncValue<void> action,
    bool isBusy,
  ) {
    if (booking.status.isClosed) {
      return action.hasError ? ActionBar(error: action.error) : null;
    }

    // The next step the provider can take from this status.
    final (nextAction, label) = switch (booking.status) {
      BookingStatus.requested => (BookingAction.accept, 'Accept visit'),
      BookingStatus.accepted => (BookingAction.start, 'Start visit'),
      _ => (BookingAction.complete, 'Complete visit'),
    };

    return ActionBar(
      error: action.error,
      child: Row(
        children: [
          if (booking.status == BookingStatus.requested) ...[
            Expanded(
              flex: 2,
              child: OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => _decline(context, ref, booking),
                child: const Text('Decline'),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 3,
            child: FilledButton(
              onPressed: isBusy ? null : () => _send(ref, booking, nextAction),
              child: Text(action.isLoading ? 'Updating...' : label),
            ),
          ),
        ],
      ),
    );
  }
}

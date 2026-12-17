import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import '../models/booking.dart';
import 'api_providers.dart';

final bookingsProvider = FutureProvider.autoDispose<List<Booking>>(
  (ref) => ref.watch(bookingRepositoryProvider).getBookings(),
);

final bookingProvider = AsyncNotifierProvider.autoDispose
    .family<BookingController, Booking, String>(BookingController.new);

/// Loads one booking.
class BookingController extends AsyncNotifier<Booking> {
  BookingController(this.bookingId);

  final String bookingId;

  @override
  Future<Booking> build() {
    // On the first load, show the booking from the list while waiting.
    if (!state.hasValue) {
      final booking = _findInList();
      if (booking != null) {
        state = AsyncData(booking);
        // Back to loading, which keeps the booking as the old value.
        state = const AsyncLoading();
      }
    }
    return ref.watch(bookingRepositoryProvider).getBooking(bookingId);
  }

  Booking? _findInList() {
    if (!ref.read(bookingsProvider.exists)) return null;
    final bookings = ref.read(bookingsProvider).value ?? [];
    return bookings.where((booking) => booking.id == bookingId).firstOrNull;
  }

  void setBooking(Booking booking) => state = AsyncData(booking);
}

final bookingActionProvider = NotifierProvider.autoDispose
    .family<BookingActionController, AsyncValue<void>, String>(
      BookingActionController.new,
    );

/// Sends accept, start, complete, decline and cancel for one booking.
class BookingActionController extends Notifier<AsyncValue<void>> {
  BookingActionController(this.bookingId);

  final String bookingId;

  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> send(BookingAction action, int expectedVersion) async {
    if (state.isLoading) return;
    state = const AsyncLoading();

    // Finish the request even if the user leaves the screen.
    final link = ref.keepAlive();
    state = await AsyncValue.guard(() => _send(action, expectedVersion));
    ref.invalidate(bookingsProvider);
    link.close();
  }

  Future<void> _send(BookingAction action, int expectedVersion) async {
    try {
      final booking = await ref
          .read(bookingRepositoryProvider)
          .sendAction(bookingId, action, expectedVersion);
      ref.read(bookingProvider(bookingId).notifier).setBooking(booking);
    } on ApiException catch (error) {
      // Load the latest status before the user can try again.
      if (error.isBookingChanged) {
        ref.invalidate(bookingProvider(bookingId));
        await ref.read(bookingProvider(bookingId).future);
      }
      rethrow;
    }
  }
}

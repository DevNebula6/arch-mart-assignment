import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import 'fakes.dart';

void main() {
  test('shows the booking from the list, then the latest one', () async {
    final bookings = FakeBookingRepository();
    final container = ProviderContainer.test(
      retry: (retryCount, error) => null,
      overrides: [bookingRepositoryProvider.overrideWithValue(bookings)],
    );
    container.listen(bookingsProvider, (_, _) {});
    await container.read(bookingsProvider.future);

    bookings.changeStatus(BookingStatus.accepted);
    final provider = bookingProvider('bk-1');
    container.listen(provider, (_, _) {});

    expect(container.read(provider).isLoading, true);
    expect(container.read(provider).value?.status, BookingStatus.requested);

    await pumpEventQueue();
    expect(container.read(provider).isLoading, false);
    expect(container.read(provider).value?.status, BookingStatus.accepted);

    // A failed refresh reports the error so the app can show a message.
    bookings.error = const ApiException('MOCK_UNAVAILABLE', 'Unavailable');
    await expectLater(
      container.refresh(provider.future),
      throwsA(isA<ApiException>()),
    );
  });
}

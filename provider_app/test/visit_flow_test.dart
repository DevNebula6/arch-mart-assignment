import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider_app/app.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  late FakeBookingRepository bookings;

  setUp(() => bookings = FakeBookingRepository());

  Future<void> openRequest(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'demo_id': 'demo-1'});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          catalogRepositoryProvider.overrideWithValue(FakeCatalogRepository()),
          bookingRepositoryProvider.overrideWithValue(bookings),
        ],
        child: const ProviderApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electrical check-up'));
    await tester.pumpAndSettle();
  }

  testWidgets('accepts, starts and completes a visit', (tester) async {
    await openRequest(tester);

    for (final button in ['Accept visit', 'Start visit', 'Complete visit']) {
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }

    expect(find.text('Completed'), findsOneWidget);
    expect(bookings.booking.status, BookingStatus.completed);
  });

  testWidgets('shows the latest status when the customer cancelled first', (
    tester,
  ) async {
    await openRequest(tester);
    bookings.changeStatus(BookingStatus.cancelled);

    await tester.tap(find.text('Accept visit'));
    await tester.pumpAndSettle();

    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.textContaining('This booking was changed'), findsOneWidget);
    expect(find.text('Accept visit'), findsNothing);
    expect(bookings.booking.status, BookingStatus.cancelled);
  });
}

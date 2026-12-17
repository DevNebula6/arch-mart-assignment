import 'package:customer_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  late FakeBookingRepository bookings;

  setUp(() => bookings = FakeBookingRepository());

  Future<void> openReview(WidgetTester tester) async {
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
        child: const CustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Electrical check-up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 AM'));
    await tester.tap(find.text('Bopal'));
    await tester.pump();
    await tester.tap(find.text('Review visit'));
    await tester.pumpAndSettle();
  }

  testWidgets('retry after a lost response does not create a second booking', (
    tester,
  ) async {
    bookings.createErrors.add(
      const ApiException('NO_CONNECTION', 'Could not reach the server.'),
    );
    await openReview(tester);

    await tester.tap(find.text('Request visit'));
    await tester.pumpAndSettle();
    expect(find.text('Could not reach the server.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Track your visit'), findsOneWidget);
    expect(find.text('bk-1'), findsOneWidget);
    expect(bookings.bookings, hasLength(1));
    expect(bookings.requestIds, hasLength(2));
    expect(bookings.requestIds.toSet(), hasLength(1));
  });

  testWidgets('asks for another time when the slot is taken', (tester) async {
    bookings.createErrors.add(
      const ApiException('SLOT_UNAVAILABLE', 'Select an available time.'),
    );
    await openReview(tester);

    await tester.tap(find.text('Request visit'));
    await tester.pumpAndSettle();
    expect(find.text('Select an available time.'), findsOneWidget);

    await tester.tap(find.text('Choose another time'));
    await tester.pumpAndSettle();
    expect(find.text('New booking'), findsOneWidget);
  });
}

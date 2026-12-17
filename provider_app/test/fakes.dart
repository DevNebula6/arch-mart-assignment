import 'package:shared/shared.dart';

class FakeCatalogRepository implements CatalogRepository {
  @override
  Future<Catalog> getCatalog() async {
    return const Catalog(services: [], areas: [], noteOptions: []);
  }

  @override
  Future<List<Slot>> getSlots(String serviceId) async => [];
}

/// Holds one booking and checks the version like the real API does.
class FakeBookingRepository implements BookingRepository {
  Booking booking = _booking(BookingStatus.requested, 1);
  ApiException? error;

  void changeStatus(BookingStatus status) {
    booking = _booking(status, booking.version + 1);
  }

  @override
  Future<List<Booking>> getBookings() async => [booking];

  @override
  Future<Booking> getBooking(String id) async {
    if (error != null) throw error!;
    return booking;
  }

  @override
  Future<Booking> sendAction(
    String bookingId,
    BookingAction action,
    int expectedVersion,
  ) async {
    if (expectedVersion != booking.version) {
      throw const ApiException('STALE_VERSION', 'Refresh the booking.');
    }
    changeStatus(switch (action) {
      BookingAction.accept => BookingStatus.accepted,
      BookingAction.start => BookingStatus.inProgress,
      BookingAction.complete => BookingStatus.completed,
      BookingAction.decline => BookingStatus.declined,
      BookingAction.cancel => BookingStatus.cancelled,
    });
    return booking;
  }

  @override
  Future<Booking> createBooking({
    required String serviceId,
    required String slotId,
    required String areaId,
    required String clientRequestId,
    String? noteCode,
  }) => throw UnimplementedError();
}

Booking _booking(BookingStatus status, int version) {
  return Booking(
    id: 'bk-1',
    serviceId: 'service-electrical',
    serviceName: 'Electrical check-up',
    slotLabel: '10 AM',
    areaName: 'Bopal',
    noteCode: null,
    visitFeePaise: 34900,
    status: status,
    version: version,
  );
}

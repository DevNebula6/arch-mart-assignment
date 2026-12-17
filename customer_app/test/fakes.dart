import 'package:shared/shared.dart';

class FakeCatalogRepository implements CatalogRepository {
  @override
  Future<Catalog> getCatalog() async {
    return const Catalog(
      services: [
        Service(
          id: 'service-electrical',
          name: 'Electrical check-up',
          category: 'Electrical',
          description: 'Find an electrical issue.',
          visitFeePaise: 34900,
        ),
      ],
      areas: [Area(id: 'area-bopal', name: 'Bopal')],
      noteOptions: [],
    );
  }

  @override
  Future<List<Slot>> getSlots(String serviceId) async {
    return const [
      Slot(id: 'slot-am', label: '10 AM', available: true),
      Slot(id: 'slot-full', label: '4 PM', available: false),
    ];
  }
}

/// Keeps bookings by request ID like the real API does. Errors added to
/// [createErrors] are thrown first, one for each submit.
class FakeBookingRepository implements BookingRepository {
  final bookings = <String, Booking>{};
  final requestIds = <String>[];
  final createErrors = <ApiException>[];

  @override
  Future<Booking> createBooking({
    required String serviceId,
    required String slotId,
    required String areaId,
    required String clientRequestId,
    String? noteCode,
  }) async {
    requestIds.add(clientRequestId);
    final booking = bookings.putIfAbsent(
      clientRequestId,
      () => Booking(
        id: 'bk-${bookings.length + 1}',
        serviceId: 'service-electrical',
        serviceName: 'Electrical check-up',
        slotLabel: '10 AM',
        areaName: 'Bopal',
        noteCode: noteCode,
        visitFeePaise: 34900,
        status: BookingStatus.requested,
        version: 1,
      ),
    );
    // The booking is already saved here, as if only the response was lost.
    if (createErrors.isNotEmpty) throw createErrors.removeAt(0);
    return booking;
  }

  @override
  Future<List<Booking>> getBookings() async => bookings.values.toList();

  @override
  Future<Booking> getBooking(String id) async {
    return bookings.values.firstWhere((booking) => booking.id == id);
  }

  @override
  Future<Booking> sendAction(
    String bookingId,
    BookingAction action,
    int expectedVersion,
  ) => throw UnimplementedError();
}

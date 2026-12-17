import '../api/api_client.dart';
import '../models/booking.dart';

class BookingRepository {
  BookingRepository(this._api);

  final ApiClient _api;

  Future<List<Booking>> getBookings() async {
    final data = await _api.get('/v1/bookings');
    return [for (final item in data) Booking.fromJson(item)];
  }

  Future<Booking> getBooking(String id) async {
    return Booking.fromJson(await _api.get('/v1/bookings/$id'));
  }

  /// Sending the same [clientRequestId] again returns the booking that was
  /// already created, so a retry never makes a second one.
  Future<Booking> createBooking({
    required String serviceId,
    required String slotId,
    required String areaId,
    required String clientRequestId,
    String? noteCode,
  }) async {
    final data = await _api.post(
      '/v1/bookings',
      body: {
        'serviceId': serviceId,
        'slotId': slotId,
        'areaId': areaId,
        'clientRequestId': clientRequestId,
        'noteCode': ?noteCode,
      },
    );
    return Booking.fromJson(data);
  }

  Future<Booking> sendAction(
    String bookingId,
    BookingAction action,
    int expectedVersion,
  ) async {
    final data = await _api.post(
      '/v1/bookings/$bookingId/actions',
      body: {'action': action.apiValue, 'expectedVersion': expectedVersion},
    );
    return Booking.fromJson(data);
  }
}

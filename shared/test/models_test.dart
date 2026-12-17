import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('reads a booking from the API', () {
    final booking = Booking.fromJson({
      'id': 'bk-1',
      'serviceId': 'service-electrical',
      'serviceName': 'Electrical check-up',
      'slotLabel': 'Tomorrow, 10:00 AM – 12:00 PM',
      'areaName': 'Bopal, Ahmedabad',
      'noteCode': null,
      'visitFeePaise': 34900,
      'status': 'IN_PROGRESS',
      'version': 3,
    });

    expect(booking.status, BookingStatus.inProgress);
    expect(booking.version, 3);
    expect(booking.noteCode, isNull);
  });

  test('shows fees in rupees', () {
    expect(formatFee(34900), '₹349');
    expect(formatFee(34950), '₹349.50');
  });
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  final request = RequestOptions(path: '/v1/bookings');

  test('reads the code and message sent by the API', () {
    final error = ApiException.fromDio(
      DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 409,
          data: {
            'error': {'code': 'STALE_VERSION', 'message': 'Refresh it.'},
          },
        ),
      ),
    );

    expect(error.code, 'STALE_VERSION');
    expect(error.isBookingChanged, isTrue);
  });

  test('uses a connection message when there is no response', () {
    final error = ApiException.fromDio(DioException(requestOptions: request));

    expect(error.code, 'NO_CONNECTION');
    expect(error.isBookingChanged, isFalse);
  });
}

import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.code, this.message);

  final String code;
  final String message;

  /// The booking was changed by the other app after we loaded it.
  bool get isBookingChanged =>
      code == 'STALE_VERSION' || code == 'INVALID_TRANSITION';

  bool get isSlotUnavailable => code == 'SLOT_UNAVAILABLE';

  factory ApiException.fromDio(DioException error) {
    final data = error.response?.data;
    if (data is Map && data['error'] is Map) {
      return ApiException(data['error']['code'], data['error']['message']);
    }
    if (error.response != null) {
      return const ApiException(
        'SERVER_ERROR',
        'The server had a problem. Please try again.',
      );
    }
    return const ApiException(
      'NO_CONNECTION',
      'Could not reach the server. Check your connection and try again.',
    );
  }

  @override
  String toString() => '$code: $message';
}

/// Text to show the user for any error.
String errorMessage(Object error) {
  if (error is! ApiException) {
    return 'Something went wrong. Please try again.';
  }
  if (error.code == 'MOCK_UNAVAILABLE') {
    return 'The server is unavailable right now. Please try again.';
  }
  if (error.isBookingChanged) {
    return 'This booking was changed. You are now seeing the latest status.';
  }
  return error.message;
}

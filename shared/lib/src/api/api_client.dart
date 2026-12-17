import 'package:dio/dio.dart';

import 'api_exception.dart';

const apiBaseUrl =
    'https://arcmart-flutter-hiring-mock.loyalbench16.chatgpt.site';

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, String>? headers}) {
    return _send(() => _dio.get(path, options: Options(headers: headers)));
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) {
    return _send(() => _dio.post(path, data: body));
  }

  /// Every response is wrapped in a "data" field, so it is unwrapped here.
  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data['data'];
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}

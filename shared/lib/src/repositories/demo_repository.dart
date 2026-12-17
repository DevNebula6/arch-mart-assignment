import '../api/api_client.dart';

class DemoRepository {
  DemoRepository(this._api);

  final ApiClient _api;

  Future<String> createDemo() async {
    final data = await _api.post('/v1/demo-sessions');
    return data['sessionId'];
  }

  /// Throws if the demo ID is not valid.
  Future<void> checkDemo(String demoId) async {
    await _api.get('/v1/bookings', headers: {'X-Demo-Session': demoId});
  }
}

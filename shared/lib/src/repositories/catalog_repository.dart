import '../api/api_client.dart';
import '../models/catalog.dart';

class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  Future<Catalog> getCatalog() async {
    return Catalog.fromJson(await _api.get('/v1/catalog'));
  }

  Future<List<Slot>> getSlots(String serviceId) async {
    final data = await _api.get('/v1/services/$serviceId/slots');
    return [for (final item in data) Slot.fromJson(item)];
  }
}

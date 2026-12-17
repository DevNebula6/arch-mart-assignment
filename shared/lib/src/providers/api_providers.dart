import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../models/catalog.dart';
import '../repositories/booking_repository.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/demo_repository.dart';
import 'demo_providers.dart';

/// 'homeowner' or 'partner'. Set in main() of each app.
final demoRoleProvider = Provider<String>((ref) => throw UnimplementedError());

/// When this is on, the next submit fails with a 503 from the mock API and the
/// switch turns itself off. It makes the retry easy to show in a demo.
final failNextSubmitProvider = NotifierProvider<FailNextSubmit, bool>(
  FailNextSubmit.new,
);

class FailNextSubmit extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'X-Demo-Session': ?ref.watch(demoIdProvider),
        'X-Demo-Role': ref.watch(demoRoleProvider),
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (options.method == 'POST' && ref.read(failNextSubmitProvider)) {
          options.headers['X-Mock-Scenario'] = 'unavailable';
          ref.read(failNextSubmitProvider.notifier).set(false);
        }
        handler.next(options);
      },
    ),
  );

  return ApiClient(dio);
});

final demoRepositoryProvider = Provider(
  (ref) => DemoRepository(ref.watch(apiClientProvider)),
);

final catalogRepositoryProvider = Provider(
  (ref) => CatalogRepository(ref.watch(apiClientProvider)),
);

final bookingRepositoryProvider = Provider(
  (ref) => BookingRepository(ref.watch(apiClientProvider)),
);

final catalogProvider = FutureProvider<Catalog>(
  (ref) => ref.watch(catalogRepositoryProvider).getCatalog(),
);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_providers.dart';

/// Set in main() of each app.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);

final demoIdProvider = NotifierProvider<DemoIdController, String?>(
  DemoIdController.new,
);

/// Keeps the current demo ID and saves it on the device.
class DemoIdController extends Notifier<String?> {
  static const _key = 'demo_id';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_key);

  Future<void> save(String demoId) async {
    await ref.read(sharedPreferencesProvider).setString(_key, demoId);
    state = demoId;
  }

  Future<void> clear() async {
    await ref.read(sharedPreferencesProvider).remove(_key);
    state = null;
  }
}

final demoSetupProvider =
    NotifierProvider.autoDispose<DemoSetupController, AsyncValue<void>>(
      DemoSetupController.new,
    );

/// Creates or joins a demo from the setup screen.
class DemoSetupController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> create() {
    return _run(() => ref.read(demoRepositoryProvider).createDemo());
  }

  Future<void> join(String demoId) {
    return _run(() async {
      await ref.read(demoRepositoryProvider).checkDemo(demoId);
      return demoId;
    });
  }

  Future<void> _run(Future<String> Function() getDemoId) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final demoId = await getDemoId();
      if (ref.mounted) await ref.read(demoIdProvider.notifier).save(demoId);
    });
    if (ref.mounted) state = result;
  }
}

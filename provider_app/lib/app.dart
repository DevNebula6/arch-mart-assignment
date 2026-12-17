import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';

class ProviderApp extends ConsumerWidget {
  const ProviderApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Visit Provider',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF8A3A28)),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

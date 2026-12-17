import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Visit Customer',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1B3A2D)),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

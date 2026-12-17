import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class DemoScreen extends ConsumerWidget {
  const DemoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoIdCard(),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: ref.read(demoIdProvider.notifier).clear,
            child: const Text('Join another demo'),
          ),
        ],
      ),
    );
  }
}

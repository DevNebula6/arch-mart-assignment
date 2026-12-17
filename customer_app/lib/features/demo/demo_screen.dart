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
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(
            'Enter this ID in the Service Provider app. Both apps will then '
            'show the same bookings.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          const DemoCard(),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: ref.read(demoIdProvider.notifier).clear,
            child: const Text('Start a new demo'),
          ),
        ],
      ),
    );
  }
}

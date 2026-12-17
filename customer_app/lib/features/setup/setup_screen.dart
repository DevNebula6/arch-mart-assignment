import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(demoSetupProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Book a home visit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Create a demo to start. You will get a demo ID to enter in the '
            'Service Provider app.',
          ),
          const SizedBox(height: 24),
          if (setup.hasError) ...[
            Text(errorMessage(setup.error!)),
            const SizedBox(height: 16),
          ],
          FilledButton(
            onPressed: setup.isLoading
                ? null
                : ref.read(demoSetupProvider.notifier).create,
            child: Text(setup.isLoading ? 'Creating demo...' : 'Create demo'),
          ),
        ],
      ),
    );
  }
}

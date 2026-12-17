import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _demoId = TextEditingController();

  @override
  void dispose() {
    _demoId.dispose();
    super.dispose();
  }

  void _join() {
    final demoId = _demoId.text.trim();
    if (demoId.isEmpty) return;
    ref.read(demoSetupProvider.notifier).join(demoId);
  }

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(demoSetupProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Join a demo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Enter the demo ID shown in the Customer app.'),
          const SizedBox(height: 24),
          TextField(
            controller: _demoId,
            autocorrect: false,
            enabled: !setup.isLoading,
            onSubmitted: (_) => _join(),
            decoration: InputDecoration(
              labelText: 'Demo ID',
              border: const OutlineInputBorder(),
              errorText: setup.hasError ? errorMessage(setup.error!) : null,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: setup.isLoading ? null : _join,
            child: Text(setup.isLoading ? 'Joining...' : 'Join demo'),
          ),
        ],
      ),
    );
  }
}

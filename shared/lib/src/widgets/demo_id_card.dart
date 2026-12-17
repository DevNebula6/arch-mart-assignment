import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/api_providers.dart';
import '../providers/demo_providers.dart';

/// Shows the current demo ID and the demo options. Used in both apps.
class DemoIdCard extends ConsumerWidget {
  const DemoIdCard({super.key});

  Future<void> _copy(BuildContext context, String demoId) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: demoId));
    messenger.showSnackBar(const SnackBar(content: Text('Demo ID copied')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoId = ref.watch(demoIdProvider) ?? '';

    return Card(
      child: Column(
        children: [
          ListTile(
            title: const Text('Demo ID'),
            subtitle: SelectableText(demoId),
            trailing: IconButton(
              icon: const Icon(Icons.copy),
              tooltip: 'Copy demo ID',
              onPressed: () => _copy(context, demoId),
            ),
          ),
          SwitchListTile(
            title: const Text('Fail the next submit'),
            subtitle: const Text('Shows the error and retry, then turns off'),
            value: ref.watch(failNextSubmitProvider),
            onChanged: ref.read(failNextSubmitProvider.notifier).set,
          ),
        ],
      ),
    );
  }
}

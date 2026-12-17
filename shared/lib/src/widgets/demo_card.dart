import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/api_providers.dart';
import '../providers/demo_providers.dart';
import 'form_widgets.dart';

/// Shows the current demo ID and the demo options. Used in both apps.
class DemoCard extends ConsumerWidget {
  const DemoCard({super.key});

  Future<void> _copy(BuildContext context, String demoId) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: demoId));
    messenger.showSnackBar(const SnackBar(content: Text('Demo ID copied')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final demoId = ref.watch(demoIdProvider) ?? '';

    return RuledBox(
      shape: TornEdgeBorder(
        side: BorderSide(color: theme.colorScheme.outline, width: 1.5),
      ),
      children: [
        const FormHeader(title: 'Demo ID'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectableText(demoId, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _copy(context, demoId),
                icon: const Icon(Icons.copy),
                label: const Text('Copy demo ID'),
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: Text(
            'Fail the next submit',
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Text(
            'Shows the error and retry, then turns off.',
            style: theme.textTheme.bodyMedium,
          ),
          value: ref.watch(failNextSubmitProvider),
          onChanged: ref.read(failNextSubmitProvider.notifier).set,
        ),
      ],
    );
  }
}

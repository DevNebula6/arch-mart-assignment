import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(demoSetupProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.primary,
      appBar: AppBar(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          Text(
            'Book a home\nrepair visit',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.onPrimary,
              fontSize: 40,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Create a demo to start. You will get a demo ID to enter in the '
            'Service Provider app.',
            style: theme.textTheme.bodyLarge?.copyWith(color: colors.onPrimary),
          ),
          const SizedBox(height: 32),
          const ExcludeSemantics(child: _BlankJobCard()),
        ],
      ),
      bottomNavigationBar: ActionBar(
        error: setup.error,
        child: FilledButton(
          onPressed: setup.isLoading
              ? null
              : ref.read(demoSetupProvider.notifier).create,
          child: Text(setup.isLoading ? 'Creating demo...' : 'Create demo'),
        ),
      ),
    );
  }
}

/// An empty job card, to show what the app is about.
class _BlankJobCard extends StatelessWidget {
  const _BlankJobCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return RuledBox(
      shape: TornEdgeBorder(side: BorderSide(color: colors.surface)),
      children: const [
        FormFieldCell(label: 'Service', value: ''),
        FormFieldCell(label: 'Time', value: ''),
        FormFieldPair(
          left: FormFieldCell(label: 'Service area', value: ''),
          right: FormFieldCell(label: 'Visit fee', value: ''),
        ),
      ],
    );
  }
}

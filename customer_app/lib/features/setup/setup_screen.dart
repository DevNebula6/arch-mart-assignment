import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      body: AnnotatedRegion(
        // Light status bar icons on the dark background.
        value: SystemUiOverlayStyle.light,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Center(child: ArtImage(Art.clipboard, size: 380)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Text(
                  'Book a home\nrepair visit',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.onPrimary,
                    fontSize: 42,
                    height: 1.05,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Text(
                  'Create a demo to start. You will get a demo ID to enter in '
                  'the Service Provider app.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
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

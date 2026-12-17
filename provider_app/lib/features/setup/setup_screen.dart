import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.primary,
      body: AnnotatedRegion(
        // Light status bar icons on the dark background.
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 72, 16, 24),
          children: [
            const Center(child: ArtImage(Art.toolbox, size: 270)),
            const SizedBox(height: 16),
            Text(
              'Your jobs,\non one card',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: colors.onPrimary,
                fontSize: 42,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Enter the demo ID shown in the Customer app.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onPrimary,
              ),
            ),
            const SizedBox(height: 32),
            RuledBox(
              shape: TornEdgeBorder(side: BorderSide(color: colors.surface)),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: TextField(
                    controller: _demoId,
                    autocorrect: false,
                    enabled: !setup.isLoading,
                    onSubmitted: (_) => _join(),
                    style: theme.textTheme.titleMedium,
                    decoration: InputDecoration(
                      labelText: 'Demo ID',
                      labelStyle: theme.textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: ActionBar(
        error: setup.error,
        child: FilledButton(
          onPressed: setup.isLoading ? null : _join,
          child: Text(setup.isLoading ? 'Joining...' : 'Join demo'),
        ),
      ),
    );
  }
}

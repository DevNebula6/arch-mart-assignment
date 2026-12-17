import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import 'form_widgets.dart';
import 'message_view.dart';

/// Shows loading, error with retry, or the data. Old data stays on screen
/// while it is being refreshed.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
    this.loading = const BlankForms(),
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;
  final Widget loading;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) {
      return Stack(
        children: [
          builder(value.requireValue),
          if (value.isLoading) const LinearProgressIndicator(minHeight: 3),
        ],
      );
    }
    if (value.isLoading) return loading;
    return MessageView(
      icon: Icons.cloud_off,
      title: 'Could not load this',
      message: errorMessage(value.error!),
      buttonLabel: 'Try again',
      onPressed: onRetry,
    );
  }
}

/// Empty forms shown while the first data loads.
class BlankForms extends StatelessWidget {
  const BlankForms({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;

    Widget line(double width) => Container(
      width: width,
      height: 12,
      margin: const EdgeInsets.symmetric(vertical: 5),
      color: color.withValues(alpha: 0.6),
    );

    return Semantics(
      label: 'Loading',
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RuledBox(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [line(80), line(200), line(150)],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

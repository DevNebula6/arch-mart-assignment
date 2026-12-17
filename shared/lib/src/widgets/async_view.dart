import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import 'message_view.dart';

/// Shows loading, error with retry, or the data. Old data stays on screen
/// while it is being refreshed.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(value.requireValue);
    if (value.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return MessageView(
      icon: Icons.cloud_off,
      title: 'Could not load this',
      message: errorMessage(value.error!),
      buttonLabel: 'Try again',
      onPressed: onRetry,
    );
  }
}

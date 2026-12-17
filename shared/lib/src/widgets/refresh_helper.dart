import 'package:flutter/material.dart';

import '../api/api_exception.dart';

/// Runs a refresh and shows a message if it fails.
Future<void> refreshWithMessage(
  BuildContext context,
  Future<Object?> Function() refresh,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await refresh();
  } catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(errorMessage(error))));
  }
}

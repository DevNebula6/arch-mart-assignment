import 'package:flutter/material.dart';

import '../theme/service_look.dart';

/// Used for empty and error states. Scrollable so pull to refresh still works.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    this.icon = Icons.info_outline,
    this.image,
    required this.title,
    this.message,
    this.buttonLabel,
    this.onPressed,
  });

  final IconData icon;

  /// Shown instead of [icon], one of the [Art] pictures.
  final String? image;
  final String title;
  final String? message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (image != null)
              ArtImage(image!, size: 200)
            else
              Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
            if (buttonLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton(onPressed: onPressed, child: Text(buttonLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

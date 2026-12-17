import 'package:flutter/material.dart';

import '../theme/service_look.dart';

/// A tall app bar with a message and a picture, used on the main tabs.
class ArtHeader extends StatelessWidget implements PreferredSizeWidget {
  const ArtHeader({
    super.key,
    required this.title,
    required this.message,
    required this.image,
    this.actions,
  });

  final String title;
  final String message;
  final String image;
  final List<Widget>? actions;

  static const _toolbarHeight = 64.0;
  static const _artHeight = 136.0;

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight + _artHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppBar(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      title: Text(
        title,
        style: theme.textTheme.headlineMedium?.copyWith(
          color: colors.onPrimary,
        ),
      ),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_artHeight),
        child: SizedBox(
          height: _artHeight,
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 20),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      message,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              ArtImage(image, size: _artHeight),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

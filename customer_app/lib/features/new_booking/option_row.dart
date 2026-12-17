import 'package:flutter/material.dart';

/// A tick box with a label. The whole row can be tapped.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.note,
  });

  final String label;
  final bool selected;

  /// The option is disabled when this is null.
  final VoidCallback? onTap;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isEnabled = onTap != null;

    return Semantics(
      button: true,
      selected: selected,
      enabled: isEnabled,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: selected ? colors.primary : null,
                  border: Border.all(
                    color: isEnabled ? colors.primary : colors.outlineVariant,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: selected
                    ? Icon(Icons.check, size: 18, color: colors.onPrimary)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: isEnabled ? null : TextDecoration.lineThrough,
                  ),
                ),
              ),
              if (note != null) Text(note!, style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

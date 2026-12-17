import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

/// The four steps of a visit as boxes that get ticked one by one.
class BookingProgress extends StatelessWidget {
  const BookingProgress({super.key, required this.status});

  final BookingStatus status;

  static const _steps = [
    BookingStatus.requested,
    BookingStatus.accepted,
    BookingStatus.inProgress,
    BookingStatus.completed,
  ];

  String get _message => switch (status) {
    BookingStatus.requested => 'Waiting for the provider to accept.',
    BookingStatus.accepted => 'Your time is confirmed.',
    BookingStatus.inProgress => 'The provider has started the work.',
    BookingStatus.completed => 'The visit is finished.',
    BookingStatus.declined => 'The provider could not take this visit.',
    BookingStatus.cancelled => 'You cancelled this visit.',
  };

  @override
  Widget build(BuildContext context) {
    final isStopped =
        status == BookingStatus.declined || status == BookingStatus.cancelled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isStopped) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final step in _steps) ...[
                  if (step != _steps.first) const VerticalDivider(),
                  Expanded(
                    child: _StepBox(
                      label: step.label,
                      isDone: step.index <= status.index,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(_message, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    );
  }
}

class _StepBox extends StatelessWidget {
  const _StepBox({required this.label, required this.isDone});

  final String label;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isDone ? colors.onPrimary : colors.primary;

    return Semantics(
      label: isDone ? '$label, done' : '$label, not yet',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: isDone ? colors.primary : colors.surfaceContainerLow,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Column(
          children: [
            Icon(
              isDone ? Icons.check_box : Icons.check_box_outline_blank,
              size: 20,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class BookingProgress extends StatelessWidget {
  const BookingProgress({super.key, required this.status});

  final BookingStatus status;

  static const _steps = [
    (BookingStatus.requested, 'Request sent', 'The provider has your request.'),
    (BookingStatus.accepted, 'Accepted', 'Your time is confirmed.'),
    (BookingStatus.inProgress, 'In progress', 'Work has started.'),
    (BookingStatus.completed, 'Completed', 'The visit is finished.'),
  ];

  @override
  Widget build(BuildContext context) {
    if (status == BookingStatus.declined) {
      return const Text('The provider could not take this visit.');
    }
    if (status == BookingStatus.cancelled) {
      return const Text('You cancelled this visit.');
    }

    return Column(
      children: [
        for (final (step, title, message) in _steps)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              step.index <= status.index
                  ? Icons.check_circle
                  : Icons.circle_outlined,
            ),
            title: Text(title),
            subtitle: step.index <= status.index ? Text(message) : null,
          ),
      ],
    );
  }
}

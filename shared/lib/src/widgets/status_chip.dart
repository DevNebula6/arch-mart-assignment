import 'package:flutter/material.dart';

import '../models/booking.dart';

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) => Chip(label: Text(status.label));
}

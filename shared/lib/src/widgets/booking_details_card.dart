import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking.dart';
import '../models/catalog.dart';
import '../providers/api_providers.dart';

class BookingDetailsCard extends ConsumerWidget {
  const BookingDetailsCard(this.booking, {super.key});

  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Bookings only have the note code. The label comes from the catalog.
    final catalog = ref.watch(catalogProvider).value;
    final issue = catalog?.noteLabel(booking.noteCode) ?? booking.noteCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DetailRow(label: 'Service', value: booking.serviceName),
            DetailRow(label: 'Time', value: booking.slotLabel),
            DetailRow(label: 'Service area', value: booking.areaName),
            DetailRow(label: 'Issue', value: issue ?? 'Not specified'),
            DetailRow(
              label: 'Visit fee',
              value: formatFee(booking.visitFeePaise),
            ),
            DetailRow(label: 'Booking ID', value: booking.id),
          ],
        ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelMedium),
          Text(value, style: textTheme.titleMedium),
        ],
      ),
    );
  }
}

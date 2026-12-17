import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking.dart';
import '../models/catalog.dart';
import '../providers/api_providers.dart';
import '../theme/service_look.dart';
import 'form_widgets.dart';
import 'service_panel.dart';
import 'stamp.dart';

/// The card that both apps show for one visit.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.title,
    required this.copyName,
    required this.serviceId,
    required this.serviceName,
    required this.heroTag,
    required this.time,
    required this.area,
    required this.issue,
    required this.visitFeePaise,
    required this.stamp,
    this.progress,
    this.bookingId,
  });

  final String title;
  final String copyName;
  final String serviceId;
  final String serviceName;
  final String heroTag;
  final String time;
  final String area;
  final String? issue;
  final int visitFeePaise;
  final Widget stamp;
  final Widget? progress;
  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RuledBox(
      shape: TornEdgeBorder(
        side: BorderSide(color: theme.colorScheme.outline, width: 1.5),
      ),
      children: [
        FormHeader(title: title, trailing: copyName),
        ServicePanel(
          look: ServiceLook.of(serviceId),
          heroTag: heroTag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                serviceName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: ServiceLook.onColor,
                ),
              ),
              const SizedBox(height: 14),
              stamp,
            ],
          ),
        ),
        ?progress,
        FormFieldCell(label: 'Time', value: time),
        FormFieldPair(
          left: FormFieldCell(label: 'Service area', value: area),
          right: FormFieldCell(
            label: 'Visit fee',
            value: formatFee(visitFeePaise),
          ),
        ),
        FormFieldCell(label: 'Issue', value: issue ?? 'Not specified'),
        if (bookingId != null) _BookingIdCell(bookingId: bookingId!),
      ],
    );
  }
}

/// A [JobCard] filled in from a booking.
class BookingJobCard extends ConsumerWidget {
  const BookingJobCard({
    super.key,
    required this.booking,
    required this.copyName,
    this.progress,
  });

  final Booking booking;
  final String copyName;
  final Widget? progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Bookings only have the note code. The label comes from the catalog.
    final catalog = ref.watch(catalogProvider).value;

    return JobCard(
      title: 'Job card ${booking.cardNumber}',
      copyName: copyName,
      serviceId: booking.serviceId,
      serviceName: booking.serviceName,
      heroTag: booking.id,
      time: booking.slotLabel,
      area: booking.areaName,
      issue: catalog?.noteLabel(booking.noteCode) ?? booking.noteCode,
      visitFeePaise: booking.visitFeePaise,
      stamp: AnimatedStatusStamp(booking.status),
      progress: progress,
      bookingId: booking.id,
    );
  }
}

class _BookingIdCell extends StatelessWidget {
  const _BookingIdCell({required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Booking ID', style: textTheme.labelMedium),
          SelectableText(bookingId, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

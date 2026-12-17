import 'package:flutter/material.dart';

import '../models/booking.dart';
import 'form_widgets.dart';
import 'stamp.dart';

/// A booking in a list.
class BookingSlip extends StatelessWidget {
  const BookingSlip({super.key, required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RuledBox(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Job card ${booking.cardNumber}',
                              style: textTheme.labelMedium,
                            ),
                            Text(
                              booking.serviceName,
                              style: textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      StatusStamp(booking.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(booking.slotLabel, style: textTheme.bodyMedium),
                  Text(booking.areaName, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../theme/service_look.dart';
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
    final look = ServiceLook.of(booking.serviceId);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RuledBox(
        children: [
          InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Ink(
                    width: 104,
                    color: look.color,
                    // A hidden tab can have the same booking after its status
                    // changes. Only the open tab should animate.
                    child: HeroMode(
                      enabled: TickerMode.valuesOf(context).enabled,
                      child: Hero(
                        tag: booking.id,
                        child: ArtImage(look.image, size: 104),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'No. ${booking.cardNumber}',
                                  style: textTheme.labelMedium,
                                ),
                              ),
                              Stamp.status(booking.status, fontSize: 12),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            booking.serviceName,
                            style: textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(booking.slotLabel, style: textTheme.bodyMedium),
                          Text(booking.areaName, style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

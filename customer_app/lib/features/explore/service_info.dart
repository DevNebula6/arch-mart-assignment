import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

/// Name, description and fee of a service next to its picture.
class ServiceInfo extends StatelessWidget {
  const ServiceInfo({super.key, required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme.apply(
      bodyColor: ServiceLook.onColor,
      displayColor: ServiceLook.onColor,
    );

    return ServicePanel(
      look: ServiceLook.of(service.id),
      heroTag: service.id,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(service.name, style: textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(service.description, style: textTheme.bodyMedium),
          const SizedBox(height: 10),
          Text(
            '${formatFee(service.visitFeePaise)} visit fee',
            style: textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

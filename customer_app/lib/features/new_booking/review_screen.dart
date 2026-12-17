import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import 'new_booking_controller.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(newBookingProvider(serviceId));
    final service = ref.watch(catalogProvider).value?.findService(serviceId);
    final submission = form.submission;

    ref.listen(newBookingProvider(serviceId), (_, next) {
      final booking = next.submission.value;
      if (booking != null) context.go('/bookings/${booking.id}');
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Review your visit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DetailRow(label: 'Service', value: service?.name ?? '-'),
                  DetailRow(label: 'Time', value: form.slot?.label ?? '-'),
                  DetailRow(
                    label: 'Service area',
                    value: form.area?.name ?? '-',
                  ),
                  DetailRow(
                    label: 'Issue',
                    value: form.note?.label ?? 'Not specified',
                  ),
                  if (service != null)
                    DetailRow(
                      label: 'Visit fee',
                      value: formatFee(service.visitFeePaise),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('The visit is confirmed when the provider accepts it.'),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (submission.hasError) ...[
              Text(errorMessage(submission.error!)),
              const SizedBox(height: 12),
            ],
            if (form.isComplete)
              FilledButton(
                onPressed: submission.isLoading
                    ? null
                    : ref.read(newBookingProvider(serviceId).notifier).submit,
                child: Text(switch (submission) {
                  AsyncLoading() => 'Sending request...',
                  AsyncError() => 'Try again',
                  _ => 'Request visit',
                }),
              )
            else
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Choose another time'),
              ),
          ],
        ),
      ),
    );
  }
}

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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          JobCard(
            title: 'Job card',
            copyName: 'Customer copy',
            serviceId: serviceId,
            serviceName: service?.name ?? '-',
            heroTag: serviceId,
            time: form.slot?.label ?? 'Not chosen',
            area: form.area?.name ?? 'Not chosen',
            issue: form.note?.label,
            visitFeePaise: service?.visitFeePaise ?? 0,
            stamp: const Stamp(
              label: 'Not sent',
              color: ServiceLook.onColor,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'The visit is confirmed when the provider accepts it.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
      bottomNavigationBar: ActionBar(
        error: submission.error,
        child: form.isComplete
            ? FilledButton(
                onPressed: submission.isLoading
                    ? null
                    : ref.read(newBookingProvider(serviceId).notifier).submit,
                child: Text(switch (submission) {
                  AsyncLoading() => 'Sending request...',
                  AsyncError() => 'Try again',
                  _ => 'Request visit',
                }),
              )
            : FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Choose another time'),
              ),
      ),
    );
  }
}

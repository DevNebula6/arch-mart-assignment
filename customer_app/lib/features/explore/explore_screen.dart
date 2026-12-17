import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('What needs fixing?')),
      body: AsyncView(
        value: ref.watch(catalogProvider),
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (catalog) {
          if (catalog.services.isEmpty) {
            return const MessageView(
              icon: Icons.handyman,
              title: 'No services available',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              RuledBox(
                children: [
                  const FormHeader(title: 'Service', trailing: 'Visit fee'),
                  for (final service in catalog.services)
                    _ServiceRow(service: service),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.service});

  final Service service;

  IconData get _icon => switch (service.category) {
    'Electrical' => Icons.electrical_services,
    'Plumbing' => Icons.plumbing,
    'Carpentry' => Icons.carpenter,
    _ => Icons.handyman,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => context.push('/book/${service.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_icon, size: 32, color: theme.colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.name, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(service.description, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatFee(service.visitFeePaise),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Icon(Icons.arrow_forward, color: theme.colorScheme.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

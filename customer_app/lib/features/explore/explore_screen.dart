import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book a home visit')),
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
              for (final service in catalog.services)
                _ServiceCard(service: service),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(service.name),
        subtitle: Text(service.description),
        trailing: Text(formatFee(service.visitFeePaise)),
        onTap: () => context.push('/book/${service.id}'),
      ),
    );
  }
}

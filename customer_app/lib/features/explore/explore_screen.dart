import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import 'service_info.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const ArtHeader(
        title: 'What needs fixing?',
        message: 'Pick a service to see the times you can book.',
        image: Art.clipboard,
      ),
      body: AsyncView(
        value: ref.watch(catalogProvider),
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (catalog) {
          if (catalog.services.isEmpty) {
            return const MessageView(
              image: Art.toolbox,
              title: 'No services available',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final service in catalog.services)
                _ServiceTile(service: service),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(cornerRadius),
        child: InkWell(
          onTap: () => context.push('/book/${service.id}'),
          child: ServiceInfo(service: service),
        ),
      ),
    );
  }
}

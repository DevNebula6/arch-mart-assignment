import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import 'new_booking_controller.dart';

class NewBookingScreen extends ConsumerWidget {
  const NewBookingScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(newBookingProvider(serviceId));

    return Scaffold(
      appBar: AppBar(title: const Text('New booking')),
      body: AsyncView(
        value: ref.watch(catalogProvider),
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (catalog) =>
            _BookingForm(serviceId: serviceId, catalog: catalog, form: form),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: form.isComplete
              ? () => context.push('/book/$serviceId/review')
              : null,
          child: const Text('Review visit'),
        ),
      ),
    );
  }
}

class _BookingForm extends ConsumerWidget {
  const _BookingForm({
    required this.serviceId,
    required this.catalog,
    required this.form,
  });

  final String serviceId;
  final Catalog catalog;
  final NewBookingState form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(newBookingProvider(serviceId).notifier);
    final service = catalog.findService(serviceId);
    final notes = catalog.notesFor(serviceId);

    if (service == null) {
      return const MessageView(
        icon: Icons.handyman,
        title: 'This service is not available',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(service.name, style: Theme.of(context).textTheme.headlineSmall),
        Text(service.description),
        const _SectionTitle('Time'),
        _SlotPicker(
          serviceId: serviceId,
          selected: form.slot,
          onSelected: controller.selectSlot,
        ),
        const _SectionTitle('Service area'),
        Wrap(
          spacing: 8,
          children: [
            for (final area in catalog.areas)
              ChoiceChip(
                label: Text(area.name),
                selected: form.area?.id == area.id,
                onSelected: (_) => controller.selectArea(area),
              ),
          ],
        ),
        if (notes.isNotEmpty) ...[
          const _SectionTitle('Issue (optional)'),
          Wrap(
            spacing: 8,
            children: [
              for (final note in notes)
                ChoiceChip(
                  label: Text(note.label),
                  selected: form.note?.code == note.code,
                  onSelected: (selected) =>
                      controller.selectNote(selected ? note : null),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SlotPicker extends ConsumerWidget {
  const _SlotPicker({
    required this.serviceId,
    required this.selected,
    required this.onSelected,
  });

  final String serviceId;
  final Slot? selected;
  final ValueChanged<Slot> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(slotsProvider(serviceId)),
      onRetry: () => ref.invalidate(slotsProvider(serviceId)),
      builder: (slots) {
        if (slots.isEmpty) return const Text('No times available right now.');
        return Wrap(
          spacing: 8,
          children: [
            for (final slot in slots)
              ChoiceChip(
                label: Text(
                  slot.available ? slot.label : '${slot.label} (full)',
                ),
                selected: selected?.id == slot.id,
                onSelected: slot.available ? (_) => onSelected(slot) : null,
              ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

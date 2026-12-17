import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared/shared.dart';

import '../explore/service_info.dart';
import 'new_booking_controller.dart';
import 'option_row.dart';

class NewBookingScreen extends ConsumerWidget {
  const NewBookingScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(newBookingProvider(serviceId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('New booking'),
        backgroundColor: ServiceLook.of(serviceId).color,
        foregroundColor: ServiceLook.onColor,
      ),
      body: AsyncView(
        value: ref.watch(catalogProvider),
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (catalog) =>
            _BookingForm(serviceId: serviceId, catalog: catalog, form: form),
      ),
      bottomNavigationBar: ActionBar(
        child: FilledButton(
          onPressed: form.isComplete
              ? () => context.push('/book/$serviceId/review')
              : null,
          child: Text(
            form.isComplete ? 'Review visit' : 'Choose a time and area',
          ),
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
        image: Art.toolbox,
        title: 'This service is not available',
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ServiceInfo(service: service),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 16,
            children: [
              _SlotPicker(
                serviceId: serviceId,
                selected: form.slot,
                onSelected: controller.selectSlot,
              ),
              RuledBox(
                children: [
                  const FormHeader(title: 'Service area'),
                  for (final area in catalog.areas)
                    OptionRow(
                      label: area.name,
                      selected: form.area?.id == area.id,
                      onTap: () => controller.selectArea(area),
                    ),
                ],
              ),
              if (notes.isNotEmpty)
                RuledBox(
                  children: [
                    const FormHeader(title: 'Issue', trailing: 'Optional'),
                    for (final note in notes)
                      OptionRow(
                        label: note.label,
                        selected: form.note?.code == note.code,
                        // Tapping the ticked issue again clears it.
                        onTap: () => controller.selectNote(
                          form.note?.code == note.code ? null : note,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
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
    return RuledBox(
      children: [
        const FormHeader(title: 'Time'),
        AsyncView(
          value: ref.watch(slotsProvider(serviceId)),
          onRetry: () => ref.invalidate(slotsProvider(serviceId)),
          loading: const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Loading times...'),
          ),
          builder: (slots) => Column(
            children: [
              if (slots.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No times available right now.'),
                ),
              for (final slot in slots) ...[
                if (slot != slots.first) const Divider(),
                OptionRow(
                  label: slot.label,
                  selected: selected?.id == slot.id,
                  note: slot.available ? null : 'Full',
                  onTap: slot.available ? () => onSelected(slot) : null,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

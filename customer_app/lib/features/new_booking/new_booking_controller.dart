import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;
import 'package:shared/shared.dart';
import 'package:uuid/uuid.dart';

final slotsProvider = FutureProvider.autoDispose.family<List<Slot>, String>(
  (ref, serviceId) => ref.watch(catalogRepositoryProvider).getSlots(serviceId),
);

class NewBookingState {
  const NewBookingState({
    this.slot,
    this.area,
    this.note,
    this.submission = const AsyncData(null),
  });

  final Slot? slot;
  final Area? area;
  final NoteOption? note;

  /// Holds the created booking once the request succeeds.
  final AsyncValue<Booking?> submission;

  bool get isComplete => slot != null && area != null;

  NewBookingState withSubmission(AsyncValue<Booking?> submission) {
    return NewBookingState(
      slot: slot,
      area: area,
      note: note,
      submission: submission,
    );
  }
}

final newBookingProvider = NotifierProvider.autoDispose
    .family<NewBookingController, NewBookingState, String>(
      NewBookingController.new,
    );

/// Holds the booking form for one service and submits it.
class NewBookingController extends Notifier<NewBookingState> {
  NewBookingController(this.serviceId);

  final String serviceId;

  /// Reused when the same form is submitted again, so a retry cannot create a
  /// second booking. Cleared when the user changes the form.
  String? _requestId;

  /// Keeps the form until the submit succeeds, so the request ID is not lost
  /// if the user leaves after an error and comes back.
  KeepAliveLink? _keepAlive;

  @override
  NewBookingState build() => const NewBookingState();

  void selectSlot(Slot slot) => _changeForm(
    NewBookingState(slot: slot, area: state.area, note: state.note),
  );

  void selectArea(Area area) => _changeForm(
    NewBookingState(slot: state.slot, area: area, note: state.note),
  );

  void selectNote(NoteOption? note) => _changeForm(
    NewBookingState(slot: state.slot, area: state.area, note: note),
  );

  void _changeForm(NewBookingState form) {
    if (state.submission.isLoading) return;
    _requestId = null;
    state = form;
  }

  Future<void> submit() async {
    final slot = state.slot;
    final area = state.area;
    if (slot == null || area == null || state.submission.isLoading) return;

    final requestId = _requestId ??= const Uuid().v4();
    _keepAlive ??= ref.keepAlive();
    state = state.withSubmission(const AsyncLoading());

    try {
      final booking = await ref
          .read(bookingRepositoryProvider)
          .createBooking(
            serviceId: serviceId,
            slotId: slot.id,
            areaId: area.id,
            noteCode: state.note?.code,
            clientRequestId: requestId,
          );
      state = state.withSubmission(AsyncData(booking));
      ref.invalidate(bookingsProvider);
      _keepAlive?.close();
    } catch (error, stackTrace) {
      final failed = AsyncError<Booking?>(error, stackTrace);
      if (error is ApiException && error.isSlotUnavailable) {
        // The time was taken, so the user has to pick another one.
        _requestId = null;
        state = NewBookingState(
          area: area,
          note: state.note,
          submission: failed,
        );
        ref.invalidate(slotsProvider(serviceId));
      } else {
        state = state.withSubmission(failed);
      }
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/booking.dart';

/// A rubber stamp mark.
class Stamp extends StatelessWidget {
  const Stamp({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.09,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2.5),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 3),
          decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Text(
            label.toUpperCase(),
            semanticsLabel: label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontSize: 14,
              letterSpacing: 0.6,
              fontVariations: const [FontVariation.weight(800)],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the booking status. A new status is stamped on with a short animation.
class StatusStamp extends StatefulWidget {
  const StatusStamp(this.status, {super.key});

  final BookingStatus status;

  @override
  State<StatusStamp> createState() => _StatusStampState();
}

class _StatusStampState extends State<StatusStamp>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 1,
  );

  late final _scale = Tween(
    begin: 1.7,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInCubic));

  @override
  void didUpdateWidget(StatusStamp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status == widget.status) return;

    HapticFeedback.mediumImpact();
    if (!MediaQuery.disableAnimationsOf(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isStopped =
        widget.status == BookingStatus.declined ||
        widget.status == BookingStatus.cancelled;

    return FadeTransition(
      opacity: _controller,
      child: ScaleTransition(
        scale: _scale,
        child: Stamp(
          label: widget.status.label,
          color: isStopped ? colors.error : colors.secondary,
        ),
      ),
    );
  }
}

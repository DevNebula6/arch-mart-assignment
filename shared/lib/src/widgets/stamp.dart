import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../theme/service_look.dart';

/// A rubber stamp mark.
class Stamp extends StatelessWidget {
  const Stamp({
    super.key,
    required this.label,
    required this.color,
    this.fontSize = 14,
  });

  /// The mark for a booking status. Stopped bookings are stamped in red.
  Stamp.status(BookingStatus status, {super.key, this.fontSize = 14})
    : label = status.label,
      color = switch (status) {
        BookingStatus.declined || BookingStatus.cancelled => stampRed,
        _ => stampInk,
      };

  final String label;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.07,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 3),
          decoration: BoxDecoration(
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text(
            label.toUpperCase(),
            semanticsLabel: label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontSize: fontSize,
              letterSpacing: 0.6,
              fontVariations: const [FontVariation.weight(800)],
            ),
          ),
        ),
      ),
    );
  }
}

/// The status mark on a job card. When the status changes, a rubber stamp comes
/// down and prints the new one.
class AnimatedStatusStamp extends StatefulWidget {
  const AnimatedStatusStamp(this.status, {super.key});

  final BookingStatus status;

  @override
  State<AnimatedStatusStamp> createState() => _AnimatedStatusStampState();
}

class _AnimatedStatusStampState extends State<AnimatedStatusStamp>
    with SingleTickerProviderStateMixin {
  static const _stamperSize = 180.0;

  // 0 is out of sight above the card, 1 is pressed on the card.
  late final _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    reverseDuration: const Duration(milliseconds: 520),
  );

  // The rubber stamp is drawn in the overlay so the card does not cut it off.
  final _overlay = OverlayPortalController();
  final _link = LayerLink();

  late var _printed = widget.status;

  @override
  void didUpdateWidget(AnimatedStatusStamp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) _stamp();
  }

  Future<void> _stamp() async {
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (animate) {
      // The overlay can only be opened after this build is finished.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      _overlay.show();
      await _press.forward(from: 0);
      if (!mounted) return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _printed = widget.status);

    if (animate) {
      await _press.reverse();
      if (mounted) _overlay.hide();
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _overlay,
      overlayChildBuilder: (_) => Positioned(
        width: _stamperSize,
        height: _stamperSize,
        child: CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomCenter,
          followerAnchor: Alignment.bottomCenter,
          offset: const Offset(0, 16),
          child: _buildStamper(),
        ),
      ),
      child: CompositedTransformTarget(
        link: _link,
        child: Stamp.status(_printed, fontSize: 17),
      ),
    );
  }

  Widget _buildStamper() {
    final position = CurvedAnimation(
      parent: _press,
      curve: Curves.easeIn,
      reverseCurve: Curves.easeOut,
    );

    return IgnorePointer(
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _press, curve: const Interval(0, 0.5)),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -0.7),
            end: Offset.zero,
          ).animate(position),
          child: const ArtImage(Art.stamper),
        ),
      ),
    );
  }
}

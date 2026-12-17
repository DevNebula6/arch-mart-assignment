import 'package:flutter/material.dart';

import '../theme/service_look.dart';

/// A panel in the colour of a service with its picture on the right. The
/// picture moves between screens that use the same [heroTag].
class ServicePanel extends StatelessWidget {
  const ServicePanel({
    super.key,
    required this.look,
    required this.heroTag,
    required this.child,
    this.artSize = 150,
  });

  final ServiceLook look;
  final String heroTag;
  final Widget child;
  final double artSize;

  @override
  Widget build(BuildContext context) {
    return Ink(
      color: look.color,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
              child: child,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Hero(
              tag: heroTag,
              child: ArtImage(look.image, size: artSize),
            ),
          ),
        ],
      ),
    );
  }
}

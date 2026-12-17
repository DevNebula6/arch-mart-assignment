import 'package:flutter/material.dart';

/// The colour and picture of a service. Both apps use the same ones, so a job
/// is easy to recognise on either side.
enum ServiceLook {
  electrical(Art.electrical, Color(0xFFFFC93C)),
  plumbing(Art.plumbing, Color(0xFF86CBF7)),
  carpentry(Art.carpentry, Color(0xFFFFA45C)),
  other(Art.toolbox, Color(0xFFE3D6F5));

  const ServiceLook(this.image, this.color);

  final String image;
  final Color color;

  /// Text colour that is readable on every service colour.
  static const onColor = Color(0xFF1D1A16);

  static ServiceLook of(String serviceId) => switch (serviceId) {
    'service-electrical' => electrical,
    'service-plumbing' => plumbing,
    'service-carpentry' => carpentry,
    _ => other,
  };
}

abstract final class Art {
  static const electrical = 'assets/images/electrical.webp';
  static const plumbing = 'assets/images/plumbing.webp';
  static const carpentry = 'assets/images/carpentry.webp';
  static const clipboard = 'assets/images/clipboard.webp';
  static const toolbox = 'assets/images/toolbox.webp';
  static const stamper = 'assets/images/stamper.webp';
}

/// One of the [Art] pictures. They are decoration, so screen readers skip them.
class ArtImage extends StatelessWidget {
  const ArtImage(this.name, {super.key, this.size});

  final String name;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      name,
      package: 'shared',
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
  }
}

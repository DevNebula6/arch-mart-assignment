import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A bordered box with a line between its rows, like a printed form.
class RuledBox extends StatelessWidget {
  const RuledBox({super.key, required this.children, this.shape});

  final List<Widget> children;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape:
          shape ??
          RoundedRectangleBorder(
            side: BorderSide(color: colors.outline, width: 1.5),
            borderRadius: BorderRadius.circular(cornerRadius),
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const Divider(),
            // Lets screen readers go through the form one row at a time.
            Semantics(container: true, child: child),
          ],
        ],
      ),
    );
  }
}

/// The solid strip at the top of a form.
class FormHeader extends StatelessWidget {
  const FormHeader({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleMedium?.copyWith(
      color: theme.colorScheme.onPrimary,
    );

    return Container(
      color: theme.colorScheme.primary,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          Expanded(child: Text(title, style: style)),
          if (trailing != null) Text(trailing!, style: style),
        ],
      ),
    );
  }
}

/// One field of a form: a small label with the value under it.
class FormFieldCell extends StatelessWidget {
  const FormFieldCell({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelMedium),
          Text(value, style: textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// Two fields on the same row.
class FormFieldPair extends StatelessWidget {
  const FormFieldPair({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: left),
          const VerticalDivider(),
          Expanded(flex: 2, child: right),
        ],
      ),
    );
  }
}

/// A card edge with small holes along the top, where it was torn off the pad.
class TornEdgeBorder extends ShapeBorder {
  const TornEdgeBorder({required this.side});

  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    const hole = 3.5;
    final count = (rect.width / 13).floor();
    final step = rect.width / count;

    final path = Path()..moveTo(rect.left, rect.top);
    for (var i = 0; i < count; i++) {
      final center = rect.left + step * (i + 0.5);
      path
        ..lineTo(center - hole, rect.top)
        ..arcToPoint(
          Offset(center + hole, rect.top),
          radius: const Radius.circular(hole),
          clockwise: false,
        );
    }
    return path
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom - cornerRadius)
      ..arcToPoint(
        Offset(rect.right - cornerRadius, rect.bottom),
        radius: const Radius.circular(cornerRadius),
      )
      ..lineTo(rect.left + cornerRadius, rect.bottom)
      ..arcToPoint(
        Offset(rect.left, rect.bottom - cornerRadius),
        radius: const Radius.circular(cornerRadius),
      )
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect.deflate(side.width));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      getOuterPath(rect.deflate(side.width / 2)),
      side.toPaint()..style = PaintingStyle.stroke,
    );
  }

  @override
  ShapeBorder scale(double t) => TornEdgeBorder(side: side.scale(t));
}

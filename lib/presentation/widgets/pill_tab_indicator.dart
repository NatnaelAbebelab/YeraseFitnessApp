// lib/presentation/widgets/pill_tab_indicator.dart
import 'dart:ui' show lerpDouble; // Using Flutter's built-in lerpDouble
import 'package:flutter/material.dart';

class PillTabIndicator extends Decoration {
  final Color color;
  final double radius;
  final double height; // Height of the pill
  @override
  final EdgeInsetsGeometry
      padding; // Optional padding for the pill around the tab content

  const PillTabIndicator({
    required this.color,
    this.radius = 8.0,
    this.height = 32.0,
    this.padding = EdgeInsets.zero,
  });

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _PillTabIndicatorPainter(this, onChanged);
  }

  @override
  PillTabIndicator? lerpFrom(Decoration? a, double t) {
    if (a is PillTabIndicator) {
      return PillTabIndicator(
        color: Color.lerp(a.color, color, t) ?? color,
        // --- FIX HERE: Provide a default if lerpDouble returns null ---
        radius: lerpDouble(a.radius, radius, t) ?? radius,
        height: lerpDouble(a.height, height, t) ?? height,
        // --- END FIX ---
        padding: EdgeInsetsGeometry.lerp(a.padding, padding, t) ?? padding,
      );
    }
    return super.lerpFrom(a, t) as PillTabIndicator?;
  }

  @override
  PillTabIndicator? lerpTo(Decoration? b, double t) {
    if (b is PillTabIndicator) {
      return PillTabIndicator(
        color: Color.lerp(color, b.color, t) ?? color,
        // --- FIX HERE: Provide a default if lerpDouble returns null ---
        radius: lerpDouble(radius, b.radius, t) ?? radius,
        height: lerpDouble(height, b.height, t) ?? height,
        // --- END FIX ---
        padding: EdgeInsetsGeometry.lerp(padding, b.padding, t) ?? padding,
      );
    }
    return super.lerpTo(b, t) as PillTabIndicator?;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PillTabIndicator &&
        other.color == color &&
        other.radius == radius &&
        other.height == height &&
        other.padding == padding;
  }

  @override
  int get hashCode => Object.hash(color, radius, height, padding);
}

class _PillTabIndicatorPainter extends BoxPainter {
  final PillTabIndicator decoration;

  _PillTabIndicatorPainter(this.decoration, VoidCallback? onChanged)
      : super(onChanged);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    assert(configuration.size != null);
    final Size size = configuration.size!;

    final Rect paddedRect = decoration.padding
        .resolve(configuration.textDirection)
        .inflateRect(
            Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height));

    final double indicatorWidth = paddedRect.width;
    final double indicatorHeight = decoration.height;

    final Rect indicatorRect = Rect.fromLTWH(
      paddedRect.left,
      paddedRect.top + (paddedRect.height - indicatorHeight) / 2,
      indicatorWidth,
      indicatorHeight,
    );

    final Paint paint = Paint()
      ..color = decoration.color
      ..style = PaintingStyle.fill;

    final RRect rrect = RRect.fromRectAndRadius(
      indicatorRect,
      Radius.circular(decoration.radius),
    );

    canvas.drawRRect(rrect, paint);
  }
}

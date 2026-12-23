// Copyright (c) 2026 Khulla Digital Library contributors.
// SPDX-License-Identifier: MIT

import 'package:flutter/widgets.dart';

/// A bare, heavy tick - the selected mark on a picker row.
///
/// Solar ships no tick without a circle or square around it, and the ringed
/// `AppIcons.check` reads as a badge rather than a selection. This paints the
/// tick alone, with a heavier stroke than the linear glyphs, so a selected row
/// is legible at a glance at the small sizes pickers use.
///
/// Sizes and colours like `AppIcon`: an unset [size] or [color] resolves from
/// the ambient `IconTheme`.
class AppCheckmark extends StatelessWidget {
  /// Creates a checkmark.
  const AppCheckmark({super.key, this.size, this.color});

  /// Width and height in logical pixels. Falls back to the ambient
  /// `IconTheme`, then 24.
  final double? size;

  /// Stroke colour. Falls back to the ambient `IconTheme`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final resolved = size ?? theme.size ?? _fallbackSize;
    final paint =
        color ?? theme.color ?? DefaultTextStyle.of(context).style.color;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: resolved,
        child: CustomPaint(painter: _CheckmarkPainter(paint)),
      ),
    );
  }

  static const double _fallbackSize = 24;
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter(this.color);

  final Color? color;

  // Stroke as a fraction of the box - about twice Solar's linear weight.
  static const double _strokeRatio = 0.13;

  @override
  void paint(Canvas canvas, Size size) {
    final color = this.color;
    if (color == null) return;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.2, h * 0.52)
      ..lineTo(w * 0.41, h * 0.72)
      ..lineTo(w * 0.8, h * 0.3);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * _strokeRatio
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

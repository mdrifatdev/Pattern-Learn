import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/hands_on.dart';

/// ইঞ্চি ↔ পিক্সেল রূপান্তর — ক্যানভাসে আঁকা আর ট্যাপ পড়া দুটোই
/// একই হিসাব ব্যবহার করে, তাই ট্যাপ ঠিক জায়গাতেই পড়ে।
class CanvasTransform {
  /// এক ইঞ্চি = কত পিক্সেল।
  final double scale;

  /// (0, 0) ইঞ্চি পয়েন্টের পিক্সেল অবস্থান।
  final Offset origin;

  const CanvasTransform(this.scale, this.origin);

  Offset inchToPixel(double x, double y) =>
      Offset(origin.dx + x * scale, origin.dy + y * scale);

  (double, double) pixelToInch(Offset p) =>
      ((p.dx - origin.dx) / scale, (p.dy - origin.dy) / scale);
}

/// ফ্রেমটাকে ক্যানভাসে বসানোর হিসাব: বাঁয়ে/ওপরে অক্ষের সংখ্যার
/// জন্য ৩০px, ডানে/নিচে ১২px ফাঁকা; বাকি জায়গার মাঝখানে ফ্রেম।
CanvasTransform computeCanvasTransform(
  Size size,
  double frameWidth,
  double frameHeight,
) {
  const leftPad = 30.0;
  const topPad = 30.0;
  const rightPad = 12.0;
  const bottomPad = 12.0;
  final availableW = math.max(1.0, size.width - leftPad - rightPad);
  final availableH = math.max(1.0, size.height - topPad - bottomPad);
  final scale = math.min(availableW / frameWidth, availableH / frameHeight);
  final origin = Offset(
    leftPad + (availableW - frameWidth * scale) / 2,
    topPad + (availableH - frameHeight * scale) / 2,
  );
  return CanvasTransform(scale, origin);
}

/// হাতে-কলমে মোডগুলোর ভাগ করা ইন্টারঅ্যাক্টিভ ক্যানভাস (v1.8.0)।
///
/// ১" গ্রিড, অক্ষের সংখ্যা, পয়েন্ট আর রেখা আঁকে; ট্যাপ করলে
/// ইঞ্চিতে রূপান্তর করে [onTapInch] ডাকে। রঙ থিম থেকে আসে —
/// হালকা/ডার্ক দুই মোডেই চলে।
class HandsOnCanvas extends StatelessWidget {
  final double frameWidth;
  final double frameHeight;

  /// যেসব পয়েন্টের ডট দেখা যাবে।
  final List<DraftPoint> points;

  /// রেখার দুই মাথা খোঁজার জন্য সব পয়েন্ট (না-বসানোও থাকতে পারে)।
  final List<DraftPoint> allPoints;

  /// যেসব রেখা দেখা যাবে।
  final List<DraftSegment> segments;
  final List<DraftLabel> labels;

  /// এই পয়েন্টের চারপাশে ভারমিলিয়ন বৃত্ত।
  final String? highlightPointId;

  /// [segments]-এর এই সূচকের রেখাটা ভারমিলিয়ন ও মোটা করে আঁকা হবে।
  final int? highlightSegmentIndex;

  /// দেখিয়ে দেওয়া লক্ষ্য — ভারমিলিয়ন বৃত্ত + ক্রসহেয়ার।
  final DraftPoint? revealedTarget;

  /// শেষ ভুল ট্যাপের জায়গা (ইঞ্চিতে) — X চিহ্ন।
  final Offset? lastWrongTapInch;

  /// ভুল ধরার মোডে ভুলের জায়গা (ইঞ্চিতে) — ভারমিলিয়ন বৃত্ত।
  final Offset? errorZoneCenterInch;
  final double errorZoneRadiusInch;

  final void Function(double xInch, double yInch)? onTapInch;
  final double height;

  const HandsOnCanvas({
    super.key,
    required this.frameWidth,
    required this.frameHeight,
    this.points = const [],
    this.allPoints = const [],
    this.segments = const [],
    this.labels = const [],
    this.highlightPointId,
    this.highlightSegmentIndex,
    this.revealedTarget,
    this.lastWrongTapInch,
    this.errorZoneCenterInch,
    this.errorZoneRadiusInch = 2.5,
    this.onTapInch,
    this.height = 400,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.dividerColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final transform = computeCanvasTransform(
            size,
            frameWidth,
            frameHeight,
          );
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: onTapInch == null
                ? null
                : (details) {
                    final (x, y) = transform.pixelToInch(details.localPosition);
                    onTapInch!(x, y);
                  },
            child: CustomPaint(
              size: size,
              painter: _HandsOnPainter(
                transform: transform,
                frameWidth: frameWidth,
                frameHeight: frameHeight,
                points: points,
                allPoints: allPoints,
                segments: segments,
                labels: labels,
                highlightPointId: highlightPointId,
                highlightSegmentIndex: highlightSegmentIndex,
                revealedTarget: revealedTarget,
                lastWrongTapInch: lastWrongTapInch,
                errorZoneCenterInch: errorZoneCenterInch,
                errorZoneRadiusInch: errorZoneRadiusInch,
                ink: theme.colorScheme.onSurface,
                primary: theme.colorScheme.primary,
                secondary: theme.colorScheme.secondary,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HandsOnPainter extends CustomPainter {
  final CanvasTransform transform;
  final double frameWidth;
  final double frameHeight;
  final List<DraftPoint> points;
  final List<DraftPoint> allPoints;
  final List<DraftSegment> segments;
  final List<DraftLabel> labels;
  final String? highlightPointId;
  final int? highlightSegmentIndex;
  final DraftPoint? revealedTarget;
  final Offset? lastWrongTapInch;
  final Offset? errorZoneCenterInch;
  final double errorZoneRadiusInch;
  final Color ink;
  final Color primary;
  final Color secondary;

  const _HandsOnPainter({
    required this.transform,
    required this.frameWidth,
    required this.frameHeight,
    required this.points,
    required this.allPoints,
    required this.segments,
    required this.labels,
    required this.highlightPointId,
    required this.highlightSegmentIndex,
    required this.revealedTarget,
    required this.lastWrongTapInch,
    required this.errorZoneCenterInch,
    required this.errorZoneRadiusInch,
    required this.ink,
    required this.primary,
    required this.secondary,
  });

  Offset _p(double x, double y) => transform.inchToPixel(x, y);

  @override
  void paint(Canvas canvas, Size size) {
    final byId = {for (final point in allPoints) point.id: point};
    _drawGrid(canvas);
    _drawAxisNumbers(canvas);
    _drawFrame(canvas);
    if (errorZoneCenterInch != null) _drawErrorZone(canvas);
    for (var i = 0; i < segments.length; i++) {
      _drawSegment(canvas, segments[i], byId, i == highlightSegmentIndex);
    }
    for (final label in labels) {
      _drawText(
        canvas,
        label.text,
        _p(label.x, label.y),
        TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.bold),
      );
    }
    for (final point in points) {
      _drawPoint(canvas, point);
    }
    if (highlightPointId != null && byId[highlightPointId] != null) {
      final point = byId[highlightPointId]!;
      canvas.drawCircle(
        _p(point.x, point.y),
        11,
        Paint()
          ..color = secondary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
    if (revealedTarget != null) _drawRevealedTarget(canvas, revealedTarget!);
    if (lastWrongTapInch != null) _drawWrongTap(canvas, lastWrongTapInch!);
  }

  void _drawGrid(Canvas canvas) {
    final paint = Paint()
      ..color = ink.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var x = 1.0; x < frameWidth; x += 1) {
      canvas.drawLine(_p(x, 0), _p(x, frameHeight), paint);
    }
    for (var y = 1.0; y < frameHeight; y += 1) {
      canvas.drawLine(_p(0, y), _p(frameWidth, y), paint);
    }
  }

  void _drawFrame(Canvas canvas) {
    canvas.drawRect(
      Rect.fromPoints(_p(0, 0), _p(frameWidth, frameHeight)),
      Paint()
        ..color = ink.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _drawAxisNumbers(Canvas canvas) {
    final style = TextStyle(color: ink.withValues(alpha: 0.55), fontSize: 10);
    for (var x = 0.0; x <= frameWidth; x += 5) {
      final painter = _textPainter('${x.toInt()}"', style);
      final at = _p(x, 0);
      painter.paint(
        canvas,
        Offset(at.dx - painter.width / 2, at.dy - painter.height - 4),
      );
    }
    for (var y = 0.0; y <= frameHeight; y += 5) {
      final painter = _textPainter('${y.toInt()}"', style);
      final at = _p(0, y);
      painter.paint(
        canvas,
        Offset(at.dx - painter.width - 5, at.dy - painter.height / 2),
      );
    }
  }

  void _drawSegment(
    Canvas canvas,
    DraftSegment segment,
    Map<String, DraftPoint> byId,
    bool highlighted,
  ) {
    final from = byId[segment.fromId];
    final to = byId[segment.toId];
    if (from == null || to == null) return;
    final a = _p(from.x, from.y);
    final b = _p(to.x, to.y);
    final hasControl = segment.controlX != null && segment.controlY != null;
    final control = hasControl
        ? _p(segment.controlX!, segment.controlY!)
        : null;

    Color colorFor(Color normal) => highlighted ? secondary : normal;
    double widthFor(double normal) => highlighted ? normal + 1.5 : normal;
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    switch (segment.kind) {
      case SegmentKind.outline:
        canvas.drawLine(a, b, stroke(colorFor(ink), widthFor(2)));
      case SegmentKind.curve:
        final path = Path()..moveTo(a.dx, a.dy);
        if (control != null) {
          path.quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
        } else {
          path.lineTo(b.dx, b.dy);
        }
        canvas.drawPath(path, stroke(colorFor(ink), widthFor(2)));
      case SegmentKind.guide:
        final path = Path()..moveTo(a.dx, a.dy);
        if (control != null) {
          path.quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
        } else {
          path.lineTo(b.dx, b.dy);
        }
        canvas.drawPath(
          _dashed(path, 6, 4),
          stroke(colorFor(primary), widthFor(1.5)),
        );
      case SegmentKind.grainline:
        final paint = stroke(colorFor(secondary), widthFor(2));
        canvas.drawLine(a, b, paint);
        _drawArrowhead(canvas, tip: a, toward: a - b, color: paint.color);
        _drawArrowhead(canvas, tip: b, toward: b - a, color: paint.color);
      case SegmentKind.notch:
        final direction = b - a;
        final length = direction.distance;
        if (length == 0) return;
        final end = a + direction / length * (0.7 * transform.scale);
        canvas.drawLine(a, end, stroke(colorFor(secondary), widthFor(2.5)));
      case SegmentKind.dart:
        final paint = stroke(colorFor(ink), widthFor(2));
        if (control != null) {
          canvas.drawLine(a, control, paint);
          canvas.drawLine(b, control, paint);
        } else {
          canvas.drawLine(a, b, paint);
        }
    }
  }

  /// [tip]-এ তিরের মাথা — [toward] দিকে মুখ করে।
  void _drawArrowhead(
    Canvas canvas, {
    required Offset tip,
    required Offset toward,
    required Color color,
  }) {
    final length = toward.distance;
    if (length == 0) return;
    final unit = toward / length;
    final perpendicular = Offset(-unit.dy, unit.dx);
    final base = tip - unit * 11;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((base + perpendicular * 5).dx, (base + perpendicular * 5).dy)
      ..lineTo((base - perpendicular * 5).dx, (base - perpendicular * 5).dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawPoint(Canvas canvas, DraftPoint point) {
    final at = _p(point.x, point.y);
    canvas.drawCircle(at, 6.5, Paint()..color = Colors.white);
    canvas.drawCircle(at, 5, Paint()..color = primary);
  }

  void _drawRevealedTarget(Canvas canvas, DraftPoint target) {
    final at = _p(target.x, target.y);
    final paint = Paint()
      ..color = secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(at, 13, paint);
    const reach = 19.0;
    canvas.drawLine(
      at + const Offset(-reach, 0),
      at + const Offset(reach, 0),
      paint,
    );
    canvas.drawLine(
      at + const Offset(0, -reach),
      at + const Offset(0, reach),
      paint,
    );
  }

  void _drawWrongTap(Canvas canvas, Offset inch) {
    final at = _p(inch.dx, inch.dy);
    final paint = Paint()
      ..color = secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const half = 7.0;
    canvas.drawLine(
      at + const Offset(-half, -half),
      at + const Offset(half, half),
      paint,
    );
    canvas.drawLine(
      at + const Offset(-half, half),
      at + const Offset(half, -half),
      paint,
    );
  }

  void _drawErrorZone(Canvas canvas) {
    final center = _p(errorZoneCenterInch!.dx, errorZoneCenterInch!.dy);
    final radius = errorZoneRadiusInch * transform.scale;
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = secondary.withValues(alpha: 0.12),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  TextPainter _textPainter(String text, TextStyle style) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: ui.TextDirection.ltr,
    )..layout();
  }

  void _drawText(Canvas canvas, String text, Offset at, TextStyle style) {
    _textPainter(text, style).paint(canvas, at);
  }

  /// পথটিকে ড্যাশ (ভাঙা) রেখায় রূপান্তর করে।
  Path _dashed(Path source, double dashWidth, double dashSpace) {
    final dashed = Path();
    for (final metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dashWidth, metric.length);
        dashed.addPath(metric.extractPath(distance, end), Offset.zero);
        distance += dashWidth + dashSpace;
      }
    }
    return dashed;
  }

  @override
  bool shouldRepaint(covariant _HandsOnPainter old) {
    return old.transform.scale != transform.scale ||
        old.transform.origin != transform.origin ||
        old.frameWidth != frameWidth ||
        old.frameHeight != frameHeight ||
        old.points != points ||
        old.allPoints != allPoints ||
        old.segments != segments ||
        old.labels != labels ||
        old.highlightPointId != highlightPointId ||
        old.highlightSegmentIndex != highlightSegmentIndex ||
        old.revealedTarget != revealedTarget ||
        old.lastWrongTapInch != lastWrongTapInch ||
        old.errorZoneCenterInch != errorZoneCenterInch ||
        old.errorZoneRadiusInch != errorZoneRadiusInch ||
        old.ink != ink ||
        old.primary != primary ||
        old.secondary != secondary;
  }
}

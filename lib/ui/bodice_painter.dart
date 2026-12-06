import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/bodice.dart';
import '../theme.dart';

/// বডিস ব্লকের সরল ড্রয়িং — [BodiceDraft] থেকে আঁকে।
///
/// ফ্রেমের আয়তক্ষেত্র: প্রস্থ = অর্ধ-বুক (halfBust), উচ্চতা = পেছনের
/// দৈর্ঘ্য (backLength)। বুকের রেখা আর্মহোলের গভীরতায়, কোমরের রেখা
/// নিচে। মাপ বদলালে আকৃতি স্পষ্টভাবে বদলায়।
class BodicePainter extends CustomPainter {
  final BodiceDraft draft;

  /// পেছনের দৈর্ঘ্য (ইঞ্চিতে) — ফ্রেমের উচ্চতা।
  final double backLength;

  /// ধাপের নম্বর দেখাবে কি না (লেভেল ৩-এর ডায়াগ্রামে হ্যাঁ)।
  final bool showNumbers;

  BodicePainter({
    required this.draft,
    required this.backLength,
    this.showNumbers = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale =
        (size.width / (draft.halfBust * 1.25)).clamp(1.0, double.infinity);
    final heightScale =
        (size.height / (backLength * 1.15)).clamp(1.0, double.infinity);
    final s = scale < heightScale ? scale : heightScale;

    // ফ্রেমটাকে মাঝখানে বসাই, ওপরে একটু ফাঁকা রেখে।
    final offsetX = (size.width - draft.halfBust * s) / 2;
    final offsetY = (size.height - backLength * s) / 2;

    Offset p(double xInch, double yInch) =>
        Offset(offsetX + xInch * s, offsetY + yInch * s);

    final inkPaint = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cobaltPaint = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final dashedPaint = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final vermilionPaint = Paint()
      ..color = AppTheme.vermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // --- বডিসের বাইরের আকৃতি (পেছনের অংশ) ---
    final outline = Path();
    // ঘাড়ের গোড়া (সেন্টার ব্যাক, ওপরে) থেকে শুরু।
    outline.moveTo(p(0, 0).dx, p(0, 0).dy);
    // পেছনের গলার বাঁক: গলার প্রস্থ পর্যন্ত, গভীরতা backNeckDepth।
    outline.quadraticBezierTo(
      p(draft.neckWidth * 0.4, 0).dx,
      p(draft.neckWidth * 0.4, 0).dy,
      p(draft.neckWidth, draft.backNeckDepth).dx,
      p(draft.neckWidth, draft.backNeckDepth).dy,
    );
    // কাঁধের ঢাল: গলা থেকে কাঁধের প্রান্ত (backFrame, shoulderDropBack)।
    outline.lineTo(
      p(draft.backFrame, draft.shoulderDropBack).dx,
      p(draft.backFrame, draft.shoulderDropBack).dy,
    );
    // আর্মহোলের বাঁক: কাঁধের প্রান্ত থেকে বুকের রেখার পাশের বিন্দু।
    outline.quadraticBezierTo(
      p(draft.backFrame + 2.5, draft.armholeDepth - 2).dx,
      p(draft.backFrame + 2.5, draft.armholeDepth - 2).dy,
      p(draft.halfBust, draft.armholeDepth).dx,
      p(draft.halfBust, draft.armholeDepth).dy,
    );
    // পাশের সেলাই (সাইড সিম): বুক থেকে কোমর পর্যন্ত, ভেতরের দিকে চাপা।
    outline.quadraticBezierTo(
      p(draft.halfBust - draft.waistSuppression * 0.25,
              (draft.armholeDepth + backLength) / 2)
          .dx,
      p(draft.halfBust - draft.waistSuppression * 0.25,
              (draft.armholeDepth + backLength) / 2)
          .dy,
      p(draft.halfWaist, backLength).dx,
      p(draft.halfWaist, backLength).dy,
    );
    // কোমরের রেখা: কোমর থেকে সেন্টার ব্যাক।
    outline.lineTo(p(0, backLength).dx, p(0, backLength).dy);
    // সেন্টার ব্যাক: নিচ থেকে ওপরে।
    outline.close();
    canvas.drawPath(outline, inkPaint);

    // --- সামনের গলার বাঁক (পরামর্শ, ড্যাশ করা) ---
    final frontNeck = Path();
    frontNeck.moveTo(p(0, draft.frontNeckDepth).dx, p(0, draft.frontNeckDepth).dy);
    frontNeck.quadraticBezierTo(
      p(draft.neckWidth * 0.5, draft.frontNeckDepth).dx,
      p(draft.neckWidth * 0.5, draft.frontNeckDepth).dy,
      p(draft.neckWidth, draft.backNeckDepth).dx,
      p(draft.neckWidth, draft.backNeckDepth).dy,
    );
    canvas.drawPath(_dashed(frontNeck, 5, 4), dashedPaint);

    // --- বুকের রেখা (কোবাল্ট) ---
    canvas.drawLine(
      p(0, draft.armholeDepth),
      p(draft.halfBust, draft.armholeDepth),
      cobaltPaint,
    );
    // --- কোমরের রেখা (কোবাল্ট) ---
    canvas.drawLine(
      p(0, backLength),
      p(draft.halfWaist, backLength),
      cobaltPaint,
    );

    // --- কোমরের নচ (Notch) — ছোট ভারমিলিয়ন দাগ ---
    final notchX = p(draft.halfWaist / 2, backLength);
    canvas.drawLine(
      Offset(notchX.dx, notchX.dy - 5),
      Offset(notchX.dx, notchX.dy + 5),
      vermilionPaint,
    );

    // --- লেবেল ---
    _drawLabel(canvas, 'গলা', p(draft.neckWidth + 0.4, 0.6));
    _drawLabel(canvas, 'বুক', p(draft.halfBust + 0.4, draft.armholeDepth));
    _drawLabel(canvas, 'কোমর', p(draft.halfWaist + 0.4, backLength - 0.5));
    _drawLabel(canvas, 'আর্মহোল', p(draft.backFrame + 0.6, draft.armholeDepth - 2.2));

    // --- ধাপের নম্বর (১ গলা, ২ কাঁধ, ৩ আর্মহোল, ৪ বুক, ৫ কোমর, ৬ সামনের গলা) ---
    if (showNumbers) {
      _drawNumber(canvas, p(draft.neckWidth, draft.backNeckDepth), 1);
      _drawNumber(canvas, p(draft.backFrame, draft.shoulderDropBack), 2);
      _drawNumber(canvas, p(draft.halfBust, draft.armholeDepth), 3);
      _drawNumber(canvas, p(draft.halfBust, draft.armholeDepth + 1.5), 4);
      _drawNumber(canvas, p(draft.halfWaist, backLength), 5);
      _drawNumber(canvas, p(0, draft.frontNeckDepth), 6);
    }
  }

  /// নম্বরসহ বৃত্ত আঁকে।
  void _drawNumber(Canvas canvas, Offset at, int number) {
    final circlePaint = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.fill;
    canvas.drawCircle(at, 10, circlePaint);
    final painter = TextPainter(
      text: TextSpan(
        text: '$number',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at - const Offset(3.5, 6));
  }

  /// পথটিকে ড্যাশ (ভাঙা) রেখায় রূপান্তর করে।
  Path _dashed(Path source, double dashWidth, double dashSpace) {
    final dashed = Path();
    for (final metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        dashed.addPath(metric.extractPath(distance, end), Offset.zero);
        distance += dashWidth + dashSpace;
      }
    }
    return dashed;
  }

  void _drawLabel(Canvas canvas, String text, Offset at) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppTheme.cobalt,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant BodicePainter oldDelegate) {
    return oldDelegate.draft != draft ||
        oldDelegate.backLength != backLength ||
        oldDelegate.showNumbers != showNumbers;
  }
}

/// [BodiceDraft]-এর ড্রয়িং দেখানোর উইজেট।
class BodiceDrawing extends StatelessWidget {
  final BodiceDraft draft;
  final double backLength;

  /// ধাপের নম্বর দেখাবে কি না।
  final bool showNumbers;

  const BodiceDrawing({
    super.key,
    required this.draft,
    required this.backLength,
    this.showNumbers = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 300,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(
        painter: BodicePainter(
          draft: draft,
          backLength: backLength,
          showNumbers: showNumbers,
        ),
      ),
    );
  }
}

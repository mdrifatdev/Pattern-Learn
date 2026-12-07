import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/sleeve.dart';
import '../core/trouser.dart';
import '../theme.dart';

/// ডায়াগ্রামে নম্বরসহ বিন্দু আঁকার সহায়ক ফাংশন।
void drawNumberedPoint(Canvas canvas, Offset at, int number) {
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

/// লেবেল আঁকার সহায়ক ফাংশন।
void drawDiagramLabel(Canvas canvas, String text, Offset at, {Color? color}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color ?? AppTheme.cobalt,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    ),
    textDirection: ui.TextDirection.ltr,
  )..layout();
  painter.paint(canvas, at);
}

Path _dashedLine(Offset from, Offset to) {
  final path = Path();
  final total = (to - from).distance;
  const dash = 6.0;
  const gap = 4.0;
  var covered = 0.0;
  while (covered < total) {
    final end = (covered + dash).clamp(0.0, total);
    final a = from + (to - from) * (covered / total);
    final b = from + (to - from) * (end / total);
    path.moveTo(a.dx, a.dy);
    path.lineTo(b.dx, b.dy);
    covered += dash + gap;
  }
  return path;
}

// ---------------------------------------------------------------------------
// শরীরের মাপের ডায়াগ্রাম — ১২টি মাপ কোথায় নিতে হয়, তা ছবিতে দেখায়।
// ---------------------------------------------------------------------------

/// শরীরের সামনের দিকের সরল ছবি — মাথা, ধড়, হাত আর পা।
/// [highlight] দিলে সেই মাপের রেখাটা ভারমিলিয়ন রঙে আঁকা হয়।
class BodyDiagram extends StatelessWidget {
  /// হাইলাইট করতে চাওয়া মাপের কী, যেমন 'chest' — না দিলে সব নীল।
  final String? highlight;

  const BodyDiagram({super.key, this.highlight});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 360,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(
        painter: _BodyPainter(highlight: highlight),
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  final String? highlight;

  _BodyPainter({this.highlight});

  Paint _linePaint(String key) {
    final isHot = highlight == key;
    return Paint()
      ..color = isHot ? AppTheme.vermilion : AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = isHot ? 2.5 : 1.5;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const cx = 150.0;
    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // মাথা: বৃত্ত।
    canvas.drawCircle(const Offset(cx, 32), 18, ink);
    // ঘাড়: ছোট আয়তক্ষেত্রের মতো দুটি রেখা।
    canvas.drawLine(const Offset(cx - 10, 48), const Offset(cx - 10, 62), ink);
    canvas.drawLine(const Offset(cx + 10, 48), const Offset(cx + 10, 62), ink);
    // ধড়: কাঁধ থেকে নিতম্ব পর্যন্ত (ট্র্যাপিজয়েড)।
    final torso = Path()
      ..moveTo(cx - 55, 62)
      ..lineTo(cx + 55, 62)
      ..lineTo(cx + 58, 200)
      ..lineTo(cx + 48, 240)
      ..lineTo(cx - 48, 240)
      ..lineTo(cx - 58, 200)
      ..close();
    canvas.drawPath(torso, ink);
    // হাত: কাঁধ থেকে নিচে।
    canvas.drawLine(const Offset(cx - 55, 66), const Offset(cx - 78, 170), ink);
    canvas.drawLine(const Offset(cx + 55, 66), const Offset(cx + 78, 170), ink);
    // পা: নিতম্ব থেকে নিচে, মাঝখানে ভাগ।
    canvas.drawLine(const Offset(cx - 48, 240), const Offset(cx - 42, 330), ink);
    canvas.drawLine(const Offset(cx + 48, 240), const Offset(cx + 42, 330), ink);
    canvas.drawLine(const Offset(cx, 240), const Offset(cx, 330), ink);

    // মাপের রেখা — ড্যাশ করা, লেবেলসহ।
    void measureLine(String key, double y, double halfWidth, String label) {
      canvas.drawPath(
        _dashedLine(Offset(cx - halfWidth, y), Offset(cx + halfWidth, y)),
        _linePaint(key),
      );
      drawDiagramLabel(canvas, label, Offset(cx + halfWidth + 6, y - 6));
    }

    measureLine('neck', 54, 12, 'গলা');
    measureLine('shoulder', 64, 55, 'কাঁধ');
    measureLine('chest', 120, 62, 'বুক');
    measureLine('waist', 178, 52, 'কোমর');
    measureLine('hip', 232, 58, 'নিতম্ব');
    // হাতার দৈর্ঘ্য — ডান হাত বরাবর তীর।
    canvas.drawPath(
      _dashedLine(const Offset(cx + 84, 70), const Offset(cx + 84, 170)),
      _linePaint('sleeveLength'),
    );
    drawDiagramLabel(canvas, 'হাতা', const Offset(cx + 88, 112));
    // শরীরের দৈর্ঘ্য — বাম দিকে উল্লম্ব রেখা।
    canvas.drawPath(
      _dashedLine(const Offset(58, 62), const Offset(58, 240)),
      _linePaint('bodyLength'),
    );
    drawDiagramLabel(canvas, 'দৈর্ঘ্য', const Offset(6, 140));
  }

  @override
  bool shouldRepaint(covariant _BodyPainter oldDelegate) {
    return oldDelegate.highlight != highlight;
  }
}

// ---------------------------------------------------------------------------
// হাতার ড্রয়িং — ক্যাপ, প্রস্থ আর কাফ, নম্বরসহ ধাপ।
// ---------------------------------------------------------------------------

/// হাতার ড্রাফটের ছবি — ক্যাপের বাঁক, প্রস্থ আর কাফ দেখায়।
class SleeveDrawing extends StatelessWidget {
  final SleeveDraft draft;
  final double sleeveLength;

  const SleeveDrawing({
    super.key,
    required this.draft,
    required this.sleeveLength,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(
        painter: _SleevePainter(draft: draft, sleeveLength: sleeveLength),
      ),
    );
  }
}

class _SleevePainter extends CustomPainter {
  final SleeveDraft draft;
  final double sleeveLength;

  _SleevePainter({required this.draft, required this.sleeveLength});

  @override
  void paint(Canvas canvas, Size size) {
    final s = (size.width / (draft.sleeveWidth * 1.4)).clamp(1.0, double.infinity);
    final heightScale =
        (size.height / ((sleeveLength + draft.capHeight) * 1.1))
            .clamp(1.0, double.infinity);
    final scale = s < heightScale ? s : heightScale;
    final offsetX = (size.width - draft.sleeveWidth * scale) / 2;
    final offsetY = 20.0;

    Offset p(double x, double y) => Offset(offsetX + x * scale, offsetY + y * scale);

    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cobalt = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // হাতার আকৃতি: ক্যাপের বাঁক (ওপরে) + দুই পাশ + কাফ (নিচে)।
    final outline = Path();
    outline.moveTo(p(0, draft.capHeight).dx, p(0, draft.capHeight).dy);
    outline.quadraticBezierTo(
      p(draft.sleeveWidth / 2, -draft.capHeight * 0.4).dx,
      p(draft.sleeveWidth / 2, -draft.capHeight * 0.4).dy,
      p(draft.sleeveWidth, draft.capHeight).dx,
      p(draft.sleeveWidth, draft.capHeight).dy,
    );
    outline.lineTo(
      p(draft.cuffWidth + (draft.sleeveWidth - draft.cuffWidth) / 2,
              sleeveLength + draft.capHeight)
          .dx,
      p(draft.cuffWidth + (draft.sleeveWidth - draft.cuffWidth) / 2,
              sleeveLength + draft.capHeight)
          .dy,
    );
    outline.lineTo(
      p((draft.sleeveWidth - draft.cuffWidth) / 2,
              sleeveLength + draft.capHeight)
          .dx,
      p((draft.sleeveWidth - draft.cuffWidth) / 2,
              sleeveLength + draft.capHeight)
          .dy,
    );
    outline.close();
    canvas.drawPath(outline, ink);

    // ক্যাপের উচ্চতার রেখা (নীল, ড্যাশ করা)।
    canvas.drawPath(
      _dashedLine(p(0, 0), p(draft.sleeveWidth, 0)),
      cobalt,
    );
    // কাফের রেখা।
    canvas.drawLine(
      p((draft.sleeveWidth - draft.cuffWidth) / 2,
          sleeveLength + draft.capHeight),
      p(draft.cuffWidth + (draft.sleeveWidth - draft.cuffWidth) / 2,
          sleeveLength + draft.capHeight),
      cobalt,
    );

    // নম্বরসহ ধাপ: ১ ক্যাপের উচ্চতা, ২ হাতার প্রস্থ, ৩ বাইসেপ, ৪ কাফ।
    drawNumberedPoint(canvas, p(draft.sleeveWidth / 2, 0), 1);
    drawNumberedPoint(canvas, p(draft.sleeveWidth, draft.capHeight), 2);
    drawNumberedPoint(
      canvas,
      p(draft.sleeveWidth, draft.capHeight + sleeveLength * 0.4),
      3,
    );
    drawNumberedPoint(
      canvas,
      p(draft.sleeveWidth / 2, sleeveLength + draft.capHeight),
      4,
    );
    drawDiagramLabel(canvas, 'ক্যাপ', p(draft.sleeveWidth + 0.3, 0));
    drawDiagramLabel(
      canvas,
      'কাফ',
      p(draft.sleeveWidth + 0.3, sleeveLength + draft.capHeight - 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant _SleevePainter oldDelegate) {
    return oldDelegate.draft != draft ||
        oldDelegate.sleeveLength != sleeveLength;
  }
}

// ---------------------------------------------------------------------------
// ট্রাউজারের ড্রয়িং — সামনের পা, নম্বরসহ ধাপ।
// ---------------------------------------------------------------------------

/// ট্রাউজারের সামনের পায়ের ছবি — কোমর, নিতম্ব, ফর্ক, হাঁটু আর তলা দেখায়।
class TrouserDrawing extends StatelessWidget {
  final TrouserDraft draft;
  final double outseam;

  const TrouserDrawing({
    super.key,
    required this.draft,
    required this.outseam,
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
        painter: _TrouserPainter(draft: draft, outseam: outseam),
      ),
    );
  }
}

class _TrouserPainter extends CustomPainter {
  final TrouserDraft draft;
  final double outseam;

  _TrouserPainter({required this.draft, required this.outseam});

  @override
  void paint(Canvas canvas, Size size) {
    final legWidth = draft.frontHipWidth + draft.frontFork;
    final s = (size.width / (legWidth * 1.5)).clamp(1.0, double.infinity);
    final heightScale = (size.height / (outseam * 1.1)).clamp(1.0, double.infinity);
    final scale = s < heightScale ? s : heightScale;
    final offsetX = (size.width - legWidth * scale) / 2;
    const offsetY = 16.0;

    Offset p(double x, double y) => Offset(offsetX + x * scale, offsetY + y * scale);

    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cobalt = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final riseY = draft.frontRise;
    final kneeY = draft.kneeFromWaist;

    // সামনের পা: কোমর → নিতম্ব → হাঁটু → তলা → ভেতরের দিক → ফর্ক → কোমর।
    final leg = Path();
    leg.moveTo(p(0, 0).dx, p(0, 0).dy);
    leg.lineTo(p(draft.frontWaistWidth, 0).dx, p(draft.frontWaistWidth, 0).dy);
    leg.lineTo(p(draft.frontHipWidth, riseY).dx, p(draft.frontHipWidth, riseY).dy);
    leg.lineTo(p(draft.frontKneeWidth, kneeY).dx, p(draft.frontKneeWidth, kneeY).dy);
    leg.lineTo(
      p(draft.frontBottomWidth, outseam).dx,
      p(draft.frontBottomWidth, outseam).dy,
    );
    leg.lineTo(p(0, outseam).dx, p(0, outseam).dy);
    leg.lineTo(p(draft.frontFork, riseY).dx, p(draft.frontFork, riseY).dy);
    leg.quadraticBezierTo(
      p(draft.frontFork * 0.4, riseY * 0.5).dx,
      p(draft.frontFork * 0.4, riseY * 0.5).dy,
      p(0, 0).dx,
      p(0, 0).dy,
    );
    canvas.drawPath(leg, ink);

    // কোমরের রেখা আর হাঁটুর রেখা (নীল, ড্যাশ করা)।
    canvas.drawPath(
      _dashedLine(p(0, riseY), p(draft.frontHipWidth, riseY)),
      cobalt,
    );
    canvas.drawPath(
      _dashedLine(p(0, kneeY), p(draft.frontKneeWidth, kneeY)),
      cobalt,
    );

    // নম্বরসহ ধাপ: ১ কোমর, ২ নিতম্ব, ৩ ফর্ক/রাইজ, ৪ হাঁটু, ৫ তলা।
    drawNumberedPoint(canvas, p(draft.frontWaistWidth, 0), 1);
    drawNumberedPoint(canvas, p(draft.frontHipWidth, riseY), 2);
    drawNumberedPoint(canvas, p(draft.frontFork, riseY), 3);
    drawNumberedPoint(canvas, p(draft.frontKneeWidth, kneeY), 4);
    drawNumberedPoint(canvas, p(draft.frontBottomWidth, outseam), 5);
    drawDiagramLabel(canvas, 'কোমর', p(draft.frontWaistWidth + 0.4, 0));
    drawDiagramLabel(canvas, 'নিতম্ব', p(draft.frontHipWidth + 0.4, riseY - 0.4));
    drawDiagramLabel(canvas, 'হাঁটু', p(draft.frontKneeWidth + 0.4, kneeY - 0.4));
    drawDiagramLabel(canvas, 'তলা', p(draft.frontBottomWidth + 0.4, outseam - 0.4));
  }

  @override
  bool shouldRepaint(covariant _TrouserPainter oldDelegate) {
    return oldDelegate.draft != draft || oldDelegate.outseam != outseam;
  }
}

// ---------------------------------------------------------------------------
// শার্টের অংশের ডায়াগ্রাম — সামনের দিক, প্রতিটি অংশে নম্বর ও লেবেল।
// ---------------------------------------------------------------------------

/// শার্টের সামনের দিকের ছবি — কলার, ইয়োক, প্ল্যাকেট, হাতা, কাফ,
/// পকেট আর হেম নম্বরসহ দেখায়।
class ShirtPartsDiagram extends StatelessWidget {
  const ShirtPartsDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 340,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(painter: _ShirtPartsPainter()),
    );
  }
}

class _ShirtPartsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cx = 150.0;
    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // কলার: গলার চারপাশে ভাঁজ।
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(cx, 48), radius: 22),
      0,
      3.14,
      false,
      ink,
    );
    // ধড়: কাঁধ থেকে নিচ পর্যন্ত।
    final body = Path()
      ..moveTo(cx - 52, 52)
      ..lineTo(cx + 52, 52)
      ..lineTo(cx + 58, 240)
      ..lineTo(cx - 58, 240)
      ..close();
    canvas.drawPath(body, ink);
    // ইয়োক: পেছনের কাঁধের পট্টি — কাঁধের নিচে রেখা।
    canvas.drawLine(const Offset(cx - 52, 78), const Offset(cx + 52, 78), ink);
    // প্ল্যাকেট: সামনের মাঝখানে উল্লম্ব রেখা।
    canvas.drawLine(const Offset(cx - 12, 52), const Offset(cx - 12, 240), ink);
    canvas.drawLine(const Offset(cx + 12, 52), const Offset(cx + 12, 240), ink);
    // হাতা: দুই পাশে।
    canvas.drawLine(const Offset(cx - 52, 56), const Offset(cx - 82, 170), ink);
    canvas.drawLine(const Offset(cx + 52, 56), const Offset(cx + 82, 170), ink);
    // কাফ: হাতার নিচে।
    canvas.drawLine(const Offset(cx - 82, 150), const Offset(cx - 70, 150), ink);
    canvas.drawLine(const Offset(cx + 82, 150), const Offset(cx + 70, 150), ink);
    // পকেট: বুকের বাম দিকে আয়তক্ষেত্র।
    canvas.drawRect(
      Rect.fromLTWH(cx + 8, 120, 30, 36),
      ink,
    );
    // হেম: নিচের ভাঁজের রেখা।
    canvas.drawLine(const Offset(cx - 58, 224), const Offset(cx + 58, 224), ink);

    // নম্বর: ১ কলার, ২ ইয়োক, ৩ প্ল্যাকেট, ৪ হাতা, ৫ কাফ, ৬ পকেট, ৭ হেম।
    drawNumberedPoint(canvas, const Offset(cx, 30), 1);
    drawNumberedPoint(canvas, const Offset(cx - 40, 70), 2);
    drawNumberedPoint(canvas, const Offset(cx, 100), 3);
    drawNumberedPoint(canvas, const Offset(cx - 78, 110), 4);
    drawNumberedPoint(canvas, const Offset(cx - 76, 158), 5);
    drawNumberedPoint(canvas, const Offset(cx + 23, 138), 6);
    drawNumberedPoint(canvas, const Offset(cx, 232), 7);
    drawDiagramLabel(canvas, '১ কলার', const Offset(cx + 40, 18));
    drawDiagramLabel(canvas, '২ ইয়োক', const Offset(8, 62));
    drawDiagramLabel(canvas, '৩ প্ল্যাকেট', const Offset(cx + 30, 96));
    drawDiagramLabel(canvas, '৪ হাতা', const Offset(8, 104));
    drawDiagramLabel(canvas, '৫ কাফ', const Offset(8, 152));
    drawDiagramLabel(canvas, '৬ পকেট', const Offset(cx + 52, 132));
    drawDiagramLabel(canvas, '৭ হেম', const Offset(cx + 30, 224));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// প্যান্টের অংশের ডায়াগ্রাম — সামনের দিক, প্রতিটি অংশে নম্বর ও লেবেল।
// ---------------------------------------------------------------------------

/// প্যান্টের সামনের দিকের ছবি — ওয়েস্টব্যান্ড, চেইনের পট্টি, পকেট,
/// পা, ইনসিম, হাঁটু আর মুড়ি নম্বরসহ দেখায়।
class PantPartsDiagram extends StatelessWidget {
  const PantPartsDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 340,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(painter: _PantPartsPainter()),
    );
  }
}

class _PantPartsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cx = 150.0;
    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // ওয়েস্টব্যান্ড: ওপরের পট্টি।
    canvas.drawRect(Rect.fromLTWH(cx - 60, 20, 120, 22), ink);
    // পা: কোমর থেকে তলা পর্যন্ত, মাঝখানে ভাগ।
    final legs = Path()
      ..moveTo(cx - 60, 42)
      ..lineTo(cx + 60, 42)
      ..lineTo(cx + 52, 300)
      ..lineTo(cx + 8, 300)
      ..lineTo(cx, 120)
      ..lineTo(cx - 8, 300)
      ..lineTo(cx - 52, 300)
      ..close();
    canvas.drawPath(legs, ink);
    // চেইনের পট্টি: সামনের মাঝখানে।
    canvas.drawLine(const Offset(cx - 8, 42), const Offset(cx - 8, 110), ink);
    // পকেট: সামনের দুই পাশে বাঁকা রেখা।
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(cx - 52, 70), radius: 20),
      0,
      1.57,
      false,
      ink,
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(cx + 52, 70), radius: 20),
      3.14,
      1.57,
      false,
      ink,
    );
    // হাঁটুর রেখা।
    canvas.drawLine(const Offset(cx - 56, 200), const Offset(cx + 56, 200), ink);
    // মুড়ি: তলার ভাঁজের রেখা।
    canvas.drawLine(const Offset(cx - 52, 284), const Offset(cx + 52, 284), ink);

    // নম্বর: ১ ওয়েস্টব্যান্ড, ২ চেইনের পট্টি, ৩ পকেট, ৪ পা, ৫ ইনসিম, ৬ হাঁটু, ৭ মুড়ি।
    drawNumberedPoint(canvas, const Offset(cx, 31), 1);
    drawNumberedPoint(canvas, const Offset(cx + 4, 80), 2);
    drawNumberedPoint(canvas, const Offset(cx - 52, 62), 3);
    drawNumberedPoint(canvas, const Offset(cx + 40, 160), 4);
    drawNumberedPoint(canvas, const Offset(cx - 4, 160), 5);
    drawNumberedPoint(canvas, const Offset(cx - 56, 200), 6);
    drawNumberedPoint(canvas, const Offset(cx, 292), 7);
    drawDiagramLabel(canvas, '১ ওয়েস্টব্যান্ড', const Offset(cx + 40, 22));
    drawDiagramLabel(canvas, '২ চেইন', const Offset(cx + 24, 76));
    drawDiagramLabel(canvas, '৩ পকেট', const Offset(8, 56));
    drawDiagramLabel(canvas, '৪ পা', const Offset(cx + 62, 156));
    drawDiagramLabel(canvas, '৫ ইনসিম', const Offset(8, 156));
    drawDiagramLabel(canvas, '৬ হাঁটু', const Offset(8, 196));
    drawDiagramLabel(canvas, '৭ মুড়ি', const Offset(cx + 30, 284));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// ডার্ট ম্যানিপুলেশন — কোমরের ডার্ট পাশের সেলাইয়ে সরানো (আগে / পরে)।
// ---------------------------------------------------------------------------

/// দুটি বডিসের ছবি — বামে কোমরে ডার্ট, ডানে ডার্ট পাশের সেলাইয়ে সরানো।
/// দুটোতেই মোট চাপ ৫" — শুধু জায়গা বদলেছে।
class DartTransferDiagram extends StatelessWidget {
  const DartTransferDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 240,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(painter: _DartTransferPainter()),
    );
  }
}

class _DartTransferPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final vermilion = Paint()
      ..color = AppTheme.vermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    void bodice(double left, double top) {
      // সরল বডিস: ওপরে কাঁধ, নিচে কোমর।
      final outline = Path()
        ..moveTo(left + 10, top)
        ..lineTo(left + 90, top)
        ..lineTo(left + 84, top + 130)
        ..lineTo(left + 16, top + 130)
        ..close();
      canvas.drawPath(outline, ink);
    }

    // বামে: কোমরে ডার্ট (নিচের মাঝখানে ত্রিভুজ)।
    bodice(30, 30);
    final waistDart = Path()
      ..moveTo(65, 160)
      ..lineTo(80, 160)
      ..lineTo(72.5, 100)
      ..close();
    canvas.drawPath(waistDart, vermilion);
    drawDiagramLabel(canvas, 'আগে: কোমরে ডার্ট', const Offset(30, 172));
    drawDiagramLabel(canvas, 'চাপ ৫"', const Offset(30, 190));

    // ডানে: ডার্ট পাশের সেলাইয়ে সরানো (ডান পাশে ত্রিভুজ)।
    bodice(180, 30);
    final sideDart = Path()
      ..moveTo(264, 80)
      ..lineTo(264, 100)
      ..lineTo(220, 90)
      ..close();
    canvas.drawPath(sideDart, vermilion);
    drawDiagramLabel(canvas, 'পরে: পাশের সেলাইয়ে ডার্ট', const Offset(180, 172));
    drawDiagramLabel(canvas, 'চাপ একই ৫"', const Offset(180, 190));

    // মাঝখানে তীর।
    canvas.drawLine(const Offset(148, 95), const Offset(168, 95), ink);
    drawDiagramLabel(canvas, '→', const Offset(150, 88));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// প্রিন্সেস সিম — কাঁধ থেকে কোমর পর্যন্ত বাঁকা সেলাই, বুকের পয়েন্ট দিয়ে।
// ---------------------------------------------------------------------------

/// বডিসের ছবি — কাঁধ থেকে বুকের পয়েন্ট হয়ে কোমর পর্যন্ত বাঁকা রেখা।
class PrincessSeamDiagram extends StatelessWidget {
  const PrincessSeamDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(painter: _PrincessSeamPainter()),
    );
  }
}

class _PrincessSeamPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cx = 150.0;
    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cobalt = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // বডিসের আকৃতি।
    final outline = Path()
      ..moveTo(cx - 60, 20)
      ..lineTo(cx + 60, 20)
      ..lineTo(cx + 54, 200)
      ..lineTo(cx - 54, 200)
      ..close();
    canvas.drawPath(outline, ink);
    // গলা: ওপরের মাঝখানে বাঁক।
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(cx, 20), radius: 22),
      0,
      3.14,
      false,
      ink,
    );
    // প্রিন্সেস সিম: কাঁধ থেকে বুকের পয়েন্ট হয়ে কোমর পর্যন্ত বাঁকা রেখা।
    final seam = Path()
      ..moveTo(cx - 30, 20)
      ..quadraticBezierTo(cx - 22, 110, cx - 26, 200);
    canvas.drawPath(seam, cobalt);
    // বুকের পয়েন্ট (Bust Point) — লাল বিন্দু।
    canvas.drawCircle(
      const Offset(cx - 24, 110),
      5,
      Paint()..color = AppTheme.vermilion,
    );
    drawDiagramLabel(canvas, 'প্রিন্সেস সিম', const Offset(cx + 66, 100));
    drawDiagramLabel(canvas, 'বুকের পয়েন্ট', const Offset(cx + 66, 118));
    drawDiagramLabel(canvas, 'কাঁধ', const Offset(cx - 70, 14));
    drawDiagramLabel(canvas, 'কোমর', const Offset(cx - 70, 196));
    drawNumberedPoint(canvas, const Offset(cx - 30, 20), 1);
    drawNumberedPoint(canvas, const Offset(cx - 24, 110), 2);
    drawNumberedPoint(canvas, const Offset(cx - 26, 200), 3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// প্লিট — নাইফ প্লিটের ভাঁজ: দেখা যায় ১ ভাগ, লুকানো ২ ভাগ।
// ---------------------------------------------------------------------------

/// নাইফ প্লিটের ওপর থেকে দেখা ছবি — ৩ ভাঁজ, মাঝখানেরটা লুকানো।
class PleatDiagram extends StatelessWidget {
  const PleatDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(painter: _PleatPainter()),
    );
  }
}

class _PleatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cobalt = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // তিনটি প্লিট — প্রতিটিতে দেখা যায় ১ ভাগ, লুকানো ২ ভাগ।
    const startX = 40.0;
    const foldWidth = 60.0;
    for (var i = 0; i < 3; i++) {
      final x = startX + i * (foldWidth + 20);
      // ভাঁজের আকৃতি: আয়তক্ষেত্রের মতো, ভেতরে লুকানো ভাঁজের ড্যাশ রেখা।
      canvas.drawRect(Rect.fromLTWH(x, 40, foldWidth, 100), ink);
      canvas.drawPath(
        _dashedLine(Offset(x + foldWidth / 3, 40), Offset(x + foldWidth / 3, 140)),
        cobalt,
      );
      canvas.drawPath(
        _dashedLine(
          Offset(x + foldWidth * 2 / 3, 40),
          Offset(x + foldWidth * 2 / 3, 140),
        ),
        cobalt,
      );
      drawDiagramLabel(canvas, '১ ভাগ দেখা যায়', Offset(x, 150));
    }
    drawDiagramLabel(canvas, 'নাইফ প্লিট: কাপড় = তৈরি প্রস্থ × ৩', const Offset(40, 12));
    drawDiagramLabel(canvas, 'ড্যাশ = লুকানো ভাঁজ', const Offset(40, 176));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// স্কার্টের ড্রয়িং — এ-লাইন স্কার্ট: কোমর, নিতম্ব, হেম, ডার্ট।
// ---------------------------------------------------------------------------

/// এ-লাইন স্কার্টের ছবি — কোয়ার্টার কোমর, নিতম্ব, হেম আর ডার্ট দেখায়।
class SkirtDrawing extends StatelessWidget {
  final double quarterWaist;
  final double quarterHip;
  final double aLineHem;
  final double length;

  const SkirtDrawing({
    super.key,
    required this.quarterWaist,
    required this.quarterHip,
    required this.aLineHem,
    required this.length,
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
        painter: _SkirtPainter(
          quarterWaist: quarterWaist,
          quarterHip: quarterHip,
          aLineHem: aLineHem,
          length: length,
        ),
      ),
    );
  }
}

class _SkirtPainter extends CustomPainter {
  final double quarterWaist;
  final double quarterHip;
  final double aLineHem;
  final double length;

  _SkirtPainter({
    required this.quarterWaist,
    required this.quarterHip,
    required this.aLineHem,
    required this.length,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // দৈর্ঘ্য অনুযায়ী স্কেল — ছবি ৩০০ পিক্সেলের মধ্যে ধরাতে।
    final scale = (240 / length).clamp(0.5, 20.0);
    final widthScale = (size.width * 0.55 / (aLineHem * 2)).clamp(0.5, 20.0);
    final s = scale < widthScale ? scale : widthScale;
    final cx = size.width / 2;
    const topY = 30.0;

    Offset p(double x, double y) => Offset(cx + x * s, topY + y * s);

    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cobalt = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final vermilion = Paint()
      ..color = AppTheme.vermilion
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // স্কার্টের আকৃতি: কোমর (ওপরে সরু) → নিতম্ব → হেম (নিচে ছড়ানো)।
    final outline = Path()
      ..moveTo(p(-quarterWaist, 0).dx, p(-quarterWaist, 0).dy)
      ..lineTo(p(quarterWaist, 0).dx, p(quarterWaist, 0).dy)
      ..lineTo(p(aLineHem, length).dx, p(aLineHem, length).dy)
      ..lineTo(p(-aLineHem, length).dx, p(-aLineHem, length).dy)
      ..close();
    canvas.drawPath(outline, ink);
    // নিতম্বের রেখা — কোমর থেকে দৈর্ঘ্যের এক-তৃতীয়াংশ নিচে।
    final hipY = length / 3;
    canvas.drawPath(
      _dashedLine(p(-quarterHip, hipY), p(quarterHip, hipY)),
      cobalt,
    );
    // ডার্ট: কোমরের মাঝখানে দুটি ছোট ত্রিভুজ।
    for (final dx in [-quarterWaist / 2, quarterWaist / 2]) {
      final dart = Path()
        ..moveTo(p(dx - 0.75, 0).dx, p(dx - 0.75, 0).dy)
        ..lineTo(p(dx + 0.75, 0).dx, p(dx + 0.75, 0).dy)
        ..lineTo(p(dx, hipY * 0.7).dx, p(dx, hipY * 0.7).dy)
        ..close();
      canvas.drawPath(dart, vermilion);
    }

    drawDiagramLabel(canvas, 'কোমর', Offset(cx + quarterWaist * s + 8, topY - 4));
    drawDiagramLabel(canvas, 'নিতম্ব', Offset(cx + quarterHip * s + 8, topY + hipY * s - 4));
    drawDiagramLabel(canvas, 'হেম (এ-লাইন)', Offset(cx + aLineHem * s + 8, topY + length * s - 4));
    drawDiagramLabel(canvas, 'ডার্ট', Offset(cx - quarterWaist * s - 44, topY + 4));
  }

  @override
  bool shouldRepaint(covariant _SkirtPainter oldDelegate) {
    return oldDelegate.quarterWaist != quarterWaist ||
        oldDelegate.quarterHip != quarterHip ||
        oldDelegate.aLineHem != aLineHem ||
        oldDelegate.length != length;
  }
}

// ---------------------------------------------------------------------------
// CAD ওয়ার্কফ্লো — বায়ার স্পেক থেকে কাটিং পর্যন্ত ৫টি ধাপের বাক্স।
// ---------------------------------------------------------------------------

/// CAD-এর কাজের ধাপগুলোর ছবি — ৫টি বাক্স, তীর দিয়ে জোড়া।
class CadWorkflowDiagram extends StatelessWidget {
  const CadWorkflowDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: CustomPaint(painter: _CadWorkflowPainter()),
    );
  }
}

class _CadWorkflowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = AppTheme.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final cobaltFill = Paint()
      ..color = AppTheme.cobalt
      ..style = PaintingStyle.fill;

    const steps = [
      '১. বায়ার স্পেক',
      '২. ডিজিটাল প্যাটার্ন',
      '৩. গ্রেডিং',
      '৪. মার্কার',
      '৫. কাটিং',
    ];
    const boxWidth = 220.0;
    const boxHeight = 34.0;
    const startX = 40.0;
    const startY = 16.0;
    const gap = 14.0;

    for (var i = 0; i < steps.length; i++) {
      final y = startY + i * (boxHeight + gap);
      final rect = Rect.fromLTWH(startX, y, boxWidth, boxHeight);
      canvas.drawRect(rect, ink);
      drawDiagramLabel(canvas, steps[i], Offset(startX + 12, y + 10));
      drawNumberedPoint(canvas, Offset(startX + boxWidth + 22, y + 17), i + 1);
      if (i < steps.length - 1) {
        // নিচের বাক্সের দিকে তীর।
        final arrowX = startX + boxWidth / 2;
        canvas.drawLine(
          Offset(arrowX, y + boxHeight),
          Offset(arrowX, y + boxHeight + gap - 4),
          cobaltFill,
        );
      }
    }
    drawDiagramLabel(
      canvas,
      'ভুল হলে আগের ধাপে ফিরে ঠিক করা যায়',
      const Offset(40, 258),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

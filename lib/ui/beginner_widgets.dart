import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/beginner.dart';
import 'glossary_page.dart';
import 'lesson_widgets.dart';

/// বিগিনার-ব্যাখ্যার UI — v1.3.0।
///
/// প্রতিটি লেভেল পাতার শুরুতে বসে: "একদম নতুনদের জন্য" পরিচয়,
/// ধাপ-ছবি (CustomPainter), আর প্রতিটি ধাপের উপমা/কেন/উদাহরণ/ভুল।

/// একটি লেভেলের বিগিনার-সেকশন।
class BeginnerSection extends StatelessWidget {
  /// লেভেল আইডি, যেমন 'level_3'।
  final String levelId;

  const BeginnerSection({super.key, required this.levelId});

  @override
  Widget build(BuildContext context) {
    final intro = beginnerIntros[levelId];
    final boxes = beginnerBoxes[levelId] ?? const <BeginnerBox>[];
    if (intro == null || boxes.isEmpty) return const SizedBox.shrink();
    // সংকুচিত (Collapsed) অবস্থায় শুরু হয়, যাতে লেসনের মূল বিষয়বস্তু
    // (শিরোনাম, ক্যালকুলেটর, কুইজ) নিচে সরে না যায় — নতুনরা ট্যাপ করে
    // খুলে পড়বেন।
    return Card(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      child: ExpansionTile(
        title: const Text(
          'একদম নতুনদের জন্য — ধাপে ধাপে ব্যাখ্যা',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('উপমা, কেন, উদাহরণ আর সাধারণ ভুল — ট্যাপ করে খুলুন'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoBox(
                  title: 'এই লেভেলে কী শিখবেন',
                  body:
                      '${intro.whatYouWillLearn}\n\n${intro.prerequisites}',
                ),
                const SectionHeading('ধাপে ধাপে ছবি — কীভাবে আঁকবেন'),
                const Text(
                  'নিচের ছবিতে ড্রাফটের ধাপগুলো নম্বর দিয়ে দেখানো হয়েছে। '
                  '১ নম্বর থেকে শুরু করুন, নম্বর অনুযায়ী এগোন — প্রতিটি নম্বর '
                  'একটা ধাপ।',
                  style: TextStyle(fontSize: 15, height: 1.6),
                ),
                const SizedBox(height: 8),
                StepDiagram(kind: intro.diagramKind),
                for (final box in boxes) _BeginnerBoxView(box: box),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BeginnerBoxView extends StatelessWidget {
  final BeginnerBox box;

  const _BeginnerBoxView({required this.box});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              box.heading,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _row('উপমা', box.analogy, Icons.lightbulb_outlined),
            _row('কেন?', box.why, Icons.help_outline),
            _row('উদাহরণ', box.workedExample, Icons.calculate_outlined),
            _row(
              'সাধারণ ভুল',
              box.mistake,
              Icons.warning_amber_outlined,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final term in box.glossaryTerms)
                  ActionChip(
                    label: Text(term),
                    avatar: const Icon(Icons.book_outlined, size: 16),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const GlossaryPage(),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 15, height: 1.6),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ধাপ-ছবি — CustomPainter দিয়ে আঁকা, কোনো বাইরের ছবি নয়।
///
/// kind অনুযায়ী আলাদা আকৃতি: bodice (আয়তক্ষেত্রের ফ্রেম + বুকের
/// রেখা + গলা), trouser (দুই পা), skirt (ট্র্যাপিজয়েড), sleeve
/// (হাতার ক্যাপ), general (সাধারণ ধাপ-তীর)।
class StepDiagram extends StatelessWidget {
  /// ডায়াগ্রামের ধরন।
  final String kind;

  const StepDiagram({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          height: 220,
          child: CustomPaint(
            painter: _StepDiagramPainter(
              kind: kind,
              labelColor: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepDiagramPainter extends CustomPainter {
  final String kind;
  final Color labelColor;

  _StepDiagramPainter({required this.kind, required this.labelColor});

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final dashed = Paint()
      ..color = const Color(0xFFB91C1C)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    switch (kind) {
      case 'bodice':
        _rect(canvas, line, 40, 20, w - 40, h - 30);
        _hLine(canvas, dashed, 40, w - 40, 20 + (h - 50) * 0.55);
        _point(canvas, 40, 20, '১');
        _point(canvas, w - 40, 20, '২');
        _point(canvas, 40, 20 + (h - 50) * 0.55, '৩');
        _point(canvas, w - 40, h - 30, '৪');
        _label(canvas, w / 2, 12, 'ফ্রেম: অর্ধ-বুক × দৈর্ঘ্য');
        _label(canvas, w / 2, h - 12, '৩ বুকের রেখা · ৪ কোমরের রেখা');
      case 'trouser':
        _rect(canvas, line, 40, 20, w / 2 - 10, h - 30);
        _rect(canvas, line, w / 2 + 10, 20, w - 40, h - 30);
        _point(canvas, 40, 20, '১');
        _point(canvas, w - 40, 20, '২');
        _point(canvas, w / 2 - 10, h / 2, '৩');
        _point(canvas, w / 2 + 10, h / 2, '৪');
        _label(canvas, w / 2, 12, 'সামনের পা · পেছনের পা');
        _label(canvas, w / 2, h - 12, '৩ ফর্ক · ৪ হাঁটু');
      case 'skirt':
        final path = Path()
          ..moveTo(w / 2 - 50, 30)
          ..lineTo(w / 2 + 50, 30)
          ..lineTo(w / 2 + 90, h - 30)
          ..lineTo(w / 2 - 90, h - 30)
          ..close();
        canvas.drawPath(path, line);
        _point(canvas, w / 2 - 50, 30, '১');
        _point(canvas, w / 2 + 50, 30, '২');
        _point(canvas, w / 2 + 90, h - 30, '৩');
        _point(canvas, w / 2 - 90, h - 30, '৪');
        _label(canvas, w / 2, 12, 'এ-লাইন স্কার্ট');
        _label(canvas, w / 2, h - 12, '৩ হেম · ৪ ডার্ট');
      case 'sleeve':
        final cap = Path()
          ..moveTo(40, h - 30)
          ..quadraticBezierTo(w / 2, 10, w - 40, h - 30)
          ..close();
        canvas.drawPath(cap, line);
        _point(canvas, w / 2, 30, '১');
        _point(canvas, 40, h - 30, '২');
        _point(canvas, w - 40, h - 30, '৩');
        _point(canvas, w / 2, h - 30, '৪');
        _label(canvas, w / 2, 12, 'হাতার ক্যাপ');
        _label(canvas, w / 2, h - 12, '২–৩ হাতার প্রস্থ · ৪ ক্যাপের মাঝখান');
      default:
        // general: ৪টি ধাপের তীর-ছক।
        for (var i = 0; i < 4; i++) {
          final y = 30.0 + i * 45;
          _rect(canvas, line, 40, y, w - 40, y + 32);
          _point(canvas, 56, y + 16, '${i + 1}');
        }
        _label(canvas, w / 2, h - 12, '১ → ২ → ৩ → ৪: ধাপে ধাপে এগোন');
    }
  }

  void _rect(Canvas canvas, Paint paint, double x1, double y1, double x2, double y2) {
    canvas.drawRect(Rect.fromPoints(Offset(x1, y1), Offset(x2, y2)), paint);
  }

  void _hLine(Canvas canvas, Paint paint, double x1, double x2, double y) {
    canvas.drawLine(Offset(x1, y), Offset(x2, y), paint);
  }

  void _point(Canvas canvas, double x, double y, String label) {
    final paint = Paint()..color = const Color(0xFFB91C1C);
    canvas.drawCircle(Offset(x, y), 12, paint);
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  void _label(Canvas canvas, double x, double y, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: labelColor, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// গাণিতিক বৃত্ত আঁকার সহায়ক — ভবিষ্যতের ডায়াগ্রামের জন্য রাখা।
double diagramPointX(double fraction, double width) =>
    math.max(0, math.min(width, fraction * width));

import 'package:flutter/material.dart';

import '../data/diy.dart';
import '../data/garments.dart';
import 'beginner_widgets.dart';
import 'glossary_page.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// নতুন পোশাকের ড্রাফট (New Garment Drafting) — v1.7.0।
///
/// টি-শার্ট, পোলো শার্ট, হুডি আর জিন্স প্যান্টের পূর্ণ ড্রাফটিং
/// লেসন। এগুলো আলাদা সেকশন — ১২ লেভেলের প্রগ্রেস আর
/// সার্টিফিকেটের নিয়ম আগের মতোই থাকে।
class GarmentsPage extends StatelessWidget {
  const GarmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নতুন পোশাকের ড্রাফট')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'বাংলাদেশের ফ্যাক্টরিতে সবচেয়ে বেশি তৈরি হয় এই চারটি '
            'পোশাক — টি-শার্ট, পোলো, হুডি আর জিন্স। প্রতিটির পূর্ণ '
            'ড্রাফট ধাপে ধাপে, আসল সংখ্যা দিয়ে, বাংলায়।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          for (final lesson in garmentLessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GarmentLessonPage(lesson: lesson),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.checkroom_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(lesson.subtitle),
                              const SizedBox(height: 4),
                              Text(
                                '${lesson.steps.length}টি ধাপ · কুইজসহ',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// একটি পোশাকের ড্রাফটিং লেসনের পাতা।
class GarmentLessonPage extends StatelessWidget {
  final GarmentLesson lesson;

  const GarmentLessonPage({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(lesson.intro, style: const TextStyle(fontSize: 15, height: 1.6)),
          const SectionHeading('উদাহরণের মাপ (M সাইজ)'),
          for (final (name, value) in lesson.measurements)
            ResultRow(label: name, value: value),
          const SectionHeading('প্যাটার্নের টুকরোগুলো'),
          for (final piece in lesson.pieces)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.content_cut_outlined, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${piece.name} — ${piece.use}',
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          const SectionHeading('ধাপে ধাপে ছবি'),
          StepDiagram(kind: lesson.diagramKind),
          const SectionHeading('ধাপে ধাপে ড্রাফট'),
          for (final step in lesson.steps) _StepView(step: step),
          const SectionHeading('কুইজ — নিজেকে যাচাই করুন'),
          QuizWidget(lessonId: lesson.id, questions: lesson.quiz),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// একটি ধাপ — নির্দেশনা + উপমা/কেন/উদাহরণ/ভুল + শব্দকোষের চিপ।
class _StepView extends StatelessWidget {
  final DiyStep step;

  const _StepView({required this.step});

  Widget _row(String label, String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label: $text',
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          step.title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row('কী করবেন', step.instruction, Icons.edit_outlined),
                _row('উপমা', step.analogy, Icons.lightbulb_outlined),
                _row('কেন', step.why, Icons.help_outline),
                _row('উদাহরণ', step.workedExample, Icons.calculate_outlined),
                _row('সাধারণ ভুল', step.mistake, Icons.warning_amber_outlined),
                if (step.glossaryTerms.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final term in step.glossaryTerms)
                        ActionChip(
                          label: Text(term),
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
        ],
      ),
    );
  }
}

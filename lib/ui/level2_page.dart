import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'diagrams.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'measurement_form.dart';
import 'quiz_widget.dart';

/// লেভেল ২ — শরীরের মাপ নেওয়া (Body Measurement)
class Level2Page extends StatelessWidget {
  const Level2Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_2'),
        const Text(
          'লেভেল ২ — শরীরের মাপ নেওয়া',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'ভালো প্যাটার্নের প্রথম শর্ত — সঠিক মাপ। নিচের ১২টি মাপ কীভাবে '
          'নিতে হয়, তা শিখে নিজের মাপ লিখে সংরক্ষণ করুন।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level2Sections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('শরীরের ছবি — মাপ কোথায় নেবেন'),
        const Text(
          'ছবিতে দেখুন প্রতিটি মাপ শরীরের কোথায় নিতে হয় — নীল রেখাগুলো '
          'মাপের জায়গা দেখায়।',
          style: TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 12),
        const BodyDiagram(),
        const SectionHeading('১২টি মাপ — কীভাবে নেবেন'),
        ...level2Measurements.asMap().entries.map((entry) {
          final index = entry.key;
          final m = entry.value;
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}. ${m.bn} (${m.en})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(m.howTo, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    'টিপস: ${m.tip}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SectionHeading('অনুশীলন — নিজের মাপ লিখি'),
        const Text(
          'নিজের মাপগুলো লিখে সংরক্ষণ করুন। লেভেল ৩-এর বডিস ব্লকে এই মাপগুলো '
          'আগেই ভরা থাকবে।',
          style: TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 12),
        const MeasurementForm(
          keys: [
            'chest',
            'waist',
            'hip',
            'shoulder',
            'sleeveLength',
            'bodyLength',
            'neck',
            'armholeDepth',
            'armholeCirc',
            'backLength',
            'frontLength',
            'wrist',
          ],
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_2', questions: level2Quiz),
        const CompleteButton(levelId: 'level_2'),
      ],
    );
  }
}

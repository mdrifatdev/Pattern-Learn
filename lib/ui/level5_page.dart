import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'diagrams.dart';
import 'draft_calculators.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ৫ — প্যান্ট / ট্রাউজার
class Level5Page extends StatelessWidget {
  const Level5Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_5'),
        const Text(
          'লেভেল ৫ — প্যান্ট / ট্রাউজার',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'শার্টের পর এবার নিচের অংশ — প্যান্টের ড্রাফট। সামনের ও পেছনের '
          'পা আলাদা করে আঁকতে হয়।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level5Sections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('মাপ দিন — ট্রাউজার ড্রাফট'),
        const TrouserCalculatorSection(),
        const SectionHeading('ড্রাফটের ধাপগুলো — কীভাবে আঁকবেন'),
        for (final step in level5Steps)
          LessonSectionView(heading: step.heading, body: step.body),
        const SectionHeading('প্যান্টের অংশগুলো (Pieces)'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final piece in level5Pieces)
                  ListTile(
                    leading: const Icon(Icons.check_box_outlined),
                    title: Text(piece.$1),
                    trailing: Text(
                      piece.$2,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SectionHeading('প্যান্টের অংশের নাম — কোনটা কী, কোথায়'),
        const PantPartsDiagram(),
        const SizedBox(height: 8),
        const Text(
          'ছবিতে নম্বর দেখে নিচের তালিকা মিলিয়ে নিন — প্রতিটি অংশের নাম, '
          'কী, কোথায় থাকে, আর প্যাটার্নের টুকরোর নাম দেওয়া আছে।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...pantParts.map(
          (part) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${part.bn} (${part.en})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(part.what, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    'কোথায়: ${part.where}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  Text(
                    'প্যাটার্নের টুকরো: ${part.piece}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const InfoBox(
          title: 'মনে রাখুন',
          body:
              'প্যান্টের সব ধারে ০.৫" সিম অ্যালাউয়েন্স (Seam Allowance) '
              'রাখুন, হেমে ১.৫" রাখুন। কাটার আগে প্রতিটি অংশে গ্রেইনলাইন '
              '(Grainline) আর নচ (Notch) চিহ্ন দিন।',
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_5', questions: level5Quiz),
        const CompleteButton(levelId: 'level_5'),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'diagrams.dart';
import 'draft_calculators.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ৪ — হাতা ও শার্ট (Sleeve & Shirt)
class Level4Page extends StatelessWidget {
  const Level4Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_4'),
        const Text(
          'লেভেল ৪ — হাতা ও শার্ট',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'বডিস ব্লক থেকে হাতা আর পুরো শার্টের প্যাটার্ন — সব মিলিয়ে একটা পোশাক।',
          style: TextStyle(fontSize: 15),
        ),
        const SectionHeading('হাতার ড্রাফট (Sleeve Draft)'),
        const Text(
          'আর্মহোলের পরিধি আর হাতার দৈর্ঘ্য দিলেই হাতার মাপ বের হয়ে যাবে। '
          'হাতার ক্যাপের বাঁকা অংশটা বডিসের আর্মহোলের সঙ্গে মেলাতে হয়।',
          style: TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 12),
        const SleeveCalculatorSection(),
        const SectionHeading('শার্টের ড্রাফট — ধাপে ধাপে'),
        for (final step in level4ShirtSteps)
          LessonSectionView(heading: step.heading, body: step.body),
        const SectionHeading('শার্টের অংশগুলো (Pieces)'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final piece in level4Pieces)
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
        const SectionHeading('শার্টের অংশের নাম — কোনটা কী, কোথায়'),
        const ShirtPartsDiagram(),
        const SizedBox(height: 8),
        const Text(
          'ছবিতে নম্বর দেখে নিচের তালিকা মিলিয়ে নিন — প্রতিটি অংশের নাম, '
          'কী, কোথায় থাকে, আর প্যাটার্নের টুকরোর নাম দেওয়া আছে।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...shirtParts.map(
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
              'শার্টের সব ধারে ০.৫" (১.২৫ সেমি) সিম অ্যালাউয়েন্স (Seam Allowance) '
              'রাখুন। কাটার আগে প্রতিটি অংশে গ্রেইনলাইন (Grainline) আর নচ (Notch) '
              'চিহ্ন দিন।',
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_4', questions: level4Quiz),
        const CompleteButton(levelId: 'level_4'),
      ],
    );
  }
}

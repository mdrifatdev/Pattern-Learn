import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'draft_calculators.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ৬ — কুর্তা / পাঞ্জাবি ও জ্যাকেট
class Level6Page extends StatelessWidget {
  const Level6Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_6'),
        const Text(
          'লেভেল ৬ — কুর্তা / পাঞ্জাবি ও জ্যাকেট',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'বডিস ব্লক থেকেই কুর্তা আর জ্যাকেট — শুধু ইজ়, গলা আর দৈর্ঘ্য '
          'বদলে যায়।',
          style: TextStyle(fontSize: 15),
        ),
        const SectionHeading('কুর্তা / পাঞ্জাবি (Kurta)'),
        for (final step in level6KurtaSteps)
          LessonSectionView(heading: step.heading, body: step.body),
        const SectionHeading('কুর্তার মাপ দিন'),
        const KurtaCalculatorSection(),
        const SectionHeading('কুর্তার অংশগুলো (Pieces)'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final piece in level6KurtaPieces)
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
        const SectionHeading('জ্যাকেট (Jacket)'),
        for (final step in level6JacketSteps)
          LessonSectionView(heading: step.heading, body: step.body),
        const SectionHeading('জ্যাকেটের মাপ দিন'),
        const JacketCalculatorSection(),
        const SectionHeading('জ্যাকেটের অংশগুলো (Pieces)'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final piece in level6JacketPieces)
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
        const SizedBox(height: 12),
        const InfoBox(
          title: 'মনে রাখুন',
          body:
              'কুর্তায় সিম অ্যালাউয়েন্স (Seam Allowance) ০.৫", পাশের চেরায় '
              '১" রাখুন। জ্যাকেটে লাইনিং (Lining) থাকলে বাইরের প্যাটার্নের '
              'চেয়ে লাইনিংয়ের সিম অ্যালাউয়েন্স ০.৭৫" রাখুন।',
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_6', questions: level6Quiz),
        const CompleteButton(levelId: 'level_6'),
      ],
    );
  }
}

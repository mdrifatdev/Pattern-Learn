import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'draft_calculators.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক
class Level9Page extends StatelessWidget {
  const Level9Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_9'),
        const Text(
          'লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'শার্ট আর প্যান্টের পর এবার স্কার্ট আর ড্রেস — আর শিশুদের পোশাকের '
          'বিশেষ নিয়ম। স্কার্টের ড্রাফট বডিসের মতোই কোয়ার্টার পদ্ধতিতে হয়।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level9Sections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('মাপ দিন — স্কার্ট ড্রাফট'),
        const SkirtCalculatorSection(),
        const SectionHeading('স্কার্টের অংশগুলো (Pieces)'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final piece in level9Pieces)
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
              'স্কার্টের সব ধারে ০.৫" সিম অ্যালাউয়েন্স রাখুন, হেমে ১.৫" রাখুন। '
              'জিপ বসানোর জায়গায় পেছনের প্যানেলে ১" বাড়তি রাখুন। শিশুদের '
              'পোশাকে গলায় ফিতা রাখবেন না।',
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_9', questions: level9Quiz),
        const CompleteButton(levelId: 'level_9'),
      ],
    );
  }
}

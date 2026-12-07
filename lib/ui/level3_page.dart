import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'draft_calculators.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ৩ — Basic Bodice Block (মূল ইন্টারঅ্যাক্টিভ লেসন)
class Level3Page extends StatelessWidget {
  const Level3Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_3'),
        const Text(
          'লেভেল ৩ — Basic Bodice Block',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'মাপ থেকে প্রথম বডিস ব্লকের ড্রাফট। মাপ বদলালে ছবি আর ধাপগুলো '
          'সঙ্গে সঙ্গে বদলে যাবে।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level3Sections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('মাপ দিন'),
        const Text(
          'লেভেল ২-এ মাপ সংরক্ষণ করে থাকলে সেগুলো এখানে আগেই ভরা থাকবে।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        const BodiceCalculatorSection(
          showPainter: true,
          showSteps: true,
          showShare: true,
          showEaseBox: true,
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_3', questions: level3Quiz),
        const CompleteButton(levelId: 'level_3'),
      ],
    );
  }
}

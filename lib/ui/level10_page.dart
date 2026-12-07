import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'diagrams.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ১০ — গার্মেন্টস CAD
class Level10Page extends StatelessWidget {
  const Level10Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_10'),
        const Text(
          'লেভেল ১০ — গার্মেন্টস CAD',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'হাতে প্যাটার্ন আঁকা শিখে গেছেন — এবার কম্পিউটারে প্যাটার্ন। '
          'ফ্যাক্টরির CAD রুমে এভাবেই কাজ হয়: বায়ার স্পেক পড়া, ডিজিটাল '
          'প্যাটার্ন, গ্রেডিং, মার্কার, কাটিং।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level10Sections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('CAD সফটওয়্যারগুলো'),
        for (final section in level10Software)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('CAD-এর কাজের ধাপ'),
        const CadWorkflowDiagram(),
        const SizedBox(height: 8),
        for (final section in level10Workflow)
          LessonSectionView(heading: section.heading, body: section.body),
        const SizedBox(height: 12),
        const InfoBox(
          title: 'চাকরির জন্য টিপস',
          body:
              'CAD-এর চাকরিতে প্রথমে Gerber AccuMark জানতে চাওয়া হয় — '
              'এটা শিখলে বাংলাদেশের বড় ফ্যাক্টরিতে কাজের সুযোগ বেশি। হাতের '
              'প্যাটার্নের নিয়ম (ডার্ট, গ্রেডিং, মার্কার) ভালো করে জানা থাকলে '
              'CAD শেখা অনেক সহজ হয় — কারণ নিয়ম একই, শুধু মাধ্যম বদলায়।',
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_10', questions: level10Quiz),
        const CompleteButton(levelId: 'level_10'),
      ],
    );
  }
}

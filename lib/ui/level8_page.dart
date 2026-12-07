import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'diagrams.dart';
import 'draft_calculators.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং
class Level8Page extends StatelessWidget {
  const Level8Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_8'),
        const Text(
          'লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'বেসিক ব্লক শেখা হয়ে গেছে — এবার সেই ব্লক থেকে ডিজাইন বানানো। '
          'ডার্ট সরানো, প্রিন্সেস সিম, কলার আর হাতার ভ্যারিয়েশন, প্লিট, '
          'সঙ্কোচন আর মার্কার — এগুলো জানলেই ডিজাইনার হওয়ার পথে এক ধাপ এগিয়ে '
          'যাবেন।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level8Sections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('ডার্ট সরানো — আগে আর পরে'),
        const DartTransferDiagram(),
        const SizedBox(height: 8),
        const Text(
          'বামে কোমরে ডার্ট, ডানে সেই ডার্ট পাশের সেলাইয়ে সরানো — দুটোতেই '
          'মোট চাপ ৫"। ডার্ট সরালে আকৃতি বদলায়, মোট চাপ বদলায় না।',
          style: TextStyle(fontSize: 14),
        ),
        const SectionHeading('প্রিন্সেস সিম — বুকের পয়েন্ট দিয়ে বাঁকা সেলাই'),
        const PrincessSeamDiagram(),
        const SizedBox(height: 8),
        const Text(
          'ছবিতে নীল রেখাটাই প্রিন্সেস সিম — ১ কাঁধ, ২ বুকের পয়েন্ট, '
          '৩ কোমর। ডার্টের চাপ এই সিমের বাঁকে চলে যায়।',
          style: TextStyle(fontSize: 14),
        ),
        const SectionHeading('প্লিট — ভাঁজের ভেতরে কাপড়'),
        const PleatDiagram(),
        const SizedBox(height: 8),
        const Text(
          'প্রতিটি প্লিটে ১ ভাগ দেখা যায়, ২ ভাগ লুকানো থাকে — তাই কাপড় '
          'লাগে ৩ গুণ।',
          style: TextStyle(fontSize: 14),
        ),
        for (final section in level8Variations)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কলার ও হাতার ভ্যারিয়েশন ক্যালকুলেটর'),
        const VariationCalculatorSection(),
        const SectionHeading('প্লিট ও গ্যাদার ক্যালকুলেটর'),
        const PleatCalculatorSection(),
        const SectionHeading('সঙ্কোচন ক্যালকুলেটর'),
        const ShrinkageCalculatorSection(),
        const SectionHeading('মার্কার এফিশিয়েন্সি ক্যালকুলেটর'),
        const MarkerCalculatorSection(),
        const SectionHeading('অ্যাডভান্সড গ্রেডিং — পয়েন্টের টেবিল'),
        const Text(
          'বেস সাইজ M থেকে প্রতি সাইজে প্রতিটি পয়েন্ট কত বাড়ে — গ্রেড রুল '
          'টেবিল। গলার প্রস্থ +০.১২৫", কাঁধ +০.২৫", আর্মহোলের গভীরতা +০.২৫", '
          'পেছনের দৈর্ঘ্য +০.৫"।',
          style: TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 12),
        const AdvancedGradingSection(),
        const SizedBox(height: 12),
        const InfoBox(
          title: 'মনে রাখুন',
          body:
              'ডার্ট সরানোর সময় মোট চাপটা ঠিক রাখুন — চাপ বদলে গেলে ফিটিং '
              'বদলে যাবে। নতুন ডিজাইন করার আগে বেসিক ব্লকটা ঠিক আছে কি না, '
              'আগে যাচাই করে নিন।',
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_8', questions: level8Quiz),
        const CompleteButton(levelId: 'level_8'),
      ],
    );
  }
}

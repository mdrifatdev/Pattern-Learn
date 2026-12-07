import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ১১ — CAD প্র্যাকটিকাল
class Level11Page extends StatelessWidget {
  const Level11Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_11'),
        const Text(
          'লেভেল ১১ — CAD প্র্যাকটিকাল',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'CAD কী, তা জানা হয়ে গেছে — এবার সত্যিকারের কাজ। প্রতিটি '
          'সফটওয়্যারের ধাপ, CAD-এ বডিস আঁকা, গ্রেড রুল টেবিল, মার্কারে '
          'কাপড় বাঁচানো, বায়ার স্পেক পড়া, স্যাম্পল অ্যাপ্রুভাল আর DXF '
          'চেকলিস্ট — চাকরির মতো করে, ধাপে ধাপে।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level11Intro)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('সফটওয়্যার হাঁটা-চলা — Gerber, Lectra, Optitex, Tukatech'),
        for (final section in level11Software)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কুইজ — সফটওয়্যার'),
        const QuizWidget(lessonId: 'level_11_software', questions: level11QuizSoftware),
        const SectionHeading('CAD-এ বডিস ব্লক আঁকা'),
        for (final section in level11CadBodice)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কুইজ — CAD বডিস'),
        const QuizWidget(lessonId: 'level_11_bodice', questions: level11QuizBodice),
        const SectionHeading('গ্রেড রুল টেবিল'),
        for (final section in level11Grading)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কুইজ — গ্রেডিং'),
        const QuizWidget(lessonId: 'level_11_grading', questions: level11QuizGrading),
        const SectionHeading('মার্কার এফিশিয়েন্সি'),
        for (final section in level11Marker)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কুইজ — মার্কার'),
        const QuizWidget(lessonId: 'level_11_marker', questions: level11QuizMarker),
        const SectionHeading('বায়ার স্পেক পড়া'),
        for (final section in level11BuyerSpec)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('স্যাম্পল অ্যাপ্রুভাল'),
        for (final section in level11SampleApproval)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কুইজ — স্পেক ও স্যাম্পল'),
        const QuizWidget(lessonId: 'level_11_spec', questions: level11QuizSpec),
        const SectionHeading('DXF চেকলিস্ট'),
        for (final section in level11Dxf)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('সাধারণ CAD ভুল আর সমাধান'),
        for (final section in level11Mistakes)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কুইজ — DXF ও স্যাম্পল অ্যাপ্রুভাল'),
        const QuizWidget(lessonId: 'level_11_dxf', questions: level11QuizDxf),
        const SizedBox(height: 12),
        const InfoBox(
          title: 'চাকরির জন্য টিপস',
          body:
              'CAD-এর চাকরিতে প্রথমে Gerber AccuMark জানতে চাওয়া হয়, আর '
              'সঙ্গে গ্রেড রুল টেবিল, মার্কার এফিশিয়েন্সি আর বায়ার স্পেক '
              'পড়া জানতে হয়। ইন্টারভিউতে প্রায়ই জিজ্ঞেস করা হয়: "বুক '
              '৩৮-এর বডিসের বুকের পাশের পয়েন্ট L-এ কোথায় যাবে?" — উত্তর: '
              '(২২, ১১.৭৫)। এই লেভেলের সংখ্যাগুলো মনে রাখলে ইন্টারভিউতে '
              'এই প্রশ্নগুলোর উত্তর দিতে পারবেন।',
        ),
        const CompleteButton(levelId: 'level_11'),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'beginner_widgets.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ৭ — ফিটিং ও সাধারণ ভুল
class Level7Page extends StatelessWidget {
  const Level7Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_7'),
        const Text(
          'লেভেল ৭ — ফিটিং ও সাধারণ ভুল',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'প্যাটার্ন ঠিক হলেও ফিটিং ভুল হতে পারে। নিচের ৮টি সাধারণ সমস্যার '
          'কারণ আর সমাধান শিখে নিন — এগুলো জানা থাকলে নিজের ভুল নিজেই '
          'ধরতে পারবেন।',
          style: TextStyle(fontSize: 15),
        ),
        const SectionHeading('সাধারণ সমস্যা ও সমাধান'),
        ...level7Fitting.map(
          (item) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.problem,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'কেন হয়: ${item.cause}',
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ঠিক করবেন যেভাবে: ${item.fix}',
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const InfoBox(
          title: 'সোনার নিয়ম',
          body:
              'কোনো সমস্যা হলে একসঙ্গে অনেক কিছু বদলাবেন না — একটা জিনিস '
              'বদলে আবার পরে দেখুন। একবারে একটা বদলালে কোন বদলে কী হলো, তা '
              'বোঝা যায়।',
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_7', questions: level7Quiz),
        const CompleteButton(levelId: 'level_7'),
      ],
    );
  }
}

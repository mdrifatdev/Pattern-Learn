import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// লেভেল ১ — প্যাটার্ন কী? (Basics)
class Level1Page extends StatelessWidget {
  const Level1Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'লেভেল ১ — প্যাটার্ন কী?',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'শুরু থেকে: প্যাটার্ন কাকে বলে, কী কী টুল লাগে, আর কোন শব্দগুলো '
          'আগে শিখে নিতে হবে।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level1Sections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('যেসব টুল লাগবে'),
        ...level1Tools.map(
          (tool) => Card(
            child: ListTile(
              leading: const Icon(Icons.build_outlined),
              title: Text(tool.name),
              subtitle: Text(tool.use),
            ),
          ),
        ),
        const SectionHeading('শব্দকোষ — মনে রাখার শব্দগুলো'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(1.1),
                1: FlexColumnWidth(1.1),
                2: FlexColumnWidth(2.2),
              },
              border: TableBorder.all(color: Colors.grey),
              children: [
                const TableRow(
                  decoration: BoxDecoration(color: Color(0xFFE3EBFB)),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'বাংলা',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'ইংরেজি',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        'অর্থ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                for (final term in level1Glossary)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(term.bn),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(term.en),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(term.meaning),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_1', questions: level1Quiz),
        const CompleteButton(levelId: 'level_1'),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../data/lessons.dart';
import 'glossary_page.dart';
import 'beginner_widgets.dart';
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
        const BeginnerSection(levelId: 'level_1'),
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
        const SectionHeading('সিম (Seam) — কাকে বলে, কেন হয়'),
        for (final section in level1SeamSections)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('সিমের প্রকারভেদ'),
        ...level1SeamTypes.map(
          (seam) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seam.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(seam.when, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    'সুবিধা: ${seam.advantage}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'কোথায় ব্যবহার হয়: ${seam.usedIn}',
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
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const GlossaryPage(),
                ),
              );
            },
            icon: const Icon(Icons.book_outlined),
            label: const Text('সব শব্দের অর্থ দেখি (শব্দকোষ)'),
          ),
        ),
        const SectionHeading('কুইজ — নিজেকে যাচাই করি'),
        const QuizWidget(lessonId: 'level_1', questions: level1Quiz),
        const CompleteButton(levelId: 'level_1'),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../data/factory_english.dart';
import '../theme.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// ফ্যাক্টরি ইংরেজি (Factory English) — v1.7.0।
///
/// CAD/প্যাটার্নের কাজের ইংরেজি: বলার লাইন (ইংরেজি + বাংলা মানে
/// + কখন বলবেন) আর ইমেইল লেখার টেমপ্লেট। শেষে কুইজ।
class FactoryEnglishPage extends StatelessWidget {
  const FactoryEnglishPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ফ্যাক্টরি ইংরেজি (Factory English)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'ফ্যাক্টরির ইংরেজি সহজ আর ছোট বাক্যের হয় — কঠিন শব্দের '
            'দরকার নেই, পরিষ্কার করে বলাটাই আসল। নিচের লাইনগুলো '
            'মুখস্থ না করে বুঝে বলুন; সংখ্যা আর নাম বদলে নিজের মতো '
            'করে নিন।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          for (final group in spokenGroups) ...[
            SectionHeading(group.title),
            for (final line in group.lines)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.english,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.cobalt,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        line.bangla,
                        style: const TextStyle(fontSize: 15, height: 1.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'কখন বলবেন: ${line.when}',
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          const SectionHeading('ইমেইল লেখার টেমপ্লেট (Email Templates)'),
          const Text(
            'ফাঁকা জায়গাগুলো [...] দিয়ে দেখানো — নিজের স্টাইল নম্বর, '
            'সাইজ আর নাম বসিয়ে পাঠান।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 12),
          for (final template in emailTemplates)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(
                  template.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(template.when),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subject: ${template.subject}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SelectableText(
                          template.body,
                          style: const TextStyle(fontSize: 15, height: 1.6),
                        ),
                        const SizedBox(height: 12),
                        InfoBox(title: 'বাংলা ব্যাখ্যা', body: template.note),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SectionHeading('কুইজ — নিজেকে যাচাই করুন'),
          const QuizWidget(
            lessonId: 'factory_english',
            questions: factoryEnglishQuiz,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

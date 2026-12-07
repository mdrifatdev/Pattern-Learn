import 'package:flutter/material.dart';

import '../data/final_exam.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// ফাইনাল রিভিশন পরীক্ষা — v1.3.0।
///
/// ১০টি লেভেলের প্রতিটি থেকে ২টি করে — মোট ২০টি MCQ।
/// সেরা স্কোর 'final_exam' আইডিতে সংরক্ষিত হয় (QuizWidget-এর মতো)।
class FinalExamPage extends StatelessWidget {
  const FinalExamPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ফাইনাল রিভিশন পরীক্ষা')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            'ফাইনাল রিভিশন পরীক্ষা — সব ১০টি লেভেল',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(
            '১০টি লেভেলের প্রতিটি থেকে ২টি করে — মোট ২০টি প্রশ্ন। '
            'সবগুলো সঠিক করতে পারলে বুঝবেন পুরো প্যাটার্ন মেকিংয়ের ভিত্তি '
            'আপনার আয়ত্তে এসেছে। সেরা স্কোর সংরক্ষিত হয়।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          SizedBox(height: 12),
          InfoBox(
            title: 'পরীক্ষার আগে',
            body:
                'প্রতিটি লেভেলের বিগিনার-ব্যাখ্যা (উপমা, কেন, উদাহরণ, সাধারণ ভুল) '
                'আবার পড়ে নিন। প্রশ্নগুলো সেই ব্যাখ্যা থেকেই এসেছে।',
          ),
          SizedBox(height: 12),
          SectionHeading('পরীক্ষা — ২০টি প্রশ্ন'),
          QuizWidget(lessonId: 'final_exam', questions: finalExamQuestions),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'level1_page.dart';
import 'level2_page.dart';
import 'level3_page.dart';
import 'level4_page.dart';

/// লেসন পাতা — লেভেল আইডি অনুযায়ী সঠিক লেভেলের পাতা খোলে।
///
/// আইডিগুলো ProgressStore.levelIds-এর সঙ্গে মিলিয়ে রাখা হয়েছে:
/// 'level_1', 'level_2', 'level_3', 'level_4'।
class LessonPage extends StatelessWidget {
  /// লেভেলের আইডি, যেমন 'level_1'।
  final String levelId;

  /// লেভেলের শিরোনাম, অ্যাপ বারে দেখায়।
  final String levelTitle;

  const LessonPage({
    super.key,
    required this.levelId,
    required this.levelTitle,
  });

  @override
  Widget build(BuildContext context) {
    final Widget body;
    switch (levelId) {
      case 'level_1':
        body = const Level1Page();
      case 'level_2':
        body = const Level2Page();
      case 'level_3':
        body = const Level3Page();
      case 'level_4':
        body = const Level4Page();
      default:
        body = const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'এই লেভেলটি পাওয়া যায়নি।',
              textAlign: TextAlign.center,
            ),
          ),
        );
    }
    return Scaffold(
      appBar: AppBar(title: Text(levelTitle)),
      body: body,
    );
  }
}

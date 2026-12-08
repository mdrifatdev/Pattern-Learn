import 'package:flutter/material.dart';

import 'glossary_page.dart';
import 'level1_page.dart';
import 'level10_page.dart';
import 'level11_page.dart';
import 'level12_page.dart';
import 'level2_page.dart';
import 'level3_page.dart';
import 'level4_page.dart';
import 'level5_page.dart';
import 'level6_page.dart';
import 'level7_page.dart';
import 'level8_page.dart';
import 'level9_page.dart';

/// লেসন পাতা — লেভেল আইডি অনুযায়ী সঠিক লেভেলের পাতা খোলে।
///
/// আইডিগুলো ProgressStore.levelIds-এর সঙ্গে মিলিয়ে রাখা হয়েছে:
/// 'level_1' থেকে 'level_12'।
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
      case 'level_5':
        body = const Level5Page();
      case 'level_6':
        body = const Level6Page();
      case 'level_7':
        body = const Level7Page();
      case 'level_8':
        body = const Level8Page();
      case 'level_9':
        body = const Level9Page();
      case 'level_10':
        body = const Level10Page();
      case 'level_11':
        body = const Level11Page();
      case 'level_12':
        body = const Level12Page();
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
      appBar: AppBar(
        title: Text(levelTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.book_outlined),
            tooltip: 'শব্দকোষ',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const GlossaryPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: body,
    );
  }
}

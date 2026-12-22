import 'package:shared_preferences/shared_preferences.dart';

/// শেখার অগ্রগতি (Progress) সংরক্ষণ — SharedPreferences-এর ওপর।
///
/// সব কী "pl_" দিয়ে শুরু হয়, যাতে অন্য ডেটার সঙ্গে না মেশে।
/// সম্পূর্ণ অফলাইন — কোনো নেটওয়ার্ক কল নেই।
class ProgressStore {
  static const String _lessonPrefix = 'pl_lesson_complete_';
  static const String _quizPrefix = 'pl_quiz_best_';

  /// এই অ্যাপের ১২টি লেভেলের আইডি।
  static const List<String> levelIds = [
    'level_1',
    'level_2',
    'level_3',
    'level_4',
    'level_5',
    'level_6',
    'level_7',
    'level_8',
    'level_9',
    'level_10',
    'level_11',
    'level_12',
  ];

  /// প্রজেক্টের ধাপের চেকলিস্টের কী-র উপসর্গ —
  /// 'pl_project_{id}_stage_{i}'। ProjectsPage-ও এটাই ব্যবহার করে।
  static const String projectStageKeyPrefix = 'pl_project_';

  /// নিজে বানাও (DIY) গাইডের ধাপের চেকলিস্টের কী-র উপসর্গ —
  /// 'pl_diy_{guideId}_step_{i}'। DiyPage এটাই ব্যবহার করে।
  static const String diyStepKeyPrefix = 'pl_diy_';

  /// একটি লেসন শেষ হয়েছে বলে চিহ্নিত করে।
  Future<void> markLessonComplete(String levelId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_lessonPrefix$levelId', true);
  }

  /// লেসনটি শেষ হয়েছে কি না।
  Future<bool> isLessonComplete(String levelId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_lessonPrefix$levelId') ?? false;
  }

  /// কতগুলো লেভেল শেষ হয়েছে (১২-এর মধ্যে)।
  Future<int> completedCount() async {
    final prefs = await SharedPreferences.getInstance();
    var count = 0;
    for (final id in levelIds) {
      if (prefs.getBool('$_lessonPrefix$id') ?? false) {
        count++;
      }
    }
    return count;
  }

  /// কতগুলো কুইজে অন্তত একবার অংশ নেওয়া হয়েছে — সেরা স্কোর
  /// ০-এর বেশি থাকা কুইজের সংখ্যা (সার্টিফিকেটের জন্য)।
  Future<int> quizAttemptedCount() async {
    final prefs = await SharedPreferences.getInstance();
    var count = 0;
    for (final key in prefs.getKeys()) {
      if (key.startsWith(_quizPrefix)) {
        if ((prefs.getInt(key) ?? 0) > 0) {
          count++;
        }
      }
    }
    return count;
  }

  /// একটি প্রজেক্ট শেষ হয়েছে কি না — সব ধাপে টিক দেওয়া থাকলে।
  ///
  /// ধাপের কী ProjectsPage-এর মতোই: 'pl_project_{id}_stage_{i}'।
  Future<bool> isProjectComplete(String projectId, int stageCount) async {
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < stageCount; i++) {
      if (!(prefs.getBool('$projectStageKeyPrefix${projectId}_stage_$i') ??
          false)) {
        return false;
      }
    }
    return true;
  }

  /// একটি নিজে বানাও (DIY) গাইড শেষ হয়েছে কি না — সব ধাপে টিক
  /// দেওয়া থাকলে।
  ///
  /// ধাপের কী DiyPage-এর মতোই: 'pl_diy_{guideId}_step_{i}'।
  Future<bool> isDiyComplete(String guideId, int stepCount) async {
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < stepCount; i++) {
      if (!(prefs.getBool('$diyStepKeyPrefix${guideId}_step_$i') ?? false)) {
        return false;
      }
    }
    return true;
  }

  /// একটি লেসনের কুইজে সেরা স্কোর (ডিফল্ট ০)।
  Future<int> quizBestScore(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_quizPrefix$lessonId') ?? 0;
  }

  /// কুইজের স্কোর সংরক্ষণ করে — আগের সেরা স্কোরের চেয়ে বেশি হলেই আপডেট হয়।
  Future<void> saveQuizScore(String lessonId, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final best = prefs.getInt('$_quizPrefix$lessonId') ?? 0;
    if (score > best) {
      await prefs.setInt('$_quizPrefix$lessonId', score);
    }
  }

  // --- প্র্যাকটিস ড্রিল (v1.7.0) ---

  /// ড্রিলের সেরা স্কোরের কী-র উপসর্গ — 'pl_drill_best_{category}'।
  static const String _drillBestPrefix = 'pl_drill_best_';

  /// ড্রিলের সেরা ধারাবাহিক সঠিক উত্তরের (Streak) কী-র উপসর্গ।
  static const String _drillStreakPrefix = 'pl_drill_streak_';

  /// একটি ড্রিল বিভাগে সেরা স্কোর (ডিফল্ট ০)।
  Future<int> drillBestScore(String category) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_drillBestPrefix$category') ?? 0;
  }

  /// একটি ড্রিল বিভাগে সেরা ধারাবাহিক সঠিক উত্তর (ডিফল্ট ০)।
  Future<int> drillBestStreak(String category) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_drillStreakPrefix$category') ?? 0;
  }

  /// ড্রিলের ফল সংরক্ষণ করে — সেরা স্কোর/ধারাবাহিকতা বাড়লেই আপডেট হয়।
  Future<void> saveDrillResult(String category, int score, int streak) async {
    final prefs = await SharedPreferences.getInstance();
    final bestScore = prefs.getInt('$_drillBestPrefix$category') ?? 0;
    if (score > bestScore) {
      await prefs.setInt('$_drillBestPrefix$category', score);
    }
    final bestStreak = prefs.getInt('$_drillStreakPrefix$category') ?? 0;
    if (streak > bestStreak) {
      await prefs.setInt('$_drillStreakPrefix$category', streak);
    }
  }

  // --- ফ্ল্যাশকার্ড (v1.7.0) ---

  /// "জানি" চিহ্নিত ফ্ল্যাশকার্ডের কী — কার্ডের পরিচয়ের তালিকা।
  static const String _flashcardKnownKey = 'pl_flashcard_known';

  /// "জানি" চিহ্নিত কার্ডগুলোর পরিচয়ের সেট।
  Future<Set<String>> flashcardKnownKeys() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_flashcardKnownKey) ?? const []).toSet();
  }

  /// একটি কার্ড "জানি" (true) বা "জানি না" (false) হিসেবে চিহ্নিত করে।
  Future<void> setFlashcardKnown(String cardKey, bool known) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = (prefs.getStringList(_flashcardKnownKey) ?? const []).toSet();
    if (known) {
      keys.add(cardKey);
    } else {
      keys.remove(cardKey);
    }
    await prefs.setStringList(_flashcardKnownKey, keys.toList());
  }

  // --- হাতে-কলমে শেখা (v1.8.0) ---

  /// হাতে-কলমে মোডের সেরা স্কোরের কী-র উপসর্গ —
  /// 'pl_handson_best_{modeId}' (যেমন draw_bodice, mistake,
  /// order_cad_workflow)।
  static const String _handsOnBestPrefix = 'pl_handson_best_';

  /// একটি হাতে-কলমে মোডে সেরা স্কোর (ডিফল্ট ০)।
  Future<int> handsOnBestScore(String modeId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_handsOnBestPrefix$modeId') ?? 0;
  }

  /// হাতে-কলমে মোডের স্কোর সংরক্ষণ করে — আগের সেরা স্কোরের
  /// চেয়ে বেশি হলেই আপডেট হয়।
  Future<void> saveHandsOnScore(String modeId, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final best = prefs.getInt('$_handsOnBestPrefix$modeId') ?? 0;
    if (score > best) {
      await prefs.setInt('$_handsOnBestPrefix$modeId', score);
    }
  }

  /// সব অগ্রগতি মুছে ফেলে।
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('pl_')).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}

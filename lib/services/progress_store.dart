import 'package:shared_preferences/shared_preferences.dart';

/// শেখার অগ্রগতি (Progress) সংরক্ষণ — SharedPreferences-এর ওপর।
///
/// সব কী "pl_" দিয়ে শুরু হয়, যাতে অন্য ডেটার সঙ্গে না মেশে।
/// সম্পূর্ণ অফলাইন — কোনো নেটওয়ার্ক কল নেই।
class ProgressStore {
  static const String _lessonPrefix = 'pl_lesson_complete_';
  static const String _quizPrefix = 'pl_quiz_best_';

  /// এই অ্যাপের ১১টি লেভেলের আইডি।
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
  ];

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

  /// কতগুলো লেভেল শেষ হয়েছে (১১-এর মধ্যে)।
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

  /// সব অগ্রগতি মুছে ফেলে।
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('pl_')).toList();
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}

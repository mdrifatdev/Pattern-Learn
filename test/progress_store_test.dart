import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProgressStore', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('লেসন শেষ চিহ্নিত করা ও যাচাই করা', () async {
      final store = ProgressStore();
      expect(await store.isLessonComplete('level_1'), isFalse);
      await store.markLessonComplete('level_1');
      expect(await store.isLessonComplete('level_1'), isTrue);
      expect(await store.isLessonComplete('level_2'), isFalse);
    });

    test('completedCount শেষ হওয়া লেভেল গোনে', () async {
      final store = ProgressStore();
      expect(await store.completedCount(), 0);
      await store.markLessonComplete('level_1');
      await store.markLessonComplete('level_3');
      expect(await store.completedCount(), 2);
    });

    test('কুইজের সেরা স্কোর — ডিফল্ট ০, কম স্কোর আগের সেরাকে হারাতে পারে না',
        () async {
      final store = ProgressStore();
      expect(await store.quizBestScore('lesson_1'), 0);
      await store.saveQuizScore('lesson_1', 7);
      expect(await store.quizBestScore('lesson_1'), 7);
      await store.saveQuizScore('lesson_1', 4);
      expect(await store.quizBestScore('lesson_1'), 7);
      await store.saveQuizScore('lesson_1', 9);
      expect(await store.quizBestScore('lesson_1'), 9);
    });

    test('clearAll সব অগ্রগতি মুছে ফেলে', () async {
      final store = ProgressStore();
      await store.markLessonComplete('level_1');
      await store.saveQuizScore('lesson_1', 8);
      await store.clearAll();
      expect(await store.isLessonComplete('level_1'), isFalse);
      expect(await store.completedCount(), 0);
      expect(await store.quizBestScore('lesson_1'), 0);
    });
  });
}

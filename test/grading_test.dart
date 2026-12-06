import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/grading.dart';

void main() {
  group('gradeFromBase', () {
    test('M বেস মাপ অপরিবর্তিত ফেরত দেয়', () {
      final graded = gradeFromBase(baseSizeM, 'M');
      expect(graded.chest, 38);
      expect(graded.waist, 30);
      expect(graded.hip, 40);
      expect(graded.backLength, 16);
    });

    test('S: −২/−২/−২/−০.৫', () {
      final graded = gradeFromBase(baseSizeM, 'S');
      expect(graded.chest, 36);
      expect(graded.waist, 28);
      expect(graded.hip, 38);
      expect(graded.backLength, 15.5);
    });

    test('L: +২/+২/+২/+০.৫', () {
      final graded = gradeFromBase(baseSizeM, 'L');
      expect(graded.chest, 40);
      expect(graded.waist, 32);
      expect(graded.hip, 42);
      expect(graded.backLength, 16.5);
    });

    test('XL: +৪/+৪/+৪/+১.০', () {
      final graded = gradeFromBase(baseSizeM, 'XL');
      expect(graded.chest, 42);
      expect(graded.waist, 34);
      expect(graded.hip, 44);
      expect(graded.backLength, 17.0);
    });

    test('XXL: +৬/+৬/+৬/+১.৫', () {
      final graded = gradeFromBase(baseSizeM, 'XXL');
      expect(graded.chest, 44);
      expect(graded.waist, 36);
      expect(graded.hip, 46);
      expect(graded.backLength, 17.5);
    });

    test('ছোট হাতের সাইজও চলে (l → L)', () {
      final graded = gradeFromBase(baseSizeM, 'l');
      expect(graded.chest, 40);
    });

    test('অজানা সাইজে ArgumentError', () {
      expect(() => gradeFromBase(baseSizeM, 'XXXL'), throwsArgumentError);
    });
  });
}

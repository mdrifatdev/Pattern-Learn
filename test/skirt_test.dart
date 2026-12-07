import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/skirt.dart';

void main() {
  group('calculateSkirt — কোমর ৩০, নিতম্ব ৪০, দৈর্ঘ্য ২২', () {
    test('কোয়ার্টার কোমর ৮", কোয়ার্টার নিতম্ব ১১", হেম ১৪"', () {
      final draft = calculateSkirt(
        const SkirtInput(waist: 30, hip: 40, length: 22),
      );
      expect(draft.quarterWaist, 8);
      expect(draft.quarterHip, 11);
      expect(draft.aLineHem, 14);
    });

    test('ডার্ট মোট ৩" — দুটি ডার্টে ১.৫" করে', () {
      final draft = calculateSkirt(
        const SkirtInput(waist: 30, hip: 40, length: 22),
      );
      expect(draft.dartIntake, 3);
      expect(draft.dartEach, 1.5);
      expect(draft.dartEach * 2, draft.dartIntake);
    });

    test('কোমর ২৮, নিতম্ব ৩৬ → কোয়ার্টার ৭.৫" / ১০", হেম ১৩"', () {
      final draft = calculateSkirt(
        const SkirtInput(waist: 28, hip: 36, length: 20),
      );
      expect(draft.quarterWaist, 7.5);
      expect(draft.quarterHip, 10);
      expect(draft.aLineHem, 13);
      expect(draft.dartIntake, 2.5);
      expect(draft.dartEach, 1.25);
    });

    test('নিতম্ব কোমরের চেয়ে ছোট হলে ArgumentError', () {
      expect(
        () => calculateSkirt(const SkirtInput(waist: 40, hip: 30, length: 22)),
        throwsArgumentError,
      );
    });

    test('মাপ ০ বা কম হলে ArgumentError', () {
      expect(
        () => calculateSkirt(const SkirtInput(waist: 0, hip: 40, length: 22)),
        throwsArgumentError,
      );
    });
  });

  group('skirtArea', () {
    test('দৈর্ঘ্য ২২, কোমর ৮, হেম ১৪ → ৪৮৪ বর্গ ইঞ্চি', () {
      expect(skirtArea(22, 8, 14), 484);
    });

    test('মাপ ০ বা কম হলে ArgumentError', () {
      expect(() => skirtArea(0, 8, 14), throwsArgumentError);
    });
  });

  group('dressLength', () {
    test('পেছনের দৈর্ঘ্য ১৬" + স্কার্ট ২২" = ড্রেস ৩৮"', () {
      expect(dressLength(16, 22), 38);
    });

    test('দৈর্ঘ্য ০ বা কম হলে ArgumentError', () {
      expect(() => dressLength(0, 22), throwsArgumentError);
    });
  });

  group('শিশুদের পোশাক', () {
    test('বুক ২৪" → অর্ধ-বুক ১৪.৫" (ইজ় মোট ৫")', () {
      expect(kidsHalfChest(24), 14.5);
    });

    test('শরীরের দৈর্ঘ্য ২০" → প্যাটার্ন ২২"', () {
      expect(kidsPatternLength(20), 22);
    });

    test('বুক ০ বা কম হলে ArgumentError', () {
      expect(() => kidsHalfChest(0), throwsArgumentError);
    });
  });
}

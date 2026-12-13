import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/garments.dart';
import 'package:patternlearn/data/garments.dart';
import 'package:patternlearn/data/glossary.dart';

void main() {
  group('টি-শার্ট ড্রাফট — M সাইজ (বুক ৩৮, গলা ১৫, হাতা ১০)', () {
    final draft = calculateTshirt(chest: 38, neck: 15, sleeveLength: 10);

    test('অর্ধ-বুক ২১" (৩৮ ÷ ২ + ২)', () {
      expect(draft.halfChest, 21);
    });

    test('আর্মহোল গভীরতা ১১.৫" (৩৮ ÷ ৪ + ২)', () {
      expect(draft.armholeDepth, 11.5);
    });

    test('গলার প্রস্থ ২.৫", সামনের গভীরতা ৩.৫", পেছনে ০.৭৫"', () {
      expect(draft.neckWidth, 2.5);
      expect(draft.frontNeckDepth, 3.5);
      expect(draft.backNeckDepth, 0.75);
    });

    test('হাতার প্রস্থ ১০.২" (আর্মহোল পরিধি ১৮.৪ ÷ ২ + ১)', () {
      expect(draft.sleeveWidth, closeTo(10.2, 0.001));
    });

    test('মাপ ০ হলে ArgumentError', () {
      expect(
        () => calculateTshirt(chest: 0, neck: 15, sleeveLength: 10),
        throwsArgumentError,
      );
    });
  });

  group('পোলো শার্ট ড্রাফট — M সাইজ', () {
    final draft = calculatePolo(chest: 38, neck: 15, sleeveLength: 10);

    test('শরীর টি-শার্টের সমান — অর্ধ-বুক ২১"', () {
      expect(draft.body.halfChest, 21);
    });

    test('প্ল্যাকেট ৮", কলার ১৬" (গলা ১৫ + ১)', () {
      expect(draft.placketLength, 8);
      expect(draft.collarLength, 16);
    });
  });

  group('হুডি ড্রাফট — M সাইজ (বুক ৩৮, গলা ১৫, হাতা ২৪)', () {
    final draft = calculateHoodie(chest: 38, neck: 15, sleeveLength: 24);

    test('অর্ধ-বুক ২২" (৩৮ ÷ ২ + ৩ — মোট ইজ় ৬")', () {
      expect(draft.body.halfChest, 22);
    });

    test('হুডের উচ্চতা ১১.৫" (১৫ ÷ ২ + ৪), প্রস্থ ৯" (২.৫ × ২ + ৪)', () {
      expect(draft.hoodHeight, 11.5);
      expect(draft.hoodWidth, 9);
    });

    test('ক্যাঙ্গারু পকেট ১১" × ৭" (অর্ধ-বুক ২২ ÷ ২)', () {
      expect(draft.pocketWidth, 11);
      expect(draft.pocketHeight, 7);
    });
  });

  group('জিন্স ড্রাফট — M সাইজ (কোমর ৩২, নিতম্ব ৪০, ইনসিম ৩০, আউটসিম ৪১)', () {
    final draft = calculateJeans(waist: 32, hip: 40, inseam: 30, outseam: 41);

    test('সামনের রাইজ ১১", পেছনের রাইজ ১৩" (লেভেল ৫)', () {
      expect(draft.trouser.frontRise, 11);
      expect(draft.trouser.backRise, 13);
    });

    test('ফর্ক সামনে ৩.৩৩", পেছনে ৬.৬৭"', () {
      expect(draft.trouser.frontFork, closeTo(3.33, 0.01));
      expect(draft.trouser.backFork, closeTo(6.67, 0.01));
    });

    test('ওয়েস্টব্যান্ড ৩৪" (কোমর ৩২ + ২), ফ্লাই ১০" (রাইজ ১১ − ১)', () {
      expect(draft.waistbandLength, 34);
      expect(draft.flyLength, 10);
    });

    test('পকেটের মাপ — সামনের খোলা ৬", পেছনে ৫.৫" × ৬"', () {
      expect(draft.frontPocketOpening, 6);
      expect(draft.backPocketWidth, 5.5);
      expect(draft.backPocketHeight, 6);
    });
  });

  group('গার্মেন্ট লেসনের ডেটা', () {
    test('৪টি লেসন — টি-শার্ট, পোলো, হুডি, জিন্স', () {
      expect(garmentLessons.length, 4);
      expect(garmentLessons.map((l) => l.id), [
        'garment_tshirt',
        'garment_polo',
        'garment_hoodie',
        'garment_jeans',
      ]);
    });

    test('প্রতিটি লেসনে ধাপ, টুকরো, মাপ আর কুইজ আছে', () {
      for (final lesson in garmentLessons) {
        expect(lesson.steps.length, greaterThanOrEqualTo(4));
        expect(lesson.pieces, isNotEmpty);
        expect(lesson.measurements, isNotEmpty);
        expect(lesson.quiz.length, 4);
        for (final q in lesson.quiz) {
          expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        }
      }
    });

    test('ধাপের শব্দকোষের শব্দগুলো শব্দকোষে আছে', () {
      final bnNames = glossaryEntries.map((e) => e.bn).toSet();
      for (final lesson in garmentLessons) {
        for (final step in lesson.steps) {
          for (final term in step.glossaryTerms) {
            expect(bnNames, contains(term), reason: term);
          }
        }
      }
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/consumption.dart';
import 'package:patternlearn/core/kurta.dart';
import 'package:patternlearn/core/size_charts.dart';

void main() {
  group('calculateKurta', () {
    test('উদাহরণ: বুক ৩৮, কোমর ৩০, নিতম্ব ৪০, দৈর্ঘ্য ৪২, গলা ১৫', () {
      final draft = calculateKurta(
        const KurtaInput(chest: 38, waist: 30, hip: 40, length: 42, neck: 15),
      );
      expect(draft.halfChest, 21.5);
      expect(draft.halfWaist, 16.5);
      expect(draft.halfHip, 22.5);
      expect(draft.neckWidth, 2.5);
      expect(draft.frontNeckDepth, 4.0);
      expect(draft.backNeckDepth, 0.75);
      expect(draft.sideSlit, 10.0);
      expect(draft.placketLength, 8.0);
    });

    test('শূন্য মাপে ArgumentError', () {
      expect(
        () => calculateKurta(
          const KurtaInput(chest: 0, waist: 30, hip: 40, length: 42, neck: 15),
        ),
        throwsArgumentError,
      );
    });
  });

  group('calculateJacket', () {
    test('উদাহরণ: বুক ৩৮, কোমর ৩০, দৈর্ঘ্য ২৮, গলা ১৫', () {
      final draft = calculateJacket(
        const JacketInput(chest: 38, waist: 30, length: 28, neck: 15),
      );
      expect(draft.halfChest, 22.0);
      expect(draft.halfWaist, 17.0);
      expect(draft.neckWidth, 2.5);
      expect(draft.lapelWidth, 3.5);
      expect(draft.shoulderPad, 0.5);
    });

    test('শূন্য মাপে ArgumentError', () {
      expect(
        () => calculateJacket(
          const JacketInput(chest: 38, waist: 0, length: 28, neck: 15),
        ),
        throwsArgumentError,
      );
    });
  });

  group('fabric consumption', () {
    test('শার্ট: দৈর্ঘ্য ২৮, অর্ধ-বুক ২১, হাতা ২৪×১০, কাপড় ৪৪"', () {
      final area = shirtArea(28, 21, 24, 10);
      expect(area, 1756.0);
      final result = calculateConsumption(area, 44);
      expect(result.lengthMetres, closeTo(1.49, 0.01));
      expect(result.lengthYards, closeTo(1.63, 0.01));
    });

    test('প্যান্ট: আউটসিম ৪০, সামনের পা ১৩.১৭, পেছনের পা ১৬.৮৩', () {
      final area = trouserArea(40, 13.17, 16.83);
      expect(area, closeTo(1200, 1));
      final result = calculateConsumption(area, 44);
      expect(result.lengthMetres, closeTo(1.02, 0.01));
    });

    test('কুর্তা: দৈর্ঘ্য ৪২, অর্ধ-বুক ২১.৫, হাতা ২৪×১০', () {
      final area = kurtaArea(42, 21.5, 24, 10);
      expect(area, 2366.0);
      final result = calculateConsumption(area, 44);
      expect(result.lengthMetres, closeTo(2.0, 0.01));
    });

    test('শূন্য ক্ষেত্রফল বা প্রস্থে ArgumentError', () {
      expect(() => calculateConsumption(0, 44), throwsArgumentError);
      expect(() => calculateConsumption(100, 0), throwsArgumentError);
    });
  });

  group('size charts', () {
    test('পুরুষদের চার্ট: M-এর মাপ বেসের সঙ্গে মেলে', () {
      final m = sizeRowFor('men', 'M');
      expect(m.chest, 38);
      expect(m.waist, 30);
      expect(m.hip, 40);
      expect(m.backLength, 16);
    });

    test('মহিলাদের চার্ট: M বুক ৩৬, কোমর ২৮', () {
      final m = sizeRowFor('women', 'M');
      expect(m.chest, 36);
      expect(m.waist, 28);
      expect(m.hip, 38);
    });

    test('শিশুদের চার্ট: ৬ বছর বুক ২৬', () {
      final row = sizeRowFor('kids', '৬ বছর');
      expect(row.chest, 26);
      expect(row.backLength, 11);
    });

    test('গ্রেডিং ধাপ: পুরুষ +২"/+০.৫", শিশু +২"/+১"', () {
      final men = gradingStepFor('men');
      expect(men.chest, 2);
      expect(men.backLength, 0.5);
      final kids = gradingStepFor('kids');
      expect(kids.chest, 2);
      expect(kids.backLength, 1);
    });

    test('অজানা চার্ট বা সাইজে ArgumentError', () {
      expect(() => sizeChartFor('alien'), throwsArgumentError);
      expect(() => sizeRowFor('men', 'XXXL'), throwsArgumentError);
    });
  });
}

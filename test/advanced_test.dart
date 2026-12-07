import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/advanced.dart';

void main() {
  group('waistSuppression ও splitWaistDart', () {
    test('বুক ৩৮, কোমর ৩০ → চাপ ৫"', () {
      expect(waistSuppression(21, 16), 5);
    });

    test('চাপ ৫" → সামনের ডার্ট ২", পেছনের ডার্ট ৩"', () {
      final split = splitWaistDart(5);
      expect(split.frontDart, 2);
      expect(split.backDart, 3);
      expect(split.frontDart + split.backDart, 5);
    });

    test('কোমর বুকের সমান বা বড় হলে ArgumentError', () {
      expect(() => waistSuppression(16, 21), throwsArgumentError);
    });

    test('চাপ ০ বা কম হলে ArgumentError', () {
      expect(() => splitWaistDart(0), throwsArgumentError);
    });
  });

  group('calculateCollar — গলা ১৫"', () {
    test('শার্ট কলার ১৬" × ৩.৫"', () {
      final collar = calculateCollar(15, CollarType.shirt);
      expect(collar.length, 16);
      expect(collar.width, 3.5);
    });

    test('পিটার প্যান কলার ১৬" × ২"', () {
      final collar = calculateCollar(15, CollarType.peterPan);
      expect(collar.length, 16);
      expect(collar.width, 2);
    });

    test('স্ট্যান্ড কলার ১৫.৫" × ১.৫"', () {
      final collar = calculateCollar(15, CollarType.stand);
      expect(collar.length, 15.5);
      expect(collar.width, 1.5);
    });

    test('শাল কলার ১৬" × ৩.৫"', () {
      final collar = calculateCollar(15, CollarType.shawl);
      expect(collar.length, 16);
      expect(collar.width, 3.5);
    });

    test('গলা ০ বা কম হলে ArgumentError', () {
      expect(() => calculateCollar(0, CollarType.shirt), throwsArgumentError);
    });
  });

  group('calculateSleeveVariation — আর্মহোল ১৮"', () {
    test('সাধারণ হাতা: ক্যাপ ৪.৫", প্রস্থ ১০", কাফ ৬"', () {
      final sleeve = calculateSleeveVariation(18, SleeveType.basic);
      expect(sleeve.capHeight, 4.5);
      expect(sleeve.sleeveWidth, 10);
      expect(sleeve.cuffWidth, 6);
    });

    test('পাফ হাতা: ক্যাপ ৬", প্রস্থ ১৩"', () {
      final sleeve = calculateSleeveVariation(18, SleeveType.puff);
      expect(sleeve.capHeight, 6);
      expect(sleeve.sleeveWidth, 13);
      expect(sleeve.cuffWidth, 6);
    });

    test('বেল হাতা: কাফ = বাইসেপ × ১.৫ = ১৫"', () {
      final sleeve = calculateSleeveVariation(18, SleeveType.bell);
      expect(sleeve.capHeight, 4.5);
      expect(sleeve.sleeveWidth, 10);
      expect(sleeve.cuffWidth, 15);
    });

    test('রাগলান হাতা: ক্যাপ সাধারণের মতো ৪.৫"', () {
      final sleeve = calculateSleeveVariation(18, SleeveType.raglan);
      expect(sleeve.capHeight, 4.5);
      expect(sleeve.cuffWidth, 6);
    });

    test('আর্মহোল ০ বা কম হলে ArgumentError', () {
      expect(
        () => calculateSleeveVariation(0, SleeveType.basic),
        throwsArgumentError,
      );
    });
  });

  group('yokeDepth', () {
    test('পেছনের দৈর্ঘ্য ১৬" → ইয়োক ৪"', () {
      expect(yokeDepth(16), 4);
    });

    test('পেছনের দৈর্ঘ্য ২০" → ইয়োক ৫"', () {
      expect(yokeDepth(20), 5);
    });

    test('দৈর্ঘ্য ০ বা কম হলে ArgumentError', () {
      expect(() => yokeDepth(0), throwsArgumentError);
    });
  });

  group('pleatFabricNeeded — তৈরি প্রস্থ ২০"', () {
    test('নাইফ প্লিটে ৬০"', () {
      expect(pleatFabricNeeded(20, PleatType.knife), 60);
    });

    test('বক্স প্লিটে ৬০"', () {
      expect(pleatFabricNeeded(20, PleatType.box), 60);
    });

    test('গ্যাদারে ২.৫ গুণে ৫০"', () {
      expect(pleatFabricNeeded(20, PleatType.gather), 50);
    });

    test('গ্যাদারে ২ গুণে ৪০"', () {
      expect(pleatFabricNeeded(20, PleatType.gather, gatherRatio: 2), 40);
    });

    test('গ্যাদারের অনুপাত ১.৫–৩-এর বাইরে হলে ArgumentError', () {
      expect(
        () => pleatFabricNeeded(20, PleatType.gather, gatherRatio: 1),
        throwsArgumentError,
      );
      expect(
        () => pleatFabricNeeded(20, PleatType.gather, gatherRatio: 4),
        throwsArgumentError,
      );
    });
  });

  group('সঙ্কোচন (Shrinkage)', () {
    test('১০০ → ৯৭ সেমি হলে সঙ্কোচন ৩%', () {
      expect(shrinkagePercent(100, 97), 3);
    });

    test('২০০ → ১৯০ সেমি হলে সঙ্কোচন ৫%', () {
      expect(shrinkagePercent(200, 190), 5);
    });

    test('তৈরি ৩০", সঙ্কোচন ৩% → কাটতে হবে ৩০.৯৩"', () {
      // ৩০ ÷ ০.৯৭ = ৩০.৯২৭৮…
      expect(cutLengthWithShrinkage(30, 3), closeTo(30.93, 0.01));
    });

    test('তৈরি ২০", সঙ্কোচন ৫% → কাটতে হবে ২১.০৫"', () {
      // ২০ ÷ ০.৯৫ = ২১.০৫২৬…
      expect(cutLengthWithShrinkage(20, 5), closeTo(21.05, 0.01));
    });

    test('সঙ্কোচন ০% হলে কাটা = তৈরি', () {
      expect(cutLengthWithShrinkage(30, 0), 30);
    });

    test('ধোয়ার পরের দৈর্ঘ্য বড় হলে ArgumentError', () {
      expect(() => shrinkagePercent(100, 101), throwsArgumentError);
    });
  });

  group('মার্কার এফিশিয়েন্সি', () {
    test('টুকরো ১২০০, মার্কার ১৫০০ → ৮০%', () {
      expect(markerEfficiency(1200, 1500), 80);
    });

    test('টুকরো ১২০০, লক্ষ্য ৮০% → মার্কার ১৫০০', () {
      expect(markerAreaForEfficiency(1200, 80), 1500);
    });

    test('টুকরো ৯০০, মার্কার ১০০০ → ৯০%', () {
      expect(markerEfficiency(900, 1000), 90);
    });

    test('প্যাটার্ন মার্কারের চেয়ে বড় হলে ArgumentError', () {
      expect(() => markerEfficiency(1600, 1500), throwsArgumentError);
    });
  });

  group('gradeAdvanced — পয়েন্ট গ্রেডিং', () {
    test('M বেস মাপ অপরিবর্তিত ফেরত দেয়', () {
      final graded = gradeAdvanced(advancedBaseM, 'M');
      expect(graded.neckWidth, 2.5);
      expect(graded.shoulderLength, 5);
      expect(graded.armholeDepth, 11.5);
      expect(graded.backLength, 16);
    });

    test('L (+১ ধাপ): ২.৬২৫ / ৫.২৫ / ১১.৭৫ / ১৬.৫', () {
      final graded = gradeAdvanced(advancedBaseM, 'L');
      expect(graded.neckWidth, 2.625);
      expect(graded.shoulderLength, 5.25);
      expect(graded.armholeDepth, 11.75);
      expect(graded.backLength, 16.5);
    });

    test('XL (+২ ধাপ): ২.৭৫ / ৫.৫ / ১২ / ১৭', () {
      final graded = gradeAdvanced(advancedBaseM, 'XL');
      expect(graded.neckWidth, 2.75);
      expect(graded.shoulderLength, 5.5);
      expect(graded.armholeDepth, 12);
      expect(graded.backLength, 17);
    });

    test('S (−১ ধাপ): ২.৩৭৫ / ৪.৭৫ / ১১.২৫ / ১৫.৫', () {
      final graded = gradeAdvanced(advancedBaseM, 'S');
      expect(graded.neckWidth, 2.375);
      expect(graded.shoulderLength, 4.75);
      expect(graded.armholeDepth, 11.25);
      expect(graded.backLength, 15.5);
    });

    test('XXL (+৩ ধাপ): ২.৮৭৫ / ৫.৭৫ / ১২.২৫ / ১৭.৫', () {
      final graded = gradeAdvanced(advancedBaseM, 'XXL');
      expect(graded.neckWidth, 2.875);
      expect(graded.shoulderLength, 5.75);
      expect(graded.armholeDepth, 12.25);
      expect(graded.backLength, 17.5);
    });

    test('অজানা সাইজে ArgumentError', () {
      expect(() => gradeAdvanced(advancedBaseM, 'XXXL'), throwsArgumentError);
    });
  });
}

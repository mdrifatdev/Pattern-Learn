import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/sleeve.dart';

void main() {
  group('calculateSleeve', () {
    test('আর্মহোল ১৮", হাতা ২৪" → ক্যাপ ৪.৫, প্রস্থ ১০, কাফ ৬', () {
      final draft = calculateSleeve(
        SleeveInput(armholeCirc: 18, sleeveLength: 24),
      );
      expect(draft.capHeight, 4.5);
      expect(draft.sleeveWidth, 10.0);
      expect(draft.bicepWidth, 10.0);
      expect(draft.cuffWidth, 6.0);
    });

    test('ডিফল্ট ইনপুট (আর্মহোল ১৮, হাতা ২৪)', () {
      final draft = calculateSleeve(SleeveInput());
      expect(draft.capHeight, 4.5);
      expect(draft.sleeveWidth, 10.0);
      expect(draft.cuffWidth, 6.0);
    });

    test('ছোট আর্মহোলে কাফ ৫"-এর নিচে নামে না', () {
      final draft = calculateSleeve(
        SleeveInput(armholeCirc: 12, sleeveLength: 20),
      );
      // প্রস্থ = ১২/২ + ১ = ৭, কাফ = ৭ − ৪ = ৩ → সর্বনিম্ন ৫।
      expect(draft.cuffWidth, 5.0);
    });

    test('শূন্য বা ঋণাত্মক মাপে ArgumentError', () {
      expect(
        () => calculateSleeve(const SleeveInput(armholeCirc: 0)),
        throwsArgumentError,
      );
      expect(
        () => calculateSleeve(
          const SleeveInput(armholeCirc: 18, sleeveLength: -2),
        ),
        throwsArgumentError,
      );
    });
  });

  group('estimateArmholeCirc', () {
    test('বুক ৩৮ → ১৮.৪ (আনুমানিক)', () {
      expect(estimateArmholeCirc(38), closeTo(18.4, 0.01));
    });

    test('শূন্য বা ঋণাত্মক বুকে ArgumentError', () {
      expect(() => estimateArmholeCirc(0), throwsArgumentError);
    });
  });
}

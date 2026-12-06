import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/measurements.dart';

void main() {
  group('validateMeasurement', () {
    test('সীমার ভেতরের মাপ ঠিক আছে (null)', () {
      expect(validateMeasurement('chest', 38), isNull);
      expect(validateMeasurement('waist', 30), isNull);
      expect(validateMeasurement('hip', 40), isNull);
      expect(validateMeasurement('shoulder', 5), isNull);
      expect(validateMeasurement('neck', 15), isNull);
      expect(validateMeasurement('backLength', 16), isNull);
      expect(validateMeasurement('sleeveLength', 24), isNull);
      expect(validateMeasurement('armholeCirc', 18), isNull);
      expect(validateMeasurement('bodyLength', 28), isNull);
    });

    test('সীমার প্রান্তের মান ঠিক আছে', () {
      expect(validateMeasurement('chest', 28), isNull);
      expect(validateMeasurement('chest', 60), isNull);
      expect(validateMeasurement('shoulder', 7.5), isNull);
    });

    test('সীমার বাইরের মাপে বাংলায় ত্রুটি', () {
      final error = validateMeasurement('chest', 20);
      expect(error, isNotNull);
      expect(error, contains('বুক'));
      expect(validateMeasurement('chest', 70), isNotNull);
      expect(validateMeasurement('waist', 10), isNotNull);
    });

    test('শূন্য বা ঋণাত্মক মাপে ত্রুটি', () {
      expect(validateMeasurement('chest', 0), isNotNull);
      expect(validateMeasurement('neck', -2), isNotNull);
    });

    test('অজানা কী → "অজানা মাপ"', () {
      expect(validateMeasurement('unknown_key', 10), 'অজানা মাপ');
    });
  });

  group('measurementHints', () {
    test('১৫টি মাপের নির্দেশনা আছে, সব বাংলায়, খালি নয়', () {
      expect(measurementHints.length, 15);
      for (final key in [
        'chest',
        'waist',
        'hip',
        'shoulder',
        'sleeveLength',
        'bodyLength',
        'neck',
        'armholeDepth',
        'armholeCirc',
        'backLength',
        'frontLength',
        'wrist',
        'inseam',
        'outseam',
        'kurtaLength',
      ]) {
        expect(measurementHints[key], isNotNull, reason: 'hint নেই: $key');
        expect(measurementHints[key]!.trim(), isNotEmpty);
      }
    });
  });
}

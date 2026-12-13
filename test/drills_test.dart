import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/drills.dart';

void main() {
  group('drillFmt — সংখ্যা লেখা', () {
    test('পূর্ণসংখ্যায় দশমিক নেই', () {
      expect(drillFmt(21), '21');
      expect(drillFmt(80), '80');
    });

    test('দশমিকের পর সর্বোচ্চ ২ ঘর, শেষের শূন্য বাদ', () {
      expect(drillFmt(11.5), '11.5');
      expect(drillFmt(5.04), '5.04');
      expect(drillFmt(2.50), '2.5');
    });
  });

  group('generateDrills — প্রশ্ন তৈরি', () {
    for (final category in DrillCategory.values) {
      test('${drillCategoryName(category)}: ১০টি প্রশ্ন, ৪টি করে অপশন', () {
        final questions = generateDrills(category, seed: 42);
        expect(questions.length, 10);
        for (final q in questions) {
          expect(q.category, category);
          expect(q.question, isNotEmpty);
          expect(q.options.length, 4);
          // অপশনগুলো সব আলাদা — একই উত্তর দুইবার নেই।
          expect(q.options.toSet().length, 4);
          expect(q.correctIndex, inInclusiveRange(0, 3));
          expect(q.explanation, isNotEmpty);
        }
      });
    }

    test('একই seed-এ একই প্রশ্ন আসে', () {
      final a = generateDrills(DrillCategory.measurement, seed: 7);
      final b = generateDrills(DrillCategory.measurement, seed: 7);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].question, b[i].question);
        expect(a[i].options, b[i].options);
        expect(a[i].correctIndex, b[i].correctIndex);
      }
    });

    test('count অনুযায়ী প্রশ্ন আসে, ০ হলে ArgumentError', () {
      expect(generateDrills(DrillCategory.marker, count: 5, seed: 1).length, 5);
      expect(
        () => generateDrills(DrillCategory.marker, count: 0),
        throwsArgumentError,
      );
    });

    test('সব অপশন ধনাত্মক সংখ্যা — ঋণাত্মক বা শূন্য অপশন নেই', () {
      for (final category in DrillCategory.values) {
        for (var seed = 0; seed < 20; seed++) {
          final questions = generateDrills(category, seed: seed);
          for (final q in questions) {
            for (final option in q.options) {
              final value = double.parse(
                option.replaceAll('"', '').replaceAll('%', ''),
              );
              expect(value, greaterThan(0), reason: q.question);
            }
          }
        }
      }
    });
  });

  group('হাতে যাচাই করা উদাহরণ — ব্যাখ্যার সংখ্যা', () {
    test('মাপের ড্রিলে অর্ধ-বুকের সূত্র ব্যাখ্যায় থাকে', () {
      // অনেক seed ঘুরিয়ে অর্ধ-বুকের প্রশ্ন খুঁজি — বুক ৩৮" হলে
      // উত্তর ২১" (৩৮ ÷ ২ + ২)।
      var found = false;
      for (var seed = 0; seed < 200 && !found; seed++) {
        for (final q in generateDrills(DrillCategory.measurement, seed: seed)) {
          if (q.question.contains('বুকের মাপ 38"') &&
              q.question.contains('অর্ধ-বুক')) {
            expect(q.options[q.correctIndex], '21"');
            found = true;
          }
        }
      }
      expect(found, isTrue);
    });

    test('গ্রেডিং ড্রিলে L সাইজের বুক ৪০" (৩৮ + ২)', () {
      var found = false;
      for (var seed = 0; seed < 200 && !found; seed++) {
        for (final q in generateDrills(DrillCategory.grading, seed: seed)) {
          if (q.question.contains('। L সাইজের বুকের মাপ')) {
            expect(q.options[q.correctIndex], '40"');
            found = true;
          }
        }
      }
      expect(found, isTrue);
    });

    test('মার্কার ড্রিলে ৮০% এফিশিয়েন্সিতে অপচয় ২০%', () {
      var found = false;
      for (var seed = 0; seed < 200 && !found; seed++) {
        for (final q in generateDrills(DrillCategory.marker, seed: seed)) {
          if (q.question.contains('এফিশিয়েন্সি 80%')) {
            expect(q.options[q.correctIndex], '20%');
            found = true;
          }
        }
      }
      expect(found, isTrue);
    });
  });
}

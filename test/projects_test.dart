import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/projects.dart';
import 'package:patternlearn/data/projects.dart';

void main() {
  group('মাপের যুক্তিসংগততা', () {
    test('সাধারণ মাপ যুক্তিসংগত', () {
      expect(isPlausibleMeasurement(38), isTrue);
      expect(isPlausibleMeasurement(5), isTrue);
      expect(isPlausibleMeasurement(80), isTrue);
    });

    test('অসম্ভব মাপ বাতিল হয়', () {
      expect(isPlausibleMeasurement(0), isFalse);
      expect(isPlausibleMeasurement(3), isFalse);
      expect(isPlausibleMeasurement(100), isFalse);
      expect(isPlausibleMeasurement(-5), isFalse);
    });

    test('সব মাপ যুক্তিসংগত কি না', () {
      expect(allMeasurementsPlausible({'chest': 38, 'waist': 30}), isTrue);
      expect(allMeasurementsPlausible({'chest': 38, 'waist': 0}), isFalse);
      expect(allMeasurementsPlausible({}), isFalse);
    });
  });

  group('প্রজেক্টের সংজ্ঞা', () {
    test('৩টি প্রজেক্ট, প্রতিটিতে ৬টি ধাপ', () {
      expect(practiceProjects.length, 3);
      for (final project in practiceProjects) {
        expect(project.stages.length, 6);
        for (final stage in project.stages) {
          expect(stage.title, isNotEmpty);
          expect(stage.instruction, isNotEmpty);
          expect(stage.why, isNotEmpty);
          expect(stage.selfCheckQuestion, isNotEmpty);
          expect(stage.selfCheckAnswer, isNotEmpty);
        }
        expect(project.exampleMeasurements, isNotEmpty);
        expect(project.workedExample, isNotEmpty);
      }
    });

    test('প্রজেক্টের আইডি আলাদা', () {
      final ids = practiceProjects.map((p) => p.id).toSet();
      expect(ids.length, practiceProjects.length);
    });
  });

  group('উদাহরণের ড্রাফট-লাইন (হাতে যাচাই করা সংখ্যা)', () {
    test('শার্ট: বুক ৩৮ → অর্ধ-বুক ২১, আর্মহোল ১১.৫, গলা ২.৫', () {
      final lines = shirtExampleDraftLines();
      expect(lines, contains('অর্ধ-বুক: 21"'));
      expect(lines, contains('অর্ধ-কোমর: 16"'));
      expect(lines, contains('অর্ধ-নিতম্ব: 22"'));
      expect(lines, contains('আর্মহোলের গভীরতা: 11.50"'));
      expect(lines, contains('গলার প্রস্থ: 2.50"'));
    });

    test('প্যান্ট: নিতম্ব ৪০ → রাইজ ১১/১৩, ফর্ক ৩.৩৩/৬.৬৭, হাঁটু ২৬', () {
      final lines = pantExampleDraftLines();
      expect(lines, contains('সামনের রাইজ: 11"'));
      expect(lines, contains('পেছনের রাইজ: 13"'));
      expect(lines, contains('সামনের ফর্ক: 3.33"'));
      expect(lines, contains('পেছনের ফর্ক: 6.67"'));
      expect(lines, contains('হাঁটুর দূরত্ব: 26"'));
    });

    test('কুর্তা: বুক ৩৮ → অর্ধ-বুক ২১.৫, গলা ৪, চেরা ১০', () {
      final lines = kurtaExampleDraftLines();
      expect(lines, contains('অর্ধ-বুক: 21.50"'));
      expect(lines, contains('অর্ধ-কোমর: 17.50"'));
      expect(lines, contains('অর্ধ-নিতম্ব: 22.50"'));
      expect(lines, contains('সামনের গলার গভীরতা: 4"'));
      expect(lines, contains('পাশের চেরা: 10"'));
    });
  });

  group('শেয়ার ও A4 সারাংশ', () {
    test('প্রজেক্ট শেয়ার-টেক্সট "— PatternLearn"-এ শেষ হয়', () {
      final text = buildProjectShareText(
        projectTitle: 'শার্ট প্রজেক্ট',
        measurements: {'chest': 38},
        draftLines: ['অর্ধ-বুক: 21"'],
        completedStages: 3,
        totalStages: 6,
      );
      expect(text.endsWith('— PatternLearn'), isTrue);
      expect(text, contains('অগ্রগতি: 3/6 ধাপ সম্পন্ন'));
      expect(text, contains('chest: 38"'));
    });

    test('A4 পাতার হিসাব', () {
      expect(a4PageCount(0), 1);
      expect(a4PageCount(45), 1);
      expect(a4PageCount(46), 2);
      expect(a4PageCount(90), 2);
      expect(a4PageCount(91), 3);
    });

    test('A4 সারাংশে পাতার নম্বর আর "— PatternLearn" আছে', () {
      final text = buildA4SummaryText(
        projectTitle: 'শার্ট প্রজেক্ট',
        measurements: {'chest': 38},
        draftLines: ['অর্ধ-বুক: 21"'],
        stageTitles: ['১. মাপ নিন', '২. ব্লক আঁকুন'],
      );
      expect(text, contains('— পাতা 1/1 —'));
      expect(text.endsWith('— PatternLearn'), isTrue);
      expect(text, contains('[ ] 1. ১. মাপ নিন'));
      expect(text, contains('সিম অ্যালাউয়েন্স'));
    });
  });

  group('লাইব্রেরি টেমপ্লেট', () {
    test('৫টি বিল্ট-ইন টেমপ্লেট, সব মাপ যুক্তিসংগত', () {
      expect(builtInTemplates.length, 5);
      for (final template in builtInTemplates) {
        expect(template.name, isNotEmpty);
        expect(template.garment, isNotEmpty);
        expect(allMeasurementsPlausible(template.measurements), isTrue);
      }
    });
  });
}

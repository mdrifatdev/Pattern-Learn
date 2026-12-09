import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/diy.dart';
import 'package:patternlearn/data/diy.dart';
import 'package:patternlearn/data/glossary.dart';
import 'package:patternlearn/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('নেকব্যান্ড — গলার খোলার ০.৮৫ গুণ', () {
    test('গলার খোলা ১৮" হলে নেকব্যান্ড ১৫.৩"', () {
      expect(neckbandLength(18), closeTo(15.3, 0.001));
    });

    test('গলার খোলা ২০" হলে নেকব্যান্ড ১৭"', () {
      expect(neckbandLength(20), closeTo(17.0, 0.001));
    });

    test('০ বা নেগেটিভ মাপে ArgumentError', () {
      expect(() => neckbandLength(0), throwsArgumentError);
      expect(() => neckbandLength(-5), throwsArgumentError);
    });
  });

  group('ইলাস্টিক আর ওয়েস্টব্যান্ড', () {
    test('ইলাস্টিক = কোমরের মাপ (৩২" হলে ৩২")', () {
      expect(elasticLength(32), 32);
    });

    test('ওয়েস্টব্যান্ড স্ট্রিপের দৈর্ঘ্য = কোমর + ২" (৩২" হলে ৩৪")', () {
      expect(waistbandStripLength(32), 34);
    });

    test('ওয়েস্টব্যান্ড স্ট্রিপের প্রস্থ = ইলাস্টিক × ২ + ১" (১" হলে ৩")', () {
      expect(waistbandStripWidth(1), 3);
    });

    test('০ বা নেগেটিভ মাপে ArgumentError', () {
      expect(() => elasticLength(0), throwsArgumentError);
      expect(() => waistbandStripLength(0), throwsArgumentError);
      expect(() => waistbandStripWidth(0), throwsArgumentError);
    });
  });

  group('কাপড়ের পরিমাণ', () {
    test('টি-শার্ট: বুক ৩৮" (M) হলে ১.৫ মিটার', () {
      expect(teeFabricMeters(38), 1.5);
    });

    test('টি-শার্ট: বুক ৪৪" হলে ২.০ মিটার', () {
      expect(teeFabricMeters(44), 2.0);
    });

    test('প্যান্ট: নিতম্ব ৪০" (M) হলে ১.৫ গজ', () {
      expect(pantFabricYards(40), 1.5);
    });

    test('প্যান্ট: নিতম্ব ৪৬" হলে ২ গজ', () {
      expect(pantFabricYards(46), 2.0);
    });

    test('০ বা নেগেটিভ মাপে ArgumentError', () {
      expect(() => teeFabricMeters(0), throwsArgumentError);
      expect(() => pantFabricYards(-1), throwsArgumentError);
    });
  });

  group('একক রূপান্তর আর ধ্রুবক', () {
    test('৩৯.৩৭ ইঞ্চি = ১ মিটার', () {
      expect(inchesToMeters(39.37), closeTo(1.0, 0.001));
    });

    test('৭২ ইঞ্চি = ২ গজ', () {
      expect(inchesToYards(72), 2.0);
    });

    test('সিম অ্যালাউয়েন্স ০.৫", হেম ১" — অ্যাপের নিয়ম', () {
      expect(diySeamAllowanceInches, 0.5);
      expect(diyHemAllowanceInches, 1.0);
    });
  });

  group('গাইডের ডেটা — সম্পূর্ণতা', () {
    test('২টি গাইড — টি-শার্ট আর প্যান্ট', () {
      expect(diyGuides.length, 2);
      expect(diyGuides.map((g) => g.id), ['diy_tee', 'diy_pant']);
    });

    test('প্রতিটি গাইডে ৬টি ধাপ, টুল, মাপ, ২টি ভিডিও, ৫টি কুইজ প্রশ্ন', () {
      for (final guide in diyGuides) {
        expect(guide.steps.length, 6, reason: guide.id);
        expect(guide.tools.length, greaterThanOrEqualTo(5), reason: guide.id);
        expect(guide.measurements.length, greaterThanOrEqualTo(5),
            reason: guide.id);
        expect(guide.videos.length, 2, reason: guide.id);
        expect(guide.quiz.length, 5, reason: guide.id);
      }
    });

    test('প্রতিটি ধাপের সব ঘর ভরা — নির্দেশনা, উপমা, কেন, উদাহরণ, ভুল', () {
      for (final guide in diyGuides) {
        for (final step in guide.steps) {
          expect(step.title.isNotEmpty, isTrue, reason: guide.id);
          expect(step.instruction.isNotEmpty, isTrue, reason: guide.id);
          expect(step.analogy.isNotEmpty, isTrue, reason: guide.id);
          expect(step.why.isNotEmpty, isTrue, reason: guide.id);
          expect(step.workedExample.isNotEmpty, isTrue, reason: guide.id);
          expect(step.mistake.isNotEmpty, isTrue, reason: guide.id);
          expect(step.glossaryTerms.isNotEmpty, isTrue, reason: guide.id);
        }
      }
    });

    test('কুইজের প্রতিটি প্রশ্নে ৪টি উত্তর, সঠিক ইনডেক্স সীমার মধ্যে', () {
      for (final guide in diyGuides) {
        for (final question in guide.quiz) {
          expect(question.options.length, 4, reason: guide.id);
          expect(question.correctIndex, inInclusiveRange(0, 3),
              reason: guide.id);
        }
      }
    });

    test('ভিডিও লিংকগুলো বৈধ https ঠিকানা', () {
      for (final guide in diyGuides) {
        for (final video in guide.videos) {
          final uri = Uri.tryParse(video.url);
          expect(uri, isNotNull, reason: guide.id);
          expect(uri!.scheme, 'https', reason: guide.id);
          expect(video.title.isNotEmpty, isTrue, reason: guide.id);
        }
      }
    });

    test('ধাপের শব্দকোষের শব্দগুলো শব্দকোষে আছে', () {
      final known = glossaryEntries.map((e) => e.bn).toSet();
      for (final guide in diyGuides) {
        for (final step in guide.steps) {
          for (final term in step.glossaryTerms) {
            expect(known.contains(term), isTrue,
                reason: '${guide.id}: $term');
          }
        }
      }
    });

    test('শব্দকোষে ১৩৮টি শব্দ — ১০টি নতুন সেলাইয়ের শব্দসহ', () {
      expect(glossaryEntries.length, 138);
      for (final term in [
        'জার্সি নিট',
        'রিব নিট',
        'জিগজ্যাগ সেলাই',
        'স্ট্রেচ সেলাই',
        'নেকব্যান্ড',
        'কেসিং',
        'ইলাস্টিক',
        'টুইন নিডল',
        'জার্সি নিডল',
        'সেফটি পিন',
      ]) {
        expect(
          glossaryEntries.any((e) => e.bn == term),
          isTrue,
          reason: term,
        );
      }
    });
  });

  group('M সাইজের উদাহরণ — সূত্রের সঙ্গে মিল', () {
    test('টি-শার্ট: বুক ৩৮" হলে কাপড় ১.৫ মিটার', () {
      expect(teeFabricMeters(38), 1.5);
    });

    test('প্যান্ট: কোমর ৩২" হলে ইলাস্টিক ৩২", ব্যান্ড ৩৪" × ৩"', () {
      expect(elasticLength(32), 32);
      expect(waistbandStripLength(32), 34);
      expect(waistbandStripWidth(1), 3);
    });

    test('প্যান্ট: নিতম্ব ৪০" হলে সামনে ১০.৫" + পেছনে ১১" — মোট ৪৩"', () {
      // লেভেল ৫-এর সূত্র: সামনে নিতম্ব ÷ ৪ + ০.৫, পেছনে নিতম্ব ÷ ৪ + ১।
      final front = 40 / 4 + 0.5;
      final back = 40 / 4 + 1;
      expect(front, 10.5);
      expect(back, 11);
      expect((front + back) * 2, 43);
    });
  });

  group('DIY চেকলিস্টের অগ্রগতি (ProgressStore)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('সব ধাপে টিক না থাকলে গাইড সম্পন্ন নয়', () async {
      final store = ProgressStore();
      expect(await store.isDiyComplete('diy_tee', 6), isFalse);
    });

    test('সব ধাপে টিক থাকলে গাইড সম্পন্ন', () async {
      final prefs = await SharedPreferences.getInstance();
      for (var i = 0; i < 6; i++) {
        await prefs.setBool('pl_diy_diy_tee_step_$i', true);
      }
      final store = ProgressStore();
      expect(await store.isDiyComplete('diy_tee', 6), isTrue);
      expect(await store.isDiyComplete('diy_pant', 6), isFalse);
    });
  });
}

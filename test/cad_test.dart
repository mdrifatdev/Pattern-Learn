import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/advanced.dart';
import 'package:patternlearn/core/bodice.dart';
import 'package:patternlearn/core/cad.dart';
import 'package:patternlearn/data/glossary.dart';
import 'package:patternlearn/data/lessons.dart';

/// লেভেল ৩-এর মাপ — বুক ৩৮, কোমর ৩০, নিতম্ব ৪০, পেছনের দৈর্ঘ্য ১৬,
/// কাঁধ ৫, গলা ১৫।
const _bodiceInput = BodiceInput(
  chest: 38,
  waist: 30,
  hip: 40,
  backLength: 16,
  shoulder: 5,
  neck: 15,
);

CadPoint _point(String name, List<CadPoint> points) =>
    points.firstWhere((p) => p.name == name);

void main() {
  group('CAD বডিস পয়েন্ট — লেভেল ৩-এর মাপ দিয়ে', () {
    test('৯টি পয়েন্ট, সব স্থানাঙ্ক হাতে যাচাই করা', () {
      final points = calculateCadBodice(_bodiceInput);
      expect(points.length, 9);

      // গলার প্রস্থ = গলা/৬ = ২.৫; কাঁধের মাথা X = ২.৫ + ৫ = ৭.৫,
      // Y = পেছনের কাঁধের ঢাল ১.৫।
      expect(_point('গলার পাশ (Neck Side)', points).x, 2.5);
      expect(_point('গলার পাশ (Neck Side)', points).y, 0);
      expect(_point('কাঁধের মাথা (Shoulder Tip)', points).x, 7.5);
      expect(_point('কাঁধের মাথা (Shoulder Tip)', points).y, 1.5);

      // অর্ধ-বুক ২১, আর্মহোলের গভীরতা ১১.৫; অর্ধ-কোমর ১৬, দৈর্ঘ্য ১৬।
      expect(_point('বুকের পাশ (Bust Side)', points).x, 21);
      expect(_point('বুকের পাশ (Bust Side)', points).y, 11.5);
      expect(_point('কোমরের পাশ (Waist Side)', points).x, 16);
      expect(_point('কোমরের পাশ (Waist Side)', points).y, 16);

      // গলার গভীরতা: পেছনে ০.৭৫, সামনে ২.৫ + ১ = ৩.৫।
      expect(_point('পেছনের গলার গভীরতা (Back Neck Depth)', points).y, 0.75);
      expect(_point('সামনের গলার গভীরতা (Front Neck Depth)', points).y, 3.5);
    });

    test('ভুল মাপ দিলে ArgumentError', () {
      expect(
        () => calculateCadBodice(
          const BodiceInput(
            chest: 0,
            waist: 30,
            hip: 40,
            backLength: 16,
            shoulder: 5,
            neck: 15,
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  group('গ্রেড রুল টেবিল', () {
    test('টেবিলে ৫টি পয়েন্টের নিয়ম আছে', () {
      expect(cadGradeRuleTable.length, 5);
      final bust = cadGradeRuleTable.firstWhere(
        (r) => r.pointName == 'বুকের পাশ (Bust Side)',
      );
      expect(bust.dxPerSize, 1.0);
      expect(bust.dyPerSize, 0.25);
      final neck = cadGradeRuleTable.firstWhere(
        (r) => r.pointName == 'গলার পাশ (Neck Side)',
      );
      expect(neck.dxPerSize, 0.125);
      expect(neck.dyPerSize, 0);
    });

    test('বুকের পাশ: M (২১, ১১.৫) → L (২২, ১১.৭৫), XL (২৩, ১২), S (২০, ১১.২৫)', () {
      const bustSide = CadPoint(name: 'বুকের পাশ (Bust Side)', x: 21, y: 11.5);
      final bustRule = cadGradeRuleTable.firstWhere(
        (r) => r.pointName == 'বুকের পাশ (Bust Side)',
      );
      final l = gradeCadPoint(bustSide, bustRule, 'L');
      expect(l.x, 22);
      expect(l.y, 11.75);
      final xl = gradeCadPoint(bustSide, bustRule, 'XL');
      expect(xl.x, 23);
      expect(xl.y, 12);
      final xxl = gradeCadPoint(bustSide, bustRule, 'XXL');
      expect(xxl.x, 24);
      expect(xxl.y, 12.25);
      final s = gradeCadPoint(bustSide, bustRule, 'S');
      expect(s.x, 20);
      expect(s.y, 11.25);
      // M বেস অপরিবর্তিত।
      final m = gradeCadPoint(bustSide, bustRule, 'M');
      expect(m.x, 21);
      expect(m.y, 11.5);
    });

    test('কোমরের পাশ: M (১৬, ১৬) → L (১৭, ১৬.৫), XL (১৮, ১৭)', () {
      const waistSide = CadPoint(name: 'কোমরের পাশ (Waist Side)', x: 16, y: 16);
      final waistRule = cadGradeRuleTable.firstWhere(
        (r) => r.pointName == 'কোমরের পাশ (Waist Side)',
      );
      final l = gradeCadPoint(waistSide, waistRule, 'L');
      expect(l.x, 17);
      expect(l.y, 16.5);
      final xl = gradeCadPoint(waistSide, waistRule, 'XL');
      expect(xl.x, 18);
      expect(xl.y, 17);
    });

    test('গলার পাশ: M ২.৫ → L ২.৬২৫, XL ২.৭৫', () {
      const neckSide = CadPoint(name: 'গলার পাশ (Neck Side)', x: 2.5, y: 0);
      final neckRule = cadGradeRuleTable.firstWhere(
        (r) => r.pointName == 'গলার পাশ (Neck Side)',
      );
      expect(gradeCadPoint(neckSide, neckRule, 'L').x, 2.625);
      expect(gradeCadPoint(neckSide, neckRule, 'XL').x, 2.75);
      expect(gradeCadPoint(neckSide, neckRule, 'S').x, 2.375);
    });

    test('অজানা সাইজ দিলে ArgumentError', () {
      const bustSide = CadPoint(name: 'বুকের পাশ (Bust Side)', x: 21, y: 11.5);
      final bustRule = cadGradeRuleTable.firstWhere(
        (r) => r.pointName == 'বুকের পাশ (Bust Side)',
      );
      expect(() => gradeCadPoint(bustSide, bustRule, 'XXXL'), throwsArgumentError);
    });
  });

  group('টলারেন্স যাচাই — বায়ার স্পেক', () {
    test('বুক ৩৮" (±০.৫"): ৩৮.৪" চলে, ৩৮.৭" চলে না, সীমায় চলে', () {
      expect(withinTolerance(38.4, 38, 0.5), isTrue);
      expect(withinTolerance(38.7, 38, 0.5), isFalse);
      expect(withinTolerance(37.5, 38, 0.5), isTrue);
      expect(withinTolerance(38.5, 38, 0.5), isTrue);
      expect(withinTolerance(37.4, 38, 0.5), isFalse);
    });

    test('গলা ১৫" (±০.২৫"): ১৫.৪" চলে না', () {
      expect(withinTolerance(15.2, 15, 0.25), isTrue);
      expect(withinTolerance(15.4, 15, 0.25), isFalse);
    });

    test('ঋণাত্মক টলারেন্স দিলে ArgumentError', () {
      expect(() => withinTolerance(38, 38, -0.5), throwsArgumentError);
    });
  });

  group('মার্কার এফিশিয়েন্সি — কাপড় বাঁচানো', () {
    test('এফিশিয়েন্সি ৮০% হলে অপচয় ২০%', () {
      expect(markerEfficiency(1200, 1500), 80);
      expect(wastePercent(80), 20);
      expect(wastePercent(85), 15);
    });

    test('৭০% থেকে ৮৫% হলে বাঁচে ৩০২.৫২ বর্গ ইঞ্চি', () {
      // মার্কার: ১২০০/০.৭০ = ১৭১৪.২৮৫৭, ১২০০/০.৮৫ = ১৪১১.৭৬৪৭।
      final saved = savedFabricArea(1200, 70, 85);
      expect(saved, closeTo(302.52, 0.01));
    });

    test('৬০" কাপড়ে দৈর্ঘ্যে বাঁচে ৫.০৪" প্রতি মার্কারে', () {
      final savedLength = savedFabricLength(1200, 70, 85, 60);
      expect(savedLength, closeTo(5.04, 0.01));
      // ১০০০ মার্কারে ৫০৪০" ≈ ১৪০ গজ।
      expect(savedLength * 1000 / 36, closeTo(140, 0.5));
    });

    test('ভুল ইনপুটে ArgumentError', () {
      expect(() => wastePercent(120), throwsArgumentError);
      expect(() => savedFabricArea(1200, 0, 85), throwsArgumentError);
      expect(() => savedFabricArea(1200, 70, 120), throwsArgumentError);
      expect(() => savedFabricLength(1200, 70, 85, 0), throwsArgumentError);
    });
  });

  group('লেভেল ১১-এর কুইজ — সব প্রশ্নের সঠিক উত্তর আছে', () {
    test('৬টি কুইজে মোট ২৪টি প্রশ্ন', () {
      final all = [
        ...level11QuizSoftware,
        ...level11QuizBodice,
        ...level11QuizGrading,
        ...level11QuizMarker,
        ...level11QuizSpec,
        ...level11QuizDxf,
      ];
      expect(all.length, 24);
      for (final q in all) {
        expect(q.options.length, greaterThanOrEqualTo(3));
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
        expect(q.question, isNotEmpty);
      }
    });
  });

  group('v1.4.0 শব্দকোষ — নতুন ৮টি শব্দ, কোনো ডুপ্লিকেট নেই', () {
    test('মোট ১২৮টি শব্দ (v1.5.0-এর ১২টি নতুনসহ)', () {
      expect(glossaryEntries.length, 138);
    });

    test('নতুন শব্দগুলো আছে', () {
      for (final bn in [
        'প্রোটো স্যাম্পল',
        'ফিট স্যাম্পল',
        'সাইজ সেট',
        'প্রি-প্রোডাকশন স্যাম্পল',
        'স্যাম্পল অ্যাপ্রুভাল',
        'টলারেন্স',
        'গ্রেড রুল',
        'বান্ডলিং',
      ]) {
        expect(
          glossaryEntries.any((e) => e.bn == bn),
          isTrue,
          reason: '$bn শব্দকোষে নেই',
        );
      }
    });

    test('বাংলা নামে কোনো ডুপ্লিকেট নেই', () {
      final names = glossaryEntries.map((e) => e.bn).toList();
      expect(names.toSet().length, names.length);
    });
  });
}

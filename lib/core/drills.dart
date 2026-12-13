library;

/// প্র্যাকটিস ড্রিল (Practice Drills) — v1.7.0।
///
/// হাতে-কলমে হিসাবের অনুশীলন: মাপের হিসাব, গ্রেডিংয়ের হিসাব আর
/// মার্কার এফিশিয়েন্সির হিসাব। প্রশ্নগুলো প্যারামিটার-ভিত্তিক টেমপ্লেট
/// থেকে তৈরি হয় — সংখ্যা বদলায়, কিন্তু সূত্র সবসময় এই অ্যাপের
/// আগের লেভেলগুলোরই (lib/core/bodice.dart, grading.dart, cad.dart,
/// advanced.dart)। নতুন কোনো সূত্র উদ্ভাবন করা হয়নি।
///
/// প্রতিটি প্রশ্নে ৪টি অপশন, সঠিক উত্তর আর ধাপে ধাপে বাংলা ব্যাখ্যা
/// থাকে — উত্তর দেওয়ার সঙ্গে সঙ্গে ঠিক/ভুল আর ব্যাখ্যা দেখানো হয়।

import 'dart:math';

import 'advanced.dart';
import 'bodice.dart';
import 'cad.dart';
import 'grading.dart';

/// ড্রিলের ধরন — তিনটি বিভাগ।
enum DrillCategory {
  /// মাপের হিসাব (অর্ধ-বুক, অর্ধ-কোমর, আর্মহোল গভীরতা ইত্যাদি)।
  measurement,

  /// গ্রেডিংয়ের হিসাব (সাইজ অনুযায়ী মাপ, CAD পয়েন্ট)।
  grading,

  /// মার্কার এফিশিয়েন্সির হিসাব (এফিশিয়েন্সি %, অপচয় %, কাপড় বাঁচানো)।
  marker,
}

/// বিভাগের বাংলা নাম।
String drillCategoryName(DrillCategory category) => switch (category) {
  DrillCategory.measurement => 'মাপের হিসাব',
  DrillCategory.grading => 'গ্রেডিংয়ের হিসাব',
  DrillCategory.marker => 'মার্কার এফিশিয়েন্সি',
};

/// একটি ড্রিল প্রশ্ন।
class DrillQuestion {
  /// কোন বিভাগের প্রশ্ন।
  final DrillCategory category;

  /// বাংলায় প্রশ্ন।
  final String question;

  /// ৪টি অপশন — সঠিক উত্তর [correctIndex]-এ।
  final List<String> options;

  /// সঠিক উত্তরের ইনডেক্স।
  final int correctIndex;

  /// ধাপে ধাপে বাংলা ব্যাখ্যা — উত্তর দেওয়ার পর দেখানো হয়।
  final String explanation;

  const DrillQuestion({
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// সংখ্যা পরিষ্কারভাবে লেখে — পূর্ণসংখ্যা হলে দশমিক ছাড়া,
/// না হলে দশমিকের পর সর্বোচ্চ ২ ঘর (শেষের শূন্য বাদ)।
String drillFmt(double value) {
  if (value == value.truncateToDouble()) {
    return value.truncate().toString();
  }
  var text = value.toStringAsFixed(2);
  while (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  if (text.endsWith('.')) {
    text = text.substring(0, text.length - 1);
  }
  return text;
}

/// সঠিক উত্তর আর ভুল অপশনগুলো থেকে ৪ অপশনের প্রশ্ন বানায়।
///
/// ভুল অপশন সঠিক উত্তরের সমান হলে বা নিজেদের মধ্যে মিলে গেলে
/// বাদ দেওয়া হয়; অপশনের ক্রম [random] দিয়ে এলোমেলো হয়, যাতে
/// সঠিক উত্তর সবসময় একই জায়গায় না থাকে।
DrillQuestion _makeQuestion({
  required DrillCategory category,
  required String question,
  required double answer,
  required List<double> distractors,
  required String unit,
  required String explanation,
  required Random random,
}) {
  final values = <double>[answer];
  for (final d in distractors) {
    if (values.length >= 4) break;
    if (d <= 0) continue;
    if (values.any((v) => (v - d).abs() < 0.001)) continue;
    values.add(d);
  }
  // যথেষ্ট আলাদা ভুল অপশন না পেলে ধাপে ধাপে বাড়িয়ে পূরণ করি।
  var step = 1.0;
  while (values.length < 4) {
    final candidate = answer + step;
    if (!values.any((v) => (v - candidate).abs() < 0.001)) {
      values.add(candidate);
    }
    step += 1;
  }
  final order = List<int>.generate(values.length, (i) => i)..shuffle(random);
  final options = [for (final i in order) '${drillFmt(values[i])}$unit'];
  return DrillQuestion(
    category: category,
    question: question,
    options: options,
    correctIndex: order.indexOf(0),
    explanation: explanation,
  );
}

/// একটি বিভাগের [count]টি ড্রিল প্রশ্ন তৈরি করে।
///
/// [seed] দিলে একই seed-এ সবসময় একই প্রশ্ন আসে (টেস্টের জন্য);
/// seed না দিলে প্রতিবার নতুন সংখ্যা আসে।
List<DrillQuestion> generateDrills(
  DrillCategory category, {
  int count = 10,
  int? seed,
}) {
  if (count <= 0) {
    throw ArgumentError('প্রশ্নের সংখ্যা ০-এর বেশি হতে হবে।');
  }
  final random = Random(seed);
  return List.generate(count, (_) {
    return switch (category) {
      DrillCategory.measurement => _measurementDrill(random),
      DrillCategory.grading => _gradingDrill(random),
      DrillCategory.marker => _markerDrill(random),
    };
  });
}

// ---------------------------------------------------------------------------
// মাপের হিসাব — লেভেল ৩-এর বডিস সূত্র
// ---------------------------------------------------------------------------

DrillQuestion _measurementDrill(Random random) {
  // বুক ৩৪–৪৬ (জোড় সংখ্যা), কোমর বুকের চেয়ে ৬–১০ কম,
  // নিতম্ব বুকের চেয়ে ০–৪ বেশি, গলা ১২/১৫/১৮।
  final chest = 34.0 + random.nextInt(7) * 2;
  final waist = chest - (6 + random.nextInt(3) * 2);
  final hip = chest + random.nextInt(3) * 2;
  final neck = [12.0, 15.0, 18.0][random.nextInt(3)];
  final draft = calculateBodice(
    BodiceInput(
      chest: chest,
      waist: waist,
      hip: hip,
      backLength: 16,
      shoulder: 5,
      neck: neck,
    ),
  );

  switch (random.nextInt(6)) {
    case 0:
      return _makeQuestion(
        category: DrillCategory.measurement,
        question:
            'বুকের মাপ ${drillFmt(chest)}"। ইজ়সহ অর্ধ-বুক (Half Bust) কত হবে?',
        answer: draft.halfBust,
        distractors: [chest / 2, draft.halfBust + 1, draft.halfBust - 1],
        unit: '"',
        explanation:
            'ধাপ ১: বুকের অর্ধেক = ${drillFmt(chest)} ÷ ২ = '
            '${drillFmt(chest / 2)}"।\n'
            'ধাপ ২: মোট ইজ় ৪"-এর অর্ধেক ২" যোগ করুন।\n'
            'উত্তর: ${drillFmt(chest / 2)} + ২ = ${drillFmt(draft.halfBust)}"। '
            'ইজ় না দিলে জামাটা গায়ে টাইট হবে — ইজ় হলো জুতোর ভেতরের '
            'বাড়তি জায়গার মতো।',
        random: random,
      );
    case 1:
      return _makeQuestion(
        category: DrillCategory.measurement,
        question:
            'কোমরের মাপ ${drillFmt(waist)}"। ইজ়সহ অর্ধ-কোমর (Half Waist) কত হবে?',
        answer: draft.halfWaist,
        distractors: [waist / 2, draft.halfWaist + 1, draft.halfWaist - 1],
        unit: '"',
        explanation:
            'ধাপ ১: কোমরের অর্ধেক = ${drillFmt(waist)} ÷ ২ = '
            '${drillFmt(waist / 2)}"।\n'
            'ধাপ ২: কোমরে মোট ইজ় ২"-এর অর্ধেক ১" যোগ করুন।\n'
            'উত্তর: ${drillFmt(waist / 2)} + ১ = ${drillFmt(draft.halfWaist)}"। '
            'কোমরে বুকের চেয়ে কম ইজ় — বেশি দিলে জামা ঢিলে হয়ে ঝুলবে।',
        random: random,
      );
    case 2:
      return _makeQuestion(
        category: DrillCategory.measurement,
        question:
            'নিতম্বের মাপ ${drillFmt(hip)}"। ইজ়সহ অর্ধ-নিতম্ব (Half Hip) কত হবে?',
        answer: draft.halfHip,
        distractors: [hip / 2, draft.halfHip + 1, draft.halfHip - 1],
        unit: '"',
        explanation:
            'ধাপ ১: নিতম্বের অর্ধেক = ${drillFmt(hip)} ÷ ২ = '
            '${drillFmt(hip / 2)}"।\n'
            'ধাপ ২: মোট ইজ় ৪"-এর অর্ধেক ২" যোগ করুন।\n'
            'উত্তর: ${drillFmt(hip / 2)} + ২ = ${drillFmt(draft.halfHip)}"।',
        random: random,
      );
    case 3:
      return _makeQuestion(
        category: DrillCategory.measurement,
        question:
            'বুকের মাপ ${drillFmt(chest)}"। আর্মহোলের গভীরতা (Armhole Depth) কত হবে?',
        answer: draft.armholeDepth,
        distractors: [
          chest / 4,
          draft.armholeDepth + 1,
          draft.armholeDepth - 1,
        ],
        unit: '"',
        explanation:
            'সূত্র: আর্মহোল গভীরতা = বুক ÷ ৪ + ২ (লেভেল ৩)।\n'
            'ধাপ ১: ${drillFmt(chest)} ÷ ৪ = ${drillFmt(chest / 4)}"।\n'
            'ধাপ ২: + ২ = ${drillFmt(draft.armholeDepth)}"।\n'
            'গভীরতা কম হলে হাতা বগলে কাটবে, বেশি হলে হাত তুললে জামা উঠে যাবে।',
        random: random,
      );
    case 4:
      return _makeQuestion(
        category: DrillCategory.measurement,
        question:
            'গলার মাপ ${drillFmt(neck)}"। গলার প্রস্থ (Neck Width) কত হবে?',
        answer: draft.neckWidth,
        distractors: [neck / 4, draft.neckWidth + 0.5, draft.neckWidth - 0.5],
        unit: '"',
        explanation:
            'সূত্র: গলার প্রস্থ = গলা ÷ ৬ (লেভেল ৩)।\n'
            'উত্তর: ${drillFmt(neck)} ÷ ৬ = ${drillFmt(draft.neckWidth)}"।\n'
            'প্রস্থ বেশি হলে গলা কাঁধ থেকে পিছলে পড়বে, কম হলে গলায় চাপবে।',
        random: random,
      );
    default:
      return _makeQuestion(
        category: DrillCategory.measurement,
        question:
            'বুক ${drillFmt(chest)}", কোমর ${drillFmt(waist)}"। '
            'কোমরের চাপ (Waist Suppression) কত?',
        answer: draft.waistSuppression,
        distractors: [
          draft.waistSuppression + 1,
          draft.waistSuppression - 1,
          (chest - waist) / 2,
        ],
        unit: '"',
        explanation:
            'ধাপ ১: অর্ধ-বুক = ${drillFmt(chest)} ÷ ২ + ২ = '
            '${drillFmt(draft.halfBust)}"।\n'
            'ধাপ ২: অর্ধ-কোমর = ${drillFmt(waist)} ÷ ২ + ১ = '
            '${drillFmt(draft.halfWaist)}"।\n'
            'ধাপ ৩: চাপ = অর্ধ-বুক − অর্ধ-কোমর = '
            '${drillFmt(draft.halfBust)} − ${drillFmt(draft.halfWaist)} = '
            '${drillFmt(draft.waistSuppression)}"। এই চাপটাই ডার্ট আর পাশের '
            'সিমে ভাগ করে দিতে হয় — না দিলে জামা বাক্সের মতো সোজা ঝুলবে।',
        random: random,
      );
  }
}

// ---------------------------------------------------------------------------
// গ্রেডিংয়ের হিসাব — লেভেল ৮/১১-এর গ্রেডিং
// ---------------------------------------------------------------------------

DrillQuestion _gradingDrill(Random random) {
  const sizes = ['S', 'L', 'XL', 'XXL'];
  final size = sizes[random.nextInt(sizes.length)];
  final graded = gradeFromBase(baseSizeM, size);
  final steps = advancedSizeSteps[size]!;

  switch (random.nextInt(4)) {
    case 0:
      return _makeQuestion(
        category: DrillCategory.grading,
        question: 'বেস সাইজ M-এর বুক ৩৮"। $size সাইজের বুকের মাপ কত হবে?',
        answer: graded.chest,
        distractors: [graded.chest + 2, graded.chest - 2, 38],
        unit: '"',
        explanation:
            'প্রতি সাইজে বুক ২" করে বদলায় (লেভেল ৮)।\n'
            'M থেকে $size = ${steps > 0 ? '+' : ''}$steps ধাপ, তাই '
            'বুক = ৩৮ ${steps >= 0 ? '+' : '−'} ${drillFmt(steps.abs() * 2)} '
            '= ${drillFmt(graded.chest)}"।',
        random: random,
      );
    case 1:
      return _makeQuestion(
        category: DrillCategory.grading,
        question: 'বেস সাইজ M-এর কোমর ৩০"। $size সাইজের কোমরের মাপ কত হবে?',
        answer: graded.waist,
        distractors: [graded.waist + 2, graded.waist - 2, 30],
        unit: '"',
        explanation:
            'প্রতি সাইজে কোমরও ২" করে বদলায় (লেভেল ৮)।\n'
            'M থেকে $size = ${steps > 0 ? '+' : ''}$steps ধাপ, তাই '
            'কোমর = ৩০ ${steps >= 0 ? '+' : '−'} ${drillFmt(steps.abs() * 2)} '
            '= ${drillFmt(graded.waist)}"।',
        random: random,
      );
    case 2:
      // CAD পয়েন্ট: বুকের পাশ M-এ (২১, ১১.৫), গ্রেড রুল (+১, +০.২৫)।
      const bustSide = CadPoint(name: 'বুকের পাশ (Bust Side)', x: 21, y: 11.5);
      final rule = cadGradeRuleTable.first;
      final point = gradeCadPoint(bustSide, rule, size);
      return _makeQuestion(
        category: DrillCategory.grading,
        question:
            'CAD-এ বুকের পাশ পয়েন্ট M সাইজে (২১, ১১.৫)। গ্রেড রুল প্রতি '
            'সাইজে X-তে +১"। $size সাইজে পয়েন্টের X কত হবে?',
        answer: point.x,
        distractors: [point.x + 1, point.x - 1, 21],
        unit: '"',
        explanation:
            'পরিধি প্রতি সাইজে ২" বাড়ে, তাই অর্ধ-শরীরের পাশের পয়েন্ট '
            'X-তে ১" করে সরে (লেভেল ১১)।\n'
            'M থেকে $size = ${steps > 0 ? '+' : ''}$steps ধাপ, তাই '
            'X = ২১ ${steps >= 0 ? '+' : '−'} ${steps.abs()} = '
            '${drillFmt(point.x)}"।',
        random: random,
      );
    default:
      return _makeQuestion(
        category: DrillCategory.grading,
        question:
            'বেস সাইজ M-এর পেছনের দৈর্ঘ্য ১৬"। $size সাইজে পেছনের দৈর্ঘ্য কত হবে?',
        answer: graded.backLength,
        distractors: [
          graded.backLength + 0.5,
          graded.backLength - 0.5,
          graded.backLength + 1,
        ],
        unit: '"',
        explanation:
            'দৈর্ঘ্য পরিধির চেয়ে আস্তে বাড়ে — প্রতি সাইজে মাত্র ০.৫" '
            '(লেভেল ৮)।\n'
            'M থেকে $size = ${steps > 0 ? '+' : ''}$steps ধাপ, তাই '
            'দৈর্ঘ্য = ১৬ ${steps >= 0 ? '+' : '−'} '
            '${drillFmt(steps.abs() * 0.5)} = ${drillFmt(graded.backLength)}"। '
            'দৈর্ঘ্যও ২" করে বাড়ালে বড় সাইজের জামা হাঁটু পর্যন্ত নেমে যেত।',
        random: random,
      );
  }
}

// ---------------------------------------------------------------------------
// মার্কার এফিশিয়েন্সি — লেভেল ৮/১১-এর মার্কার হিসাব
// ---------------------------------------------------------------------------

DrillQuestion _markerDrill(Random random) {
  switch (random.nextInt(3)) {
    case 0:
      // মার্কার ১০০০–২৫০০ বর্গ ইঞ্চি, এফিশিয়েন্সি ৭০/৭৫/৮০/৮৫% —
      // টুকরোর ক্ষেত্রফল এমনভাবে বেছে নেওয়া যাতে সংখ্যাগুলো পরিষ্কার থাকে।
      final markerArea = 1000.0 + random.nextInt(7) * 250;
      final efficiency = [70.0, 75.0, 80.0, 85.0][random.nextInt(4)];
      final patternArea = markerArea * efficiency / 100;
      final answer = markerEfficiency(patternArea, markerArea);
      return _makeQuestion(
        category: DrillCategory.marker,
        question:
            'প্যাটার্নের টুকরোগুলোর মোট ক্ষেত্রফল ${drillFmt(patternArea)} '
            'বর্গ ইঞ্চি, মার্কারের ক্ষেত্রফল ${drillFmt(markerArea)} বর্গ ইঞ্চি। '
            'মার্কার এফিশিয়েন্সি কত?',
        answer: answer,
        distractors: [answer + 5, answer - 5, 100 - answer],
        unit: '%',
        explanation:
            'সূত্র: এফিশিয়েন্সি = টুকরোর ক্ষেত্রফল ÷ মার্কারের ক্ষেত্রফল × ১০০ '
            '(লেভেল ৮)।\n'
            'উত্তর: ${drillFmt(patternArea)} ÷ ${drillFmt(markerArea)} × ১০০ '
            '= ${drillFmt(answer)}%। বাকি ${drillFmt(wastePercent(answer))}% '
            'কাপড় কাটার পর ফেলে দিতে হয়।',
        random: random,
      );
    case 1:
      final efficiency = [
        65.0,
        70.0,
        72.0,
        75.0,
        78.0,
        80.0,
        82.0,
        85.0,
      ][random.nextInt(8)];
      return _makeQuestion(
        category: DrillCategory.marker,
        question:
            'একটা মার্কারের এফিশিয়েন্সি ${drillFmt(efficiency)}%। '
            'কাপড়ের অপচয় (Waste) কত?',
        answer: wastePercent(efficiency),
        distractors: [
          efficiency,
          wastePercent(efficiency) + 5,
          wastePercent(efficiency) - 5,
        ],
        unit: '%',
        explanation:
            'সূত্র: অপচয় = ১০০ − এফিশিয়েন্সি (লেভেল ১১)।\n'
            'উত্তর: ১০০ − ${drillFmt(efficiency)} = '
            '${drillFmt(wastePercent(efficiency))}%। অর্থাৎ প্রতি ১০০ ভাগ '
            'কাপড়ের ${drillFmt(wastePercent(efficiency))} ভাগ নষ্ট হচ্ছে।',
        random: random,
      );
    default:
      // টুকরো ৬০০/৯০০/১২০০/১৫০০, এফিশিয়েন্সি ৭০→৮৫%, প্রস্থ ৪৫/৬০"।
      final patternArea = [600.0, 900.0, 1200.0, 1500.0][random.nextInt(4)];
      final width = [45.0, 60.0][random.nextInt(2)];
      final saved = savedFabricLength(patternArea, 70, 85, width);
      return _makeQuestion(
        category: DrillCategory.marker,
        question:
            'টুকরোর ক্ষেত্রফল ${drillFmt(patternArea)} বর্গ ইঞ্চি। মার্কার '
            'এফিশিয়েন্সি ৭০% থেকে ৮৫% করলে, ${drillFmt(width)}" চওড়া '
            'কাপড়ে প্রতি মার্কারে দৈর্ঘ্যে কত ইঞ্চি কাপড় বাঁচবে?',
        answer: double.parse(saved.toStringAsFixed(2)),
        distractors: [
          double.parse((saved + 1).toStringAsFixed(2)),
          double.parse((saved / 2).toStringAsFixed(2)),
          double.parse((saved * 2).toStringAsFixed(2)),
        ],
        unit: '"',
        explanation:
            'ধাপ ১: ৭০% এফিশিয়েন্সিতে মার্কার = ${drillFmt(patternArea)} ÷ '
            '০.৭০ = ${drillFmt(patternArea / 0.7)} বর্গ ইঞ্চি।\n'
            'ধাপ ২: ৮৫% এফিশিয়েন্সিতে মার্কার = ${drillFmt(patternArea)} ÷ '
            '০.৮৫ = ${drillFmt(patternArea / 0.85)} বর্গ ইঞ্চি।\n'
            'ধাপ ৩: বাঁচে ${drillFmt(savedFabricArea(patternArea, 70, 85))} '
            'বর্গ ইঞ্চি ÷ প্রস্থ ${drillFmt(width)}" = ${drillFmt(saved)}" '
            'প্রতি মার্কারে (লেভেল ১১)। হাজার মার্কারে এই ছোট্ট বাঁচাটাই '
            'অনেক গজ কাপড় হয়ে যায়।',
        random: random,
      );
  }
}

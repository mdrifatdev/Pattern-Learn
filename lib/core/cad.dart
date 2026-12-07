library;
/// CAD প্র্যাকটিকাল (CAD Practical) — লেভেল ১১, v1.4.0। সব মাপ ইঞ্চিতে।
///
/// উৎস:
/// - Gerber Technology, AccuMark পণ্য বিবরণ (প্যাটার্ন ডিজাইন, গ্রেডিং,
///   মার্কার); Lectra, Modaris পণ্য বিবরণ; Optitex ও Tukatech (TUKAcad)
///   পণ্য বিবরণ; ApparelSearch-এর CAD পরিচিতি।
/// - Winifred Aldrich, *Metric Pattern Cutting for Women's Wear*
///   (বডিস ব্লক ও গ্রেডিং পদ্ধতি)।
/// - AAMA DXF (American Apparel Manufacturers Association) প্যাটার্ন
///   ডেটা ফরম্যাট; ASTM D6673 (প্যাটার্ন ডেটা আদান-প্রদানের স্ট্যান্ডার্ড)।
///
/// সংখ্যাগুলো এই অ্যাপের লেভেল ৩-এর বডিস ব্লক (বুক ৩৮, কোমর ৩০,
/// নিতম্ব ৪০, পেছনের দৈর্ঘ্য ১৬, কাঁধ ৫, গলা ১৫) আর লেভেল ৮-এর
/// অ্যাডভান্সড গ্রেডিংয়ের সঙ্গে মিলিয়ে লেখা — নতুন সূত্র উদ্ভাবন
/// করা হয়নি।

import 'advanced.dart';
import 'bodice.dart';

/// CAD-এর একটি পয়েন্ট — নাম + X/Y স্থানাঙ্ক (ইঞ্চিতে)।
///
/// মূলবিন্দু (০, ০) হলো সেন্টার ব্যাকের গলার ওপরের বিন্দু; X ডানে
/// বাড়ে, Y নিচে বাড়ে — কাগজে আঁকার মতোই, শুধু সংখ্যায়।
class CadPoint {
  /// পয়েন্টের নাম, যেমন 'গলার পাশ (Neck Side)'।
  final String name;

  /// X স্থানাঙ্ক (ইঞ্চি) — সেন্টার ব্যাক থেকে ডানে।
  final double x;

  /// Y স্থানাঙ্ক (ইঞ্চি) — গলার ওপর থেকে নিচে।
  final double y;

  const CadPoint({required this.name, required this.x, required this.y});
}

/// লেভেল ৩-এর মাপ থেকে CAD বডিস ব্লকের পয়েন্টগুলো বের করে।
///
/// একই মাপ, একই সূত্র — শুধু কাগজের বদলে X/Y সংখ্যা। বুক ৩৮, কোমর ৩০,
/// নিতম্ব ৪০, পেছনের দৈর্ঘ্য ১৬, কাঁধ ৫, গলা ১৫ হলে:
/// গলার পাশ (২.৫, ০), কাঁধের মাথা (৭.৫, ১.৫), বুকের পাশ (২১, ১১.৫),
/// কোমরের পাশ (১৬, ১৬), সামনের গলার গভীরতা ৩.৫, পেছনের গলার
/// গভীরতা ০.৭৫।
List<CadPoint> calculateCadBodice(BodiceInput input) {
  final draft = calculateBodice(input);
  return [
    const CadPoint(name: 'সেন্টার ব্যাক গলা (CB Neck)', x: 0, y: 0),
    CadPoint(
      name: 'গলার পাশ (Neck Side)',
      x: draft.neckWidth,
      y: 0,
    ),
    CadPoint(
      name: 'কাঁধের মাথা (Shoulder Tip)',
      x: draft.neckWidth + input.shoulder,
      y: draft.shoulderDropBack,
    ),
    CadPoint(
      name: 'বুকের রেখা কেন্দ্র (Bust Line CB)',
      x: 0,
      y: draft.armholeDepth,
    ),
    CadPoint(
      name: 'বুকের পাশ (Bust Side)',
      x: draft.halfBust,
      y: draft.armholeDepth,
    ),
    CadPoint(
      name: 'কোমরের কেন্দ্র (Waist CB)',
      x: 0,
      y: input.backLength,
    ),
    CadPoint(
      name: 'কোমরের পাশ (Waist Side)',
      x: draft.halfWaist,
      y: input.backLength,
    ),
    CadPoint(
      name: 'পেছনের গলার গভীরতা (Back Neck Depth)',
      x: 0,
      y: draft.backNeckDepth,
    ),
    CadPoint(
      name: 'সামনের গলার গভীরতা (Front Neck Depth)',
      x: 0,
      y: draft.frontNeckDepth,
    ),
  ];
}

/// গ্রেড রুল (Grade Rule) — একটা পয়েন্ট প্রতি সাইজে X/Y-তে কত বাড়ে।
class CadGradeRule {
  /// কোন পয়েন্টের নিয়ম, যেমন 'বুকের পাশ (Bust Side)'।
  final String pointName;

  /// X-তে প্রতি সাইজে পরিবর্তন (ইঞ্চি)।
  final double dxPerSize;

  /// Y-তে প্রতি সাইজে পরিবর্তন (ইঞ্চি)।
  final double dyPerSize;

  const CadGradeRule({
    required this.pointName,
    required this.dxPerSize,
    required this.dyPerSize,
  });
}

/// CAD গ্রেড রুল টেবিল — বেস সাইজ M থেকে প্রতি সাইজের ধাপ।
///
/// পরিধি প্রতি সাইজে +২" বাড়ে বলে অর্ধ-শরীরের পাশের পয়েন্ট X-তে
/// +১" বাড়ে; গলার প্রস্থ +০.১২৫", কাঁধ +০.২৫", আর্মহোলের গভীরতা
/// +০.২৫", পেছনের দৈর্ঘ্য +০.৫" — লেভেল ৮-এর অ্যাডভান্সড গ্রেডিংয়ের
/// সঙ্গে মিলিয়ে লেখা। নিতম্বের পাশের পয়েন্ট এখানে নেই — এই অ্যাপের
/// বডিস ব্লকে নিতম্বের রেখার Y (কোমর থেকে কত নিচে) ঠিক করা নেই,
/// তাই তার গ্রেড রুলও লেখা হয়নি; বুক-কোমরের পয়েন্ট দিয়েই অনুশীলন।
const List<CadGradeRule> cadGradeRuleTable = [
  CadGradeRule(
    pointName: 'বুকের পাশ (Bust Side)',
    dxPerSize: 1.0,
    dyPerSize: 0.25,
  ),
  CadGradeRule(
    pointName: 'কোমরের পাশ (Waist Side)',
    dxPerSize: 1.0,
    dyPerSize: 0.5,
  ),
  CadGradeRule(
    pointName: 'গলার পাশ (Neck Side)',
    dxPerSize: 0.125,
    dyPerSize: 0,
  ),
  CadGradeRule(
    pointName: 'কাঁধের মাথা (Shoulder Tip)',
    dxPerSize: 0.25,
    dyPerSize: 0.25,
  ),
  CadGradeRule(
    pointName: 'কোমরের কেন্দ্র (Waist CB)',
    dxPerSize: 0,
    dyPerSize: 0.5,
  ),
];

/// গ্রেড রুল টেবিল দিয়ে [size]-এর পয়েন্ট বের করে।
///
/// উদাহরণ — বুকের পাশ (২১, ১১.৫): L (+১ ধাপ) → (২২, ১১.৭৫),
/// XL (+২ ধাপ) → (২৩, ১২), S (−১ ধাপ) → (২০, ১১.২৫)।
/// অজানা সাইজ দিলে [ArgumentError] ছোড়ে।
CadPoint gradeCadPoint(CadPoint point, CadGradeRule rule, String size) {
  final steps = advancedSizeSteps[size.toUpperCase()];
  if (steps == null) {
    throw ArgumentError('অজানা সাইজ: $size — S, M, L, XL বা XXL দিন।');
  }
  return CadPoint(
    name: point.name,
    x: point.x + rule.dxPerSize * steps,
    y: point.y + rule.dyPerSize * steps,
  );
}

/// টলারেন্স (Tolerance) যাচাই — মাপা মাপ স্পেকের মধ্যে আছে কি না।
///
/// স্পেক ৩৮", টলারেন্স ±০.৫" হলে ৩৭.৫" থেকে ৩৮.৫" পর্যন্ত চলে:
/// ৩৮.৪" চলে, ৩৮.৭" চলে না।
bool withinTolerance(double measured, double spec, double tolerance) {
  if (tolerance < 0) {
    throw ArgumentError('টলারেন্স ০-এর কম হতে পারে না।');
  }
  return (measured - spec).abs() <= tolerance;
}

/// মার্কারের অপচয় (%) = ১০০ − এফিশিয়েন্সি।
///
/// এফিশিয়েন্সি ৮০% হলে অপচয় ২০% — ১০০ ভাগ কাপড়ের ২০ ভাগ নষ্ট হয়।
double wastePercent(double efficiency) {
  if (efficiency < 0 || efficiency > 100) {
    throw ArgumentError('এফিশিয়েন্সি ০ থেকে ১০০-এর মধ্যে হতে হবে।');
  }
  return 100 - efficiency;
}

/// এফিশিয়েন্সি বাড়লে কত বর্গ ইঞ্চি কাপড় বাঁচে।
///
/// মার্কারের ক্ষেত্রফল = টুকরোর ক্ষেত্রফল ÷ এফিশিয়েন্সি।
/// টুকরো ১২০০ বর্গ ইঞ্চি, এফিশিয়েন্সি ৭০% থেকে ৮৫% হলে:
/// মার্কার ১৭১৪.২৯ থেকে ১৪১১.৭৬ — বাঁচে ৩০২.৫২ বর্গ ইঞ্চি।
double savedFabricArea(
  double patternArea,
  double efficiencyBefore,
  double efficiencyAfter,
) {
  if (patternArea <= 0) {
    throw ArgumentError('টুকরোর ক্ষেত্রফল ০-এর বেশি হতে হবে।');
  }
  if (efficiencyBefore <= 0 ||
      efficiencyBefore > 100 ||
      efficiencyAfter <= 0 ||
      efficiencyAfter > 100) {
    throw ArgumentError('এফিশিয়েন্সি ০ থেকে ১০০-এর মধ্যে হতে হবে।');
  }
  final markerBefore = patternArea / (efficiencyBefore / 100);
  final markerAfter = patternArea / (efficiencyAfter / 100);
  return markerBefore - markerAfter;
}

/// এফিশিয়েন্সি বাড়লে কাপড়ের দৈর্ঘ্যে কত বাঁচে (ইঞ্চিতে)।
///
/// বাঁচা ক্ষেত্রফল ÷ কাপড়ের প্রস্থ। টুকরো ১২০০ বর্গ ইঞ্চি, ৭০% থেকে
/// ৮৫%, কাপড় ৬০" চওড়া হলে বাঁচে ৩০২.৫২ ÷ ৬০ = ৫.০৪" প্রতি মার্কারে।
double savedFabricLength(
  double patternArea,
  double efficiencyBefore,
  double efficiencyAfter,
  double fabricWidth,
) {
  if (fabricWidth <= 0) {
    throw ArgumentError('কাপড়ের প্রস্থ ০-এর বেশি হতে হবে।');
  }
  return savedFabricArea(patternArea, efficiencyBefore, efficiencyAfter) /
      fabricWidth;
}

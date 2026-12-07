library;
/// অ্যাডভান্সড ড্রাফটিং (Advanced Drafting) — সব মাপ ইঞ্চিতে।
///
/// উৎস:
/// - Winifred Aldrich, *Metric Pattern Cutting for Women's Wear*
///   (ডার্ট ম্যানিপুলেশন, প্রিন্সেস সিম, কলার ও হাতার ভ্যারিয়েশন,
///   প্লিট ও গ্যাদার, গ্রেডিং পদ্ধতি)।
/// - প্রচলিত ড্রাফটিং নিয়ম (SewGuide / Textile Learner): নাইফ প্লিটে
///   কাপড় = তৈরি প্রস্থ × ৩, গ্যাদারে ২–২.৫ গুণ; সঙ্কোচনের কাটা দৈর্ঘ্য
///   = তৈরি দৈর্ঘ্য ÷ (১ − সঙ্কোচন%); মার্কার এফিশিয়েন্সি =
///   প্যাটার্নের ক্ষেত্রফল ÷ মার্কারের ক্ষেত্রফল × ১০০।
///
/// এগুলো নতুনদের জন্য সরলীকৃত স্ট্যান্ডার্ড নিয়ম — ফ্যাক্টরির
/// বায়ার স্পেসিফিকেশন আলাদা হলে সেটাই চূড়ান্ত।

// ---------------------------------------------------------------------------
// ডার্ট ম্যানিপুলেশন (Dart Manipulation)
// ---------------------------------------------------------------------------

/// কোমরের চাপ (Waist Suppression) = অর্ধ-বুক − অর্ধ-কোমর।
///
/// বুক ৩৮, কোমর ৩০ হলে অর্ধ-বুক ২১, অর্ধ-কোমর ১৬ — চাপ ৫"।
/// এই ৫"-ই ডার্ট আর পাশের সেলাইয়ে ভাগ হয়ে যায়।
double waistSuppression(double halfBust, double halfWaist) {
  if (halfBust <= 0 || halfWaist <= 0) {
    throw ArgumentError('অর্ধ-বুক ও অর্ধ-কোমর ০-এর বেশি হতে হবে।');
  }
  if (halfWaist >= halfBust) {
    throw ArgumentError('অর্ধ-কোমর অর্ধ-বুকের চেয়ে ছোট হতে হবে।');
  }
  return halfBust - halfWaist;
}

/// কোমরের চাপের ভাগ — সামনের ডার্ট ৪০%, পেছনের ডার্ট ৬০%।
///
/// চাপ ৫" হলে সামনের ডার্ট ২", পেছনের ডার্ট ৩" — যোগফল ৫"।
/// ডার্ট সরালেও (Manipulation) মোট চাপ একই থাকে, শুধু জায়গা বদলায়।
({double frontDart, double backDart}) splitWaistDart(double suppression) {
  if (suppression <= 0) {
    throw ArgumentError('কোমরের চাপ ০-এর বেশি হতে হবে।');
  }
  return (frontDart: suppression * 0.4, backDart: suppression * 0.6);
}

// ---------------------------------------------------------------------------
// কলারের ভ্যারিয়েশন (Collar Variations)
// ---------------------------------------------------------------------------

/// কলারের ধরন।
enum CollarType {
  /// শার্ট কলার — লম্বা, ভাঁজ হয়।
  shirt,

  /// পিটার প্যান কলার — গোল, ছোট।
  peterPan,

  /// স্ট্যান্ড / ম্যান্ডারিন কলার — খাড়া, গলায় লেগে থাকে।
  stand,

  /// শাল কলার — চওড়া ভাঁজ, জ্যাকেটে ব্যবহার হয়।
  shawl,
}

/// কলারের হিসাব — দৈর্ঘ্য ও প্রস্থ/উচ্চতা, ইঞ্চিতে।
class CollarDraft {
  /// কলারের দৈর্ঘ্য।
  final double length;

  /// কলারের প্রস্থ (শার্ট/পিটার প্যান/শাল) বা উচ্চতা (স্ট্যান্ড)।
  final double width;

  const CollarDraft({required this.length, required this.width});
}

/// গলার মাপ থেকে কলারের ধরন অনুযায়ী দৈর্ঘ্য ও প্রস্থ বের করে।
///
/// গলা ১৫" হলে: শার্ট কলার ১৬" × ৩.৫", পিটার প্যান ১৬" × ২",
/// স্ট্যান্ড কলার ১৫.৫" × ১.৫", শাল কলার ১৬" × ৩.৫"।
CollarDraft calculateCollar(double neck, CollarType type) {
  if (neck <= 0) {
    throw ArgumentError('গলার মাপ ০-এর বেশি হতে হবে।');
  }
  return switch (type) {
    CollarType.shirt => CollarDraft(length: neck + 1, width: 3.5),
    CollarType.peterPan => CollarDraft(length: neck + 1, width: 2),
    CollarType.stand => CollarDraft(length: neck + 0.5, width: 1.5),
    CollarType.shawl => CollarDraft(length: neck + 1, width: 3.5),
  };
}

// ---------------------------------------------------------------------------
// হাতার ভ্যারিয়েশন (Sleeve Variations)
// ---------------------------------------------------------------------------

/// হাতার ধরন।
enum SleeveType {
  /// সাধারণ হাতা।
  basic,

  /// পাফ হাতা — ক্যাপ উঁচু, কাপড় বেশি, কাঁধে ফুলে থাকে।
  puff,

  /// বেল হাতা — নিচের দিকে ঘণ্টার মতো ছড়ানো।
  bell,

  /// রাগলান হাতা — কাঁধের সেলাই গলা থেকে শুরু হয়।
  raglan,
}

/// হাতার ভ্যারিয়েশনের হিসাব — সব ইঞ্চিতে।
class SleeveVariation {
  /// ক্যাপের উচ্চতা।
  final double capHeight;

  /// হাতার প্রস্থ (বাইসেপ)।
  final double sleeveWidth;

  /// কাফ / হাতার মুখের প্রস্থ।
  final double cuffWidth;

  const SleeveVariation({
    required this.capHeight,
    required this.sleeveWidth,
    required this.cuffWidth,
  });
}

/// আর্মহোলের পরিধি থেকে হাতার ধরন অনুযায়ী হিসাব বের করে।
///
/// আর্মহোল ১৮" হলে সাধারণ হাতা: ক্যাপ ৪.৫", প্রস্থ ১০", কাফ ৬"।
/// পাফ হাতা: ক্যাপ ৬" (৪.৫ + ১.৫), প্রস্থ ১৩" (১০ + ৩)।
/// বেল হাতা: কাফ = বাইসেপ × ১.৫ = ১৫"। রাগলান: ক্যাপ সাধারণের মতো,
/// তবে কাঁধের সেলাই গলা থেকে শুরু হয় বলে আর্মহোলের হিসাব আলাদা —
/// এখানে সাধারণ ক্যাপের মানই দেওয়া হয়।
SleeveVariation calculateSleeveVariation(double armholeCirc, SleeveType type) {
  if (armholeCirc <= 0) {
    throw ArgumentError('আর্মহোলের পরিধি ০-এর বেশি হতে হবে।');
  }
  final capHeight = armholeCirc / 4;
  final sleeveWidth = armholeCirc / 2 + 1;
  final cuffWidth = sleeveWidth - 4 < 5 ? 5.0 : sleeveWidth - 4;
  return switch (type) {
    SleeveType.basic => SleeveVariation(
      capHeight: capHeight,
      sleeveWidth: sleeveWidth,
      cuffWidth: cuffWidth,
    ),
    SleeveType.puff => SleeveVariation(
      capHeight: capHeight + 1.5,
      sleeveWidth: sleeveWidth + 3,
      cuffWidth: cuffWidth,
    ),
    SleeveType.bell => SleeveVariation(
      capHeight: capHeight,
      sleeveWidth: sleeveWidth,
      cuffWidth: sleeveWidth * 1.5,
    ),
    SleeveType.raglan => SleeveVariation(
      capHeight: capHeight,
      sleeveWidth: sleeveWidth,
      cuffWidth: cuffWidth,
    ),
  };
}

// ---------------------------------------------------------------------------
// ইয়োক (Yoke)
// ---------------------------------------------------------------------------

/// শার্টের ইয়োকের গভীরতা = পেছনের দৈর্ঘ্য ÷ ৪।
///
/// পেছনের দৈর্ঘ্য ১৬" হলে ইয়োক ৪" গভীর হয়।
double yokeDepth(double backLength) {
  if (backLength <= 0) {
    throw ArgumentError('পেছনের দৈর্ঘ্য ০-এর বেশি হতে হবে।');
  }
  return backLength / 4;
}

// ---------------------------------------------------------------------------
// প্লিট ও গ্যাদার (Pleats & Gathers)
// ---------------------------------------------------------------------------

/// প্লিটের ধরন।
enum PleatType {
  /// নাইফ প্লিট — একদিকে ভাঁজ, কাপড় = তৈরি প্রস্থ × ৩।
  knife,

  /// বক্স প্লিট — দুই দিকে ভাঁজ, কাপড় = তৈরি প্রস্থ × ৩।
  box,

  /// গ্যাদার — কুঁচি, কাপড় = তৈরি প্রস্থ × অনুপাত (২–২.৫)।
  gather,
}

/// প্লিট বা গ্যাদারের জন্য কত কাপড় (প্রস্থ) লাগবে বের করে।
///
/// তৈরি প্রস্থ ২০" হলে নাইফ প্লিটে ৬০", বক্স প্লিটে ৬০",
/// গ্যাদারে ২.৫ গুণে ৫০" আর ২ গুণে ৪০" কাপড় লাগে।
double pleatFabricNeeded(
  double finishedWidth,
  PleatType type, {
  double gatherRatio = 2.5,
}) {
  if (finishedWidth <= 0) {
    throw ArgumentError('তৈরি প্রস্থ ০-এর বেশি হতে হবে।');
  }
  return switch (type) {
    PleatType.knife => finishedWidth * 3,
    PleatType.box => finishedWidth * 3,
    PleatType.gather => () {
      if (gatherRatio < 1.5 || gatherRatio > 3) {
        throw ArgumentError('গ্যাদারের অনুপাত ১.৫ থেকে ৩-এর মধ্যে হতে হবে।');
      }
      return finishedWidth * gatherRatio;
    }(),
  };
}

// ---------------------------------------------------------------------------
// সঙ্কোচন (Shrinkage)
// ---------------------------------------------------------------------------

/// সঙ্কোচনের হার (%) = (ধোয়ার আগে − ধোয়ার পরে) ÷ ধোয়ার আগে × ১০০।
///
/// ১০০ সেমি কাপড় ধুয়ে ৯৭ সেমি হলে সঙ্কোচন ৩%।
double shrinkagePercent(double beforeWash, double afterWash) {
  if (beforeWash <= 0 || afterWash <= 0) {
    throw ArgumentError('দৈর্ঘ্য ০-এর বেশি হতে হবে।');
  }
  if (afterWash > beforeWash) {
    throw ArgumentError('ধোয়ার পরের দৈর্ঘ্য আগের চেয়ে বড় হতে পারে না।');
  }
  return (beforeWash - afterWash) / beforeWash * 100;
}

/// সঙ্কোচন সহ্য করে তৈরি মাপ পেতে কত লম্বা করে কাটতে হবে।
///
/// কাটা দৈর্ঘ্য = তৈরি দৈর্ঘ্য ÷ (১ − সঙ্কোচন%)।
/// তৈরি ৩০", সঙ্কোচন ৩% হলে কাটতে হবে ৩০ ÷ ০.৯৭ = ৩০.৯৩"।
double cutLengthWithShrinkage(double finishedLength, double shrinkagePct) {
  if (finishedLength <= 0) {
    throw ArgumentError('তৈরি দৈর্ঘ্য ০-এর বেশি হতে হবে।');
  }
  if (shrinkagePct < 0 || shrinkagePct >= 100) {
    throw ArgumentError('সঙ্কোচনের হার ০ থেকে ১০০-এর মধ্যে হতে হবে।');
  }
  return finishedLength / (1 - shrinkagePct / 100);
}

// ---------------------------------------------------------------------------
// মার্কার এফিশিয়েন্সি (Marker Efficiency)
// ---------------------------------------------------------------------------

/// মার্কার এফিশিয়েন্সি (%) =
/// প্যাটার্নের টুকরোগুলোর মোট ক্ষেত্রফল ÷ মার্কারের ক্ষেত্রফল × ১০০।
///
/// টুকরো ১২০০ বর্গ ইঞ্চি, মার্কার ১৫০০ বর্গ ইঞ্চি হলে এফিশিয়েন্সি ৮০% —
/// বাকি ২০% কাপড় নষ্ট হয়।
double markerEfficiency(double patternArea, double markerArea) {
  if (patternArea <= 0 || markerArea <= 0) {
    throw ArgumentError('ক্ষেত্রফল ০-এর বেশি হতে হবে।');
  }
  if (patternArea > markerArea) {
    throw ArgumentError('প্যাটার্নের ক্ষেত্রফল মার্কারের চেয়ে বড় হতে পারে না।');
  }
  return patternArea / markerArea * 100;
}

/// লক্ষ্য এফিশিয়েন্সিতে পৌঁছতে মার্কার কত বড় হতে হবে।
///
/// টুকরো ১২০০ বর্গ ইঞ্চি, লক্ষ্য ৮০% হলে মার্কার হবে ১৫০০ বর্গ ইঞ্চি।
double markerAreaForEfficiency(double patternArea, double targetPercent) {
  if (patternArea <= 0) {
    throw ArgumentError('ক্ষেত্রফল ০-এর বেশি হতে হবে।');
  }
  if (targetPercent <= 0 || targetPercent > 100) {
    throw ArgumentError('লক্ষ্য এফিশিয়েন্সি ০ থেকে ১০০-এর মধ্যে হতে হবে।');
  }
  return patternArea / (targetPercent / 100);
}

// ---------------------------------------------------------------------------
// অ্যাডভান্সড গ্রেডিং (Advanced Grading — Point Grading)
// ---------------------------------------------------------------------------

/// অ্যাডভান্সড গ্রেডিংয়ের বেস মাপ — সব ইঞ্চিতে।
class AdvancedGradingBase {
  /// গলার প্রস্থ (Neck Width)।
  final double neckWidth;

  /// কাঁধের দৈর্ঘ্য (Shoulder Length)।
  final double shoulderLength;

  /// আর্মহোলের গভীরতা (Armhole Depth)।
  final double armholeDepth;

  /// পেছনের দৈর্ঘ্য (Back Length)।
  final double backLength;

  const AdvancedGradingBase({
    required this.neckWidth,
    required this.shoulderLength,
    required this.armholeDepth,
    required this.backLength,
  });
}

/// বেস সাইজ M — বুক ৩৮"-এর বডিস ব্লকের পয়েন্টগুলো।
const AdvancedGradingBase advancedBaseM = AdvancedGradingBase(
  neckWidth: 2.5,
  shoulderLength: 5,
  armholeDepth: 11.5,
  backLength: 16,
);

/// প্রতি সাইজে প্রতিটি পয়েন্ট কত বাড়ে (ইঞ্চিতে) — গ্রেড রুল।
const AdvancedGradingBase advancedGradeStep = AdvancedGradingBase(
  neckWidth: 0.125,
  shoulderLength: 0.25,
  armholeDepth: 0.25,
  backLength: 0.5,
);

/// সাইজের ধাপ: S = −১, M = ০, L = +১, XL = +২, XXL = +৩।
const Map<String, int> advancedSizeSteps = {
  'S': -1,
  'M': 0,
  'L': 1,
  'XL': 2,
  'XXL': 3,
};

/// বেস মাপ থেকে [size]-এর পয়েন্ট-গ্রেড করা মাপ বের করে।
///
/// M বেস: গলার প্রস্থ ২.৫, কাঁধ ৫, আর্মহোলের গভীরতা ১১.৫, দৈর্ঘ্য ১৬।
/// L (+১ ধাপ): ২.৬২৫, ৫.২৫, ১১.৭৫, ১৬.৫। XL (+২ ধাপ): ২.৭৫, ৫.৫, ১২, ১৭।
AdvancedGradingBase gradeAdvanced(AdvancedGradingBase base, String size) {
  final steps = advancedSizeSteps[size.toUpperCase()];
  if (steps == null) {
    throw ArgumentError('অজানা সাইজ: $size — S, M, L, XL বা XXL দিন।');
  }
  return AdvancedGradingBase(
    neckWidth: base.neckWidth + advancedGradeStep.neckWidth * steps,
    shoulderLength:
        base.shoulderLength + advancedGradeStep.shoulderLength * steps,
    armholeDepth: base.armholeDepth + advancedGradeStep.armholeDepth * steps,
    backLength: base.backLength + advancedGradeStep.backLength * steps,
  );
}

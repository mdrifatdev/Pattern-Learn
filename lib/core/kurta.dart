library;
/// কুর্তা / পাঞ্জাবি ও জ্যাকেটের ড্রাফট — বডিস ব্লকের ওপর ভিত্তি করে,
/// সব মাপ ইঞ্চিতে।
///
/// উৎস:
/// - Winifred Aldrich, *Metric Pattern Cutting for Women's Wear* ও
///   *Metric Pattern Cutting for Menswear* (বডিস ব্লক থেকে লম্বা
///   পোশাকের রূপান্তর)।
/// - প্রচলিত কুর্তা ড্রাফটিং: বডিস ব্লকের ইজ়ের চেয়ে ঢিলে ইজ়
///   (বুকে মোট ৫", কোমরে ৩", নিতম্বে ৫"), গলা গভীর, পাশে চেরা (Slit)।
/// - জ্যাকেট: বডিস ব্লকে মোট ৬" ইজ়, শোল্ডার প্যাডের জন্য কাঁধে ০.৫"
///   বাড়তি, ল্যাপেল (Lapel) প্রস্থ ৩.৫" — নতুনদের জন্য সরলীকৃত পদ্ধতি।

/// কুর্তা / পাঞ্জাবির ইনপুট — সব ইঞ্চিতে।
class KurtaInput {
  /// বুকের পরিধি (Chest)।
  final double chest;

  /// কোমরের পরিধি (Waist)।
  final double waist;

  /// নিতম্বের পরিধি (Hip)।
  final double hip;

  /// কুর্তার দৈর্ঘ্য (Kurta Length) — কাঁধ থেকে নিচ পর্যন্ত।
  final double length;

  /// গলার পরিধি (Neck)।
  final double neck;

  const KurtaInput({
    required this.chest,
    required this.waist,
    required this.hip,
    required this.length,
    required this.neck,
  });
}

/// কুর্তা ড্রাফটের হিসাব করা পয়েন্টগুলো — সব ইঞ্চিতে, অর্ধ-শরীরের মাপ।
class KurtaDraft {
  /// অর্ধ-বুক = বুক/২ + ২.৫" (মোট ইজ় ৫"-এর অর্ধেক)।
  final double halfChest;

  /// অর্ধ-কোমর = কোমর/২ + ১.৫" (মোট ইজ় ৩"-এর অর্ধেক)।
  final double halfWaist;

  /// অর্ধ-নিতম্ব = নিতম্ব/২ + ২.৫" (মোট ইজ় ৫"-এর অর্ধেক)।
  final double halfHip;

  /// গলার প্রস্থ = গলা/৬।
  final double neckWidth;

  /// সামনের গলার গভীরতা = গলা/৬ + ১.৫" (শার্টের চেয়ে গভীর)।
  final double frontNeckDepth;

  /// পেছনের গলার গভীরতা — স্থির ০.৭৫"।
  final double backNeckDepth;

  /// পাশের চেরার (Side Slit) উচ্চতা — স্থির ১০"।
  final double sideSlit;

  /// প্ল্যাকেটের (Placket) দৈর্ঘ্য — স্থির ৮"।
  final double placketLength;

  const KurtaDraft({
    required this.halfChest,
    required this.halfWaist,
    required this.halfHip,
    required this.neckWidth,
    required this.frontNeckDepth,
    required this.backNeckDepth,
    required this.sideSlit,
    required this.placketLength,
  });
}

/// মাপ থেকে কুর্তার ড্রাফট হিসাব করে।
///
/// সব ইনপুট ০-এর বেশি হতে হবে; না হলে [ArgumentError] ছোড়ে।
KurtaDraft calculateKurta(KurtaInput input) {
  if (input.chest <= 0 ||
      input.waist <= 0 ||
      input.hip <= 0 ||
      input.length <= 0 ||
      input.neck <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  return KurtaDraft(
    halfChest: input.chest / 2 + 2.5,
    halfWaist: input.waist / 2 + 1.5,
    halfHip: input.hip / 2 + 2.5,
    neckWidth: input.neck / 6,
    frontNeckDepth: input.neck / 6 + 1.5,
    backNeckDepth: 0.75,
    sideSlit: 10,
    placketLength: 8,
  );
}

/// জ্যাকেটের ইনপুট — সব ইঞ্চিতে।
class JacketInput {
  /// বুকের পরিধি (Chest)।
  final double chest;

  /// কোমরের পরিধি (Waist)।
  final double waist;

  /// জ্যাকেটের দৈর্ঘ্য (Jacket Length) — কাঁধ থেকে নিচ পর্যন্ত।
  final double length;

  /// গলার পরিধি (Neck)।
  final double neck;

  const JacketInput({
    required this.chest,
    required this.waist,
    required this.length,
    required this.neck,
  });
}

/// জ্যাকেট ড্রাফটের হিসাব করা পয়েন্টগুলো — সব ইঞ্চিতে, অর্ধ-শরীরের মাপ।
class JacketDraft {
  /// অর্ধ-বুক = বুক/২ + ৩" (মোট ইজ় ৬"-এর অর্ধেক)।
  final double halfChest;

  /// অর্ধ-কোমর = কোমর/২ + ২" (মোট ইজ় ৪"-এর অর্ধেক)।
  final double halfWaist;

  /// গলার প্রস্থ = গলা/৬।
  final double neckWidth;

  /// ল্যাপেলের (Lapel) প্রস্থ — স্থির ৩.৫"।
  final double lapelWidth;

  /// শোল্ডার প্যাডের জন্য কাঁধে বাড়তি — স্থির ০.৫"।
  final double shoulderPad;

  const JacketDraft({
    required this.halfChest,
    required this.halfWaist,
    required this.neckWidth,
    required this.lapelWidth,
    required this.shoulderPad,
  });
}

/// মাপ থেকে জ্যাকেটের ড্রাফট হিসাব করে।
///
/// সব ইনপুট ০-এর বেশি হতে হবে; না হলে [ArgumentError] ছোড়ে।
JacketDraft calculateJacket(JacketInput input) {
  if (input.chest <= 0 ||
      input.waist <= 0 ||
      input.length <= 0 ||
      input.neck <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  return JacketDraft(
    halfChest: input.chest / 2 + 3,
    halfWaist: input.waist / 2 + 2,
    neckWidth: input.neck / 6,
    lapelWidth: 3.5,
    shoulderPad: 0.5,
  );
}

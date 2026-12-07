library;
/// স্কার্ট ও ড্রেসের ড্রাফট (Skirt & Dress Draft) — সব মাপ ইঞ্চিতে।
///
/// উৎস: Winifred Aldrich, *Metric Pattern Cutting for Women's Wear*
/// (স্ট্রেট স্কার্ট ও এ-লাইন স্কার্ট ব্লক); প্রচলিত স্কার্ট ড্রাফটিং
/// (কোয়ার্টার পদ্ধতি — কোমর/৪, নিতম্ব/৪)। ড্রেস = বডিস ব্লক +
/// স্কার্ট, কোমরে জোড়া। শিশুদের পোশাকে ইজ় বেশি আর বাড়তি
/// (Growth Allowance) রাখা হয়।

// ---------------------------------------------------------------------------
// স্কার্ট (Skirt)
// ---------------------------------------------------------------------------

/// স্কার্টের ইনপুট মাপ — সব ইঞ্চিতে।
class SkirtInput {
  /// কোমরের পরিধি (Waist)।
  final double waist;

  /// নিতম্বের পরিধি (Hip)।
  final double hip;

  /// স্কার্টের দৈর্ঘ্য (Length) — কোমর থেকে হাঁটু পর্যন্ত।
  final double length;

  const SkirtInput({
    required this.waist,
    required this.hip,
    required this.length,
  });
}

/// স্কার্টের ড্রাফট — কোয়ার্টার প্যানেলের (সামনে বা পেছনে) মাপ, ইঞ্চিতে।
class SkirtDraft {
  /// কোয়ার্টার কোমর = কোমর/৪ + ০.৫" (ইজ়)।
  final double quarterWaist;

  /// কোয়ার্টার নিতম্ব = নিতম্ব/৪ + ১" (ইজ়)।
  final double quarterHip;

  /// এ-লাইন হেমের প্রস্থ = কোয়ার্টার নিতম্ব + ৩" (ফ্লেয়ার)।
  final double aLineHem;

  /// প্রতি কোয়ার্টার প্যানেলে মোট ডার্টের মাপ = কোয়ার্টার নিতম্ব − কোয়ার্টার কোমর।
  final double dartIntake;

  /// প্রতি ডার্টের মাপ — মোট ডার্ট দুটি ডার্টে ভাগ হয়।
  final double dartEach;

  const SkirtDraft({
    required this.quarterWaist,
    required this.quarterHip,
    required this.aLineHem,
    required this.dartIntake,
    required this.dartEach,
  });
}

/// কোমর ৩০, নিতম্ব ৪০, দৈর্ঘ্য ২২ হলে: কোয়ার্টার কোমর ৮",
/// কোয়ার্টার নিতম্ব ১১", এ-লাইন হেম ১৪", ডার্ট মোট ৩" — দুটি ডার্টে
/// ১.৫" করে।
SkirtDraft calculateSkirt(SkirtInput input) {
  if (input.waist <= 0 || input.hip <= 0 || input.length <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  if (input.hip <= input.waist) {
    throw ArgumentError('নিতম্ব কোমরের চেয়ে বড় হতে হবে।');
  }
  final quarterWaist = input.waist / 4 + 0.5;
  final quarterHip = input.hip / 4 + 1;
  final dartIntake = quarterHip - quarterWaist;
  return SkirtDraft(
    quarterWaist: quarterWaist,
    quarterHip: quarterHip,
    aLineHem: quarterHip + 3,
    dartIntake: dartIntake,
    dartEach: dartIntake / 2,
  );
}

/// স্কার্টের ক্ষেত্রফল (বর্গ ইঞ্চি) — সামনে + পেছনে, ট্র্যাপিজয়েড পদ্ধতি।
///
/// প্রতি প্যানেল = দৈর্ঘ্য × (কোয়ার্টার কোমর + এ-লাইন হেম) ÷ ২;
/// দুই প্যানেল মিলে = দৈর্ঘ্য × (কোয়ার্টার কোমর + এ-লাইন হেম)।
/// দৈর্ঘ্য ২২, কোমর ৮, হেম ১৪ হলে ক্ষেত্রফল ৪৮৪ বর্গ ইঞ্চি।
double skirtArea(double length, double quarterWaist, double aLineHem) {
  if (length <= 0 || quarterWaist <= 0 || aLineHem <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  return length * (quarterWaist + aLineHem);
}

// ---------------------------------------------------------------------------
// ড্রেস (Dress)
// ---------------------------------------------------------------------------

/// ড্রেসের মোট দৈর্ঘ্য = বডিসের পেছনের দৈর্ঘ্য + স্কার্টের দৈর্ঘ্য।
///
/// পেছনের দৈর্ঘ্য ১৬" আর স্কার্ট ২২" হলে ড্রেস ৩৮" লম্বা হয়।
double dressLength(double backLength, double skirtLength) {
  if (backLength <= 0 || skirtLength <= 0) {
    throw ArgumentError('দৈর্ঘ্য ০-এর বেশি হতে হবে।');
  }
  return backLength + skirtLength;
}

// ---------------------------------------------------------------------------
// শিশুদের পোশাক (Baby & Kids Wear)
// ---------------------------------------------------------------------------

/// শিশুদের বুকে মোট ইজ় (Ease) ৫" — বড়দের ৪"-এর চেয়ে ১" বেশি,
/// কারণ শিশুরা দ্রুত বাড়ে আর ঢিলে পোশাকে আরাম পায়।
const double kidsChestEaseTotal = 5;

/// শিশুর অর্ধ-বুক = বুক/২ + ২.৫ (মোট ৫" ইজ়ের অর্ধেক)।
///
/// বুক ২৪" হলে অর্ধ-বুক ১৪.৫"।
double kidsHalfChest(double chest) {
  if (chest <= 0) {
    throw ArgumentError('বুকের মাপ ০-এর বেশি হতে হবে।');
  }
  return chest / 2 + kidsChestEaseTotal / 2;
}

/// শিশুর প্যাটার্নের দৈর্ঘ্য = শরীরের দৈর্ঘ্য + ২"
/// (১" বাড়তির জন্য + ১" বাড়তি হেম)।
///
/// শরীরের দৈর্ঘ্য ২০" হলে প্যাটার্ন ২২" লম্বা কাটুন।
double kidsPatternLength(double bodyLength) {
  if (bodyLength <= 0) {
    throw ArgumentError('শরীরের দৈর্ঘ্য ০-এর বেশি হতে হবে।');
  }
  return bodyLength + 2;
}

library;
/// প্যান্ট / ট্রাউজার ড্রাফট (Trouser Draft) — প্রতি পায়ের ড্রাফট, সব মাপ ইঞ্চিতে।
///
/// উৎস:
/// - Winifred Aldrich, *Metric Pattern Cutting for Menswear*
///   (পুরুষদের ট্রাউজার ব্লক পদ্ধতি)।
/// - প্রচলিত ট্রাউজার ড্রাফটিং (SewGuide / Textile Learner):
///   সামনের ফর্ক (Front Fork) = নিতম্ব/১২, পেছনের ফর্ক (Back Fork) =
///   নিতম্ব/৬; রাইজ (Rise) = নিতম্ব/৪ + ১; পেছনের রাইজ সামনের চেয়ে ২" বেশি।
///
/// এই অ্যাপে নতুনদের জন্য সরলীকৃত ব্লক: প্রতি পায়ের সামনের ও পেছনের
/// অংশ আলাদা করে হিসাব করা হয়। ফিটিং অনুযায়ী ইজ় ও ফর্ক বদলাতে হয়।

/// ট্রাউজারের ইনপুট মাপ — সব ইঞ্চিতে।
class TrouserInput {
  /// কোমরের পরিধি (Waist)।
  final double waist;

  /// নিতম্বের পরিধি (Hip)।
  final double hip;

  /// ইনসিম (Inseam) — কুঁচকি থেকে পায়ের তলা পর্যন্ত।
  final double inseam;

  /// আউটসিম / ট্রাউজারের দৈর্ঘ্য (Outseam) — কোমর থেকে পায়ের তলা পর্যন্ত।
  final double outseam;

  const TrouserInput({
    required this.waist,
    required this.hip,
    required this.inseam,
    required this.outseam,
  });
}

/// ট্রাউজার ড্রাফটের হিসাব করা পয়েন্টগুলো — সব ইঞ্চিতে, প্রতি পায়ের মাপ।
class TrouserDraft {
  /// সামনের নিতম্বের প্রস্থ = নিতম্ব/৪ + ০.৫" (ইজ়)।
  final double frontHipWidth;

  /// পেছনের নিতম্বের প্রস্থ = নিতম্ব/৪ + ১" (ইজ়)।
  final double backHipWidth;

  /// সামনের কোমরের প্রস্থ = কোমর/৪ + ০.৫" (ইজ়)।
  final double frontWaistWidth;

  /// পেছনের কোমরের প্রস্থ = কোমর/৪ + ১" (ইজ়)।
  final double backWaistWidth;

  /// সামনের রাইজ (Front Rise) = নিতম্ব/৪ + ১"।
  final double frontRise;

  /// পেছনের রাইজ (Back Rise) = সামনের রাইজ + ২"।
  final double backRise;

  /// সামনের ফর্ক (Front Fork) = নিতম্ব/১২ — কুঁচকির সামনের বাঁক।
  final double frontFork;

  /// পেছনের ফর্ক (Back Fork) = নিতম্ব/৬ — কুঁচকির পেছনের বাঁক।
  final double backFork;

  /// সামনের হাঁটুর প্রস্থ = নিতম্ব/৮।
  final double frontKneeWidth;

  /// পেছনের হাঁটুর প্রস্থ = নিতম্ব/৮ + ০.৫"।
  final double backKneeWidth;

  /// সামনের পায়ের তলার প্রস্থ = নিতম্ব/৮ − ০.২৫"।
  final double frontBottomWidth;

  /// পেছনের পায়ের তলার প্রস্থ = নিতম্ব/৮ + ০.২৫"।
  final double backBottomWidth;

  /// কোমর থেকে হাঁটুর দূরত্ব = সামনের রাইজ + ইনসিম/২।
  final double kneeFromWaist;

  const TrouserDraft({
    required this.frontHipWidth,
    required this.backHipWidth,
    required this.frontWaistWidth,
    required this.backWaistWidth,
    required this.frontRise,
    required this.backRise,
    required this.frontFork,
    required this.backFork,
    required this.frontKneeWidth,
    required this.backKneeWidth,
    required this.frontBottomWidth,
    required this.backBottomWidth,
    required this.kneeFromWaist,
  });
}

/// মাপ থেকে ট্রাউজারের ড্রাফট হিসাব করে।
///
/// সব ইনপুট ০-এর বেশি হতে হবে; না হলে [ArgumentError] ছোড়ে।
TrouserDraft calculateTrouser(TrouserInput input) {
  if (input.waist <= 0 ||
      input.hip <= 0 ||
      input.inseam <= 0 ||
      input.outseam <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  if (input.outseam <= input.inseam) {
    throw ArgumentError('আউটসিম (Outseam) ইনসিমের (Inseam) চেয়ে বড় হতে হবে।');
  }

  final frontHipWidth = input.hip / 4 + 0.5;
  final backHipWidth = input.hip / 4 + 1;
  final frontWaistWidth = input.waist / 4 + 0.5;
  final backWaistWidth = input.waist / 4 + 1;
  final frontRise = input.hip / 4 + 1;
  final backRise = frontRise + 2;
  final frontFork = input.hip / 12;
  final backFork = input.hip / 6;
  final frontKneeWidth = input.hip / 8;
  final backKneeWidth = input.hip / 8 + 0.5;
  final frontBottomWidth = input.hip / 8 - 0.25;
  final backBottomWidth = input.hip / 8 + 0.25;
  final kneeFromWaist = frontRise + input.inseam / 2;

  return TrouserDraft(
    frontHipWidth: frontHipWidth,
    backHipWidth: backHipWidth,
    frontWaistWidth: frontWaistWidth,
    backWaistWidth: backWaistWidth,
    frontRise: frontRise,
    backRise: backRise,
    frontFork: frontFork,
    backFork: backFork,
    frontKneeWidth: frontKneeWidth,
    backKneeWidth: backKneeWidth,
    frontBottomWidth: frontBottomWidth,
    backBottomWidth: backBottomWidth,
    kneeFromWaist: kneeFromWaist,
  );
}

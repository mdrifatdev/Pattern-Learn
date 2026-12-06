library;
/// বেসিক বডিস ব্লক (Basic Bodice Block) — অর্ধ-শরীরের ড্রাফট, সব মাপ ইঞ্চিতে।
///
/// উৎস:
/// - Winifred Aldrich, *Metric Pattern Cutting for Women's Wear*
///   (বডিস ব্লক পদ্ধতি, BurdaStyle PDF-এর মাধ্যমে)।
/// - SewShare, "How to Draft a Basic Bodice Block"
///   (আর্মহোল গভীরতা = বুক/৪ + ২)।
/// - ApparelSearch বডিস ব্লক উদাহরণ
///   (পেছনের ফ্রেম = কোয়ার্টার বাস্ট − ১ সেমি, সামনের ফ্রেম = কোয়ার্টার + ১ সেমি;
///   ইজ় (Ease): বুকে ৬ সেমি, কোমরে ৪ সেমি)।
///
/// এই অ্যাপে ইজ় (মোট পরিধিতে): বুক +৪", কোমর +২", নিতম্ব +৪"।
/// এগুলো নতুনদের জন্য প্রচলিত স্ট্যান্ডার্ড পদ্ধতি; পেশাদার প্যাটার্নে
/// ফিটিং অনুযায়ী ইজ় বদলাতে হয়।

/// বডিস ড্রাফটের ইনপুট মাপ — সব ইঞ্চিতে।
class BodiceInput {
  /// বুকের পরিধি (Chest)।
  final double chest;

  /// কোমরের পরিধি (Waist)।
  final double waist;

  /// নিতম্বের পরিধি (Hip)।
  final double hip;

  /// পেছনের দৈর্ঘ্য — ঘাড়ের গোড়া (Nape) থেকে কোমর পর্যন্ত।
  final double backLength;

  /// কাঁধের দৈর্ঘ্য (Shoulder)।
  final double shoulder;

  /// গলার পরিধি (Neck)।
  final double neck;

  const BodiceInput({
    required this.chest,
    required this.waist,
    required this.hip,
    required this.backLength,
    required this.shoulder,
    required this.neck,
  });
}

/// বডিস ড্রাফটের হিসাব করা পয়েন্টগুলো — সব ইঞ্চিতে, অর্ধ-শরীরের মাপ।
class BodiceDraft {
  /// অর্ধ-বুক: বুক/২ + ইজ় ২" (মোট ইজ় ৪"-এর অর্ধেক)।
  final double halfBust;

  /// অর্ধ-কোমর: কোমর/২ + ইজ় ১" (মোট ইজ় ২"-এর অর্ধেক)।
  final double halfWaist;

  /// অর্ধ-নিতম্ব: নিতম্ব/২ + ইজ় ২" (মোট ইজ় ৪"-এর অর্ধেক)।
  final double halfHip;

  /// আর্মহোল গভীরতা (Armhole Depth) = বুক/৪ + ২ — SewShare পদ্ধতি।
  final double armholeDepth;

  /// পেছনের ফ্রেম = কোয়ার্টার ড্রাফট বাস্ট − ০.৫"
  /// (ApparelSearch-এর −১ সেমি ≈ −০.৪"-এর কাছাকাছি, সরলীকৃত)।
  final double backFrame;

  /// সামনের ফ্রেম = কোয়ার্টার ড্রাফট বাস্ট + ০.৫" (+১ সেমি)।
  final double frontFrame;

  /// গলার প্রস্থ = গলা/৬।
  final double neckWidth;

  /// পেছনের গলার গভীরতা — স্থির ০.৭৫"।
  final double backNeckDepth;

  /// সামনের গলার গভীরতা = গলা/৬ + ১।
  final double frontNeckDepth;

  /// কোমরের চাপ (Waist Suppression) = অর্ধ-বুক − অর্ধ-কোমর।
  final double waistSuppression;

  /// পেছনের কাঁধের ঢাল (Shoulder Drop, Back) — স্থির ১.৫"।
  final double shoulderDropBack;

  /// সামনের কাঁধের ঢাল (Shoulder Drop, Front) — স্থির ১.৭৫"।
  final double shoulderDropFront;

  const BodiceDraft({
    required this.halfBust,
    required this.halfWaist,
    required this.halfHip,
    required this.armholeDepth,
    required this.backFrame,
    required this.frontFrame,
    required this.neckWidth,
    required this.backNeckDepth,
    required this.frontNeckDepth,
    required this.waistSuppression,
    required this.shoulderDropBack,
    required this.shoulderDropFront,
  });
}

/// মাপ থেকে বেসিক বডিস ব্লকের ড্রাফট হিসাব করে।
///
/// সব ইনপুট ০-এর বেশি হতে হবে; না হলে [ArgumentError] ছোড়ে।
BodiceDraft calculateBodice(BodiceInput input) {
  if (input.chest <= 0 ||
      input.waist <= 0 ||
      input.hip <= 0 ||
      input.backLength <= 0 ||
      input.shoulder <= 0 ||
      input.neck <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }

  // ইজ় (মোট পরিধিতে): বুক +৪", কোমর +২", নিতম্ব +৪"।
  final halfBust = input.chest / 2 + 2;
  final halfWaist = input.waist / 2 + 1;
  final halfHip = input.hip / 2 + 2;

  // আর্মহোল গভীরতা = বুক/৪ + ২ (SewShare)।
  final armholeDepth = input.chest / 4 + 2;

  // কোয়ার্টার ড্রাফট বাস্ট = (বুক + ইজ় ৪")/৪।
  final quarterDraftBust = (input.chest + 4) / 4;
  // ApparelSearch: পেছন = কোয়ার্টার − ১ সেমি, সামনে = কোয়ার্টার + ১ সেমি।
  final backFrame = quarterDraftBust - 0.5;
  final frontFrame = quarterDraftBust + 0.5;

  final neckWidth = input.neck / 6;
  const backNeckDepth = 0.75;
  final frontNeckDepth = input.neck / 6 + 1;

  final waistSuppression = halfBust - halfWaist;

  return BodiceDraft(
    halfBust: halfBust,
    halfWaist: halfWaist,
    halfHip: halfHip,
    armholeDepth: armholeDepth,
    backFrame: backFrame,
    frontFrame: frontFrame,
    neckWidth: neckWidth,
    backNeckDepth: backNeckDepth,
    frontNeckDepth: frontNeckDepth,
    waistSuppression: waistSuppression,
    shoulderDropBack: 1.5,
    shoulderDropFront: 1.75,
  );
}

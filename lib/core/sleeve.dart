library;
/// হাতার ড্রাফট (Sleeve Draft) — সব মাপ ইঞ্চিতে।
///
/// উৎস: Winifred Aldrich, *Metric Pattern Cutting for Women's Wear*
/// (বেসিক স্লিভ ব্লক পদ্ধতি); ক্যাপের উচ্চতা ও প্রস্থের অনুপাত
/// নতুনদের জন্য প্রচলিত স্ট্যান্ডার্ড সূত্র।
///
/// আর্মহোলের পরিধি থেকে আনুমানিক হিসাব — এটা শুধু ধারণার জন্য;
/// আসল আর্মহোল মেপে নেওয়াই সঠিক পদ্ধতি।

/// হাতার ইনপুট — সব ইঞ্চিতে।
class SleeveInput {
  /// আর্মহোলের পরিধি (Armhole Circ)। ডিফল্ট ১৮"।
  final double armholeCirc;

  /// হাতার দৈর্ঘ্য (Sleeve Length)। ডিফল্ট ২৪"।
  final double sleeveLength;

  const SleeveInput({this.armholeCirc = 18, this.sleeveLength = 24});
}

/// হাতার ড্রাফটের হিসাব করা পয়েন্টগুলো — সব ইঞ্চিতে।
class SleeveDraft {
  /// ক্যাপের উচ্চতা (Cap Height) = আর্মহোলের পরিধি/৪।
  final double capHeight;

  /// হাতার প্রস্থ (Sleeve Width) = আর্মহোলের পরিধি/২ + ১।
  final double sleeveWidth;

  /// বাইসেপের প্রস্থ (Bicep Width) — হাতার প্রস্থের সমান।
  final double bicepWidth;

  /// কাফের প্রস্থ (Cuff Width) = হাতার প্রস্থ − ৪ (কমপক্ষে ৫")।
  final double cuffWidth;

  const SleeveDraft({
    required this.capHeight,
    required this.sleeveWidth,
    required this.bicepWidth,
    required this.cuffWidth,
  });
}

/// হাতার ড্রাফট হিসাব করে।
///
/// আর্মহোলের পরিধি ও হাতার দৈর্ঘ্য ০-এর বেশি হতে হবে;
/// না হলে [ArgumentError] ছোড়ে।
SleeveDraft calculateSleeve(SleeveInput input) {
  if (input.armholeCirc <= 0 || input.sleeveLength <= 0) {
    throw ArgumentError('আর্মহোলের পরিধি ও হাতার দৈর্ঘ্য ০-এর বেশি হতে হবে।');
  }

  final capHeight = input.armholeCirc / 4;
  final sleeveWidth = input.armholeCirc / 2 + 1;
  // কাফের প্রস্থ হাতার প্রস্থের চেয়ে ৪" কম, তবে ৫"-এর কম নয়।
  final cuffWidth = sleeveWidth - 4 < 5 ? 5.0 : sleeveWidth - 4;

  return SleeveDraft(
    capHeight: capHeight,
    sleeveWidth: sleeveWidth,
    bicepWidth: sleeveWidth,
    cuffWidth: cuffWidth,
  );
}

/// বুকের মাপ থেকে আর্মহোলের পরিধির আনুমানিক হিসাব।
///
/// আর্মহোলের গভীরতা (বুক/৪ + ২) থেকে ধারণা করা হয় — এটা শুধু
/// মোটামুটি হিসাব (rough estimate); আসল আর্মহোল মেপে নিন।
double estimateArmholeCirc(double chest) {
  if (chest <= 0) {
    throw ArgumentError('বুকের মাপ ০-এর বেশি হতে হবে।');
  }
  return (chest / 4 + 2) * 1.6;
}

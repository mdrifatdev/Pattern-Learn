library;
/// সাইজ গ্রেডিং (Size Grading) — সব মাপ ইঞ্চিতে।
///
/// উৎস: Winifred Aldrich, *Metric Pattern Cutting for Women's Wear*
/// (গ্রেডিং পদ্ধতি); নতুনদের জন্য প্রচলিত স্ট্যান্ডার্ড গ্রেডিং
/// ইনক্রিমেন্ট — বেস সাইজ থেকে প্রতি সাইজে পরিধি ও দৈর্ঘ্যের পার্থক্য।

/// গ্রেডিংয়ের বেস মাপ — সব ইঞ্চিতে।
class GradingBase {
  /// বুকের পরিধি (Chest)।
  final double chest;

  /// কোমরের পরিধি (Waist)।
  final double waist;

  /// নিতম্বের পরিধি (Hip)।
  final double hip;

  /// পেছনের দৈর্ঘ্য (Back Length)।
  final double backLength;

  const GradingBase({
    required this.chest,
    required this.waist,
    required this.hip,
    required this.backLength,
  });
}

/// বেস সাইজ M — এই মাপ থেকেই বাকি সাইজগুলো গ্রেড করা হয়।
const GradingBase baseSizeM = GradingBase(
  chest: 38,
  waist: 30,
  hip: 40,
  backLength: 16,
);

/// গ্রেডিং ইনক্রিমেন্ট (পরিধি/দৈর্ঘ্য, ইঞ্চিতে) — সাইজ অনুযায়ী।
/// M বেস সাইজ, তাই M-এর ইনক্রিমেন্ট শূন্য।
const Map<String, GradingBase> sizeIncrements = {
  'S': GradingBase(chest: -2, waist: -2, hip: -2, backLength: -0.5),
  'M': GradingBase(chest: 0, waist: 0, hip: 0, backLength: 0),
  'L': GradingBase(chest: 2, waist: 2, hip: 2, backLength: 0.5),
  'XL': GradingBase(chest: 4, waist: 4, hip: 4, backLength: 1.0),
  'XXL': GradingBase(chest: 6, waist: 6, hip: 6, backLength: 1.5),
};

/// বেস মাপ থেকে [size]-এর গ্রেড করা মাপ বের করে।
///
/// সাইজ হতে হবে S, M, L, XL বা XXL-এর একটি; M বেস মাপ অপরিবর্তিত ফেরত দেয়।
/// অজানা সাইজ দিলে [ArgumentError] ছোড়ে।
GradingBase gradeFromBase(GradingBase base, String size) {
  final increment = sizeIncrements[size.toUpperCase()];
  if (increment == null) {
    throw ArgumentError('অজানা সাইজ: $size — S, M, L, XL বা XXL দিন।');
  }
  return GradingBase(
    chest: base.chest + increment.chest,
    waist: base.waist + increment.waist,
    hip: base.hip + increment.hip,
    backLength: base.backLength + increment.backLength,
  );
}

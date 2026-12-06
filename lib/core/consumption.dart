library;
/// কাপড়ের খরচ (Fabric Consumption) — নতুনদের জন্য সরলীকৃত
/// ক্ষেত্রফল (Area) পদ্ধতি, সব মাপ ইঞ্চিতে।
///
/// পদ্ধতি: পোশাকের প্রতিটি অংশের ক্ষেত্রফল (দৈর্ঘ্য × প্রস্থ) যোগ করে
/// মোট ক্ষেত্রফল বের করা হয়। কাপড়ের প্রস্থ দিয়ে ভাগ করলে কাপড়ের
/// দৈর্ঘ্য পাওয়া যায়। বাস্তবে টুকরোগুলো পুরো প্রস্থ জুড়ে লাগে না,
/// তাই লে-আউট দক্ষতা (Layout Efficiency) ৭৫% ধরা হয়, আর
/// কাটার ভুল ও সঙ্কোচনের (Shrinkage) জন্য ১০% বাড়তি (Waste) যোগ হয়।
///
/// এটি মার্কার-সঠিক হিসাব নয় — নতুনদের ধারণার জন্য, বায়ারের
/// মার্কার প্ল্যানই চূড়ান্ত হিসাব।

/// কাপড়ের খরচের হিসাবের ফলাফল।
class ConsumptionResult {
  /// মোট ক্ষেত্রফল (বর্গ ইঞ্চি)।
  final double totalAreaSqInch;

  /// কাপড়ের দৈর্ঘ্য (ইঞ্চিতে) — দক্ষতা ও বাড়তি সহ।
  final double lengthInches;

  /// কাপড়ের দৈর্ঘ্য (মিটারে)।
  final double lengthMetres;

  /// কাপড়ের দৈর্ঘ্য (গজে)।
  final double lengthYards;

  const ConsumptionResult({
    required this.totalAreaSqInch,
    required this.lengthInches,
    required this.lengthMetres,
    required this.lengthYards,
  });
}

/// লে-আউট দক্ষতা — টুকরোগুলো গড়ে কাপড়ের প্রস্থের ৭৫% ব্যবহার করে।
const double layoutEfficiency = 0.75;

/// কাটার ভুল ও সঙ্কোচনের জন্য বাড়তি — ১০%।
const double wasteFactor = 1.10;

/// ক্ষেত্রফল থেকে কাপড়ের খরচ হিসাব করে।
///
/// [areaSqInch] মোট ক্ষেত্রফল (বর্গ ইঞ্চি), [fabricWidth] কাপড়ের
/// প্রস্থ (ইঞ্চিতে, সাধারণত ৪৪")। দুটোই ০-এর বেশি হতে হবে।
ConsumptionResult calculateConsumption(double areaSqInch, double fabricWidth) {
  if (areaSqInch <= 0 || fabricWidth <= 0) {
    throw ArgumentError('ক্ষেত্রফল ও কাপড়ের প্রস্থ ০-এর বেশি হতে হবে।');
  }
  final lengthInches =
      areaSqInch / (fabricWidth * layoutEfficiency) * wasteFactor;
  return ConsumptionResult(
    totalAreaSqInch: areaSqInch,
    lengthInches: lengthInches,
    lengthMetres: lengthInches / 39.37,
    lengthYards: lengthInches / 36,
  );
}

/// শার্টের ক্ষেত্রফল — সামনে + পেছনে + ২ হাতা + কলার/প্ল্যাকেট (১০০ বর্গ ইঞ্চি)।
double shirtArea(double bodyLength, double halfBust, double sleeveLength, double sleeveWidth) {
  if (bodyLength <= 0 || halfBust <= 0 || sleeveLength <= 0 || sleeveWidth <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  return bodyLength * halfBust * 2 + sleeveLength * sleeveWidth * 2 + 100;
}

/// ট্রাউজারের ক্ষেত্রফল — সামনের পা + পেছনের পা (আউটসিম × প্রতিটি পায়ের প্রস্থ)।
double trouserArea(double outseam, double frontLegWidth, double backLegWidth) {
  if (outseam <= 0 || frontLegWidth <= 0 || backLegWidth <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  return outseam * (frontLegWidth + backLegWidth);
}

/// কুর্তার ক্ষেত্রফল — সামনে + পেছনে + ২ হাতা + প্ল্যাকেট/কলার (৮০ বর্গ ইঞ্চি)।
double kurtaArea(double length, double halfChest, double sleeveLength, double sleeveWidth) {
  if (length <= 0 || halfChest <= 0 || sleeveLength <= 0 || sleeveWidth <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  return length * halfChest * 2 + sleeveLength * sleeveWidth * 2 + 80;
}

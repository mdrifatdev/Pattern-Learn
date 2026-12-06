import 'bodice.dart';
import 'consumption.dart';
import 'kurta.dart';
import 'trouser.dart';

/// সংখ্যাকে পরিষ্কারভাবে দেখায় — পূর্ণসংখ্যা হলে দশমিক ছাড়া,
/// না হলে দশমিকের পর সর্বোচ্চ ২ ঘর পর্যন্ত।
String _fmt(double value) {
  if (value == value.truncateToDouble()) {
    return value.truncate().toString();
  }
  return value.toStringAsFixed(2);
}

/// বডিস ড্রাফটের শেয়ার-টেক্সট তৈরি করে — সাধারণ বাংলা লেখা,
/// শেষে "— PatternLearn"।
///
/// ইনপুট মাপ ও ড্রাফটের সব পয়েন্ট থাকে, যাতে অন্য কাউকে পাঠালে
/// পুরো ড্রাফটটা বোঝা যায়।
String buildDraftShareText(BodiceDraft draft, BodiceInput input) {
  final lines = <String>[
    'আমার বেসিক বডিস ব্লক (Basic Bodice Block) ড্রাফট',
    '',
    'মাপ (ইঞ্চিতে):',
    'বুক (Chest): ${_fmt(input.chest)}"',
    'কোমর (Waist): ${_fmt(input.waist)}"',
    'নিতম্ব (Hip): ${_fmt(input.hip)}"',
    'পেছনের দৈর্ঘ্য (Back Length): ${_fmt(input.backLength)}"',
    'কাঁধ (Shoulder): ${_fmt(input.shoulder)}"',
    'গলা (Neck): ${_fmt(input.neck)}"',
    '',
    'ড্রাফট (ইঞ্চিতে):',
    'অর্ধ-বুক (Half Bust): ${_fmt(draft.halfBust)}"',
    'অর্ধ-কোমর (Half Waist): ${_fmt(draft.halfWaist)}"',
    'অর্ধ-নিতম্ব (Half Hip): ${_fmt(draft.halfHip)}"',
    'আর্মহোলের গভীরতা (Armhole Depth): ${_fmt(draft.armholeDepth)}"',
    'পেছনের ফ্রেম (Back Frame): ${_fmt(draft.backFrame)}"',
    'সামনের ফ্রেম (Front Frame): ${_fmt(draft.frontFrame)}"',
    'গলার প্রস্থ (Neck Width): ${_fmt(draft.neckWidth)}"',
    'পেছনের গলার গভীরতা (Back Neck Depth): ${_fmt(draft.backNeckDepth)}"',
    'সামনের গলার গভীরতা (Front Neck Depth): ${_fmt(draft.frontNeckDepth)}"',
    'কোমরের চাপ (Waist Suppression): ${_fmt(draft.waistSuppression)}"',
    'পেছনের কাঁধের ঢাল (Shoulder Drop, Back): ${_fmt(draft.shoulderDropBack)}"',
    'সামনের কাঁধের ঢাল (Shoulder Drop, Front): ${_fmt(draft.shoulderDropFront)}"',
    '',
    '— PatternLearn',
  ];
  return lines.join('\n');
}

/// ট্রাউজার ড্রাফটের শেয়ার-টেক্সট তৈরি করে — সাধারণ বাংলা লেখা,
/// শেষে "— PatternLearn"।
String buildTrouserShareText(TrouserDraft draft, TrouserInput input) {
  final lines = <String>[
    'আমার ট্রাউজার (Trouser) ড্রাফট',
    '',
    'মাপ (ইঞ্চিতে):',
    'কোমর (Waist): ${_fmt(input.waist)}"',
    'নিতম্ব (Hip): ${_fmt(input.hip)}"',
    'ইনসিম (Inseam): ${_fmt(input.inseam)}"',
    'আউটসিম (Outseam): ${_fmt(input.outseam)}"',
    '',
    'ড্রাফট (ইঞ্চিতে):',
    'সামনের নিতম্বের প্রস্থ (Front Hip Width): ${_fmt(draft.frontHipWidth)}"',
    'পেছনের নিতম্বের প্রস্থ (Back Hip Width): ${_fmt(draft.backHipWidth)}"',
    'সামনের কোমরের প্রস্থ (Front Waist Width): ${_fmt(draft.frontWaistWidth)}"',
    'পেছনের কোমরের প্রস্থ (Back Waist Width): ${_fmt(draft.backWaistWidth)}"',
    'সামনের রাইজ (Front Rise): ${_fmt(draft.frontRise)}"',
    'পেছনের রাইজ (Back Rise): ${_fmt(draft.backRise)}"',
    'সামনের ফর্ক (Front Fork): ${_fmt(draft.frontFork)}"',
    'পেছনের ফর্ক (Back Fork): ${_fmt(draft.backFork)}"',
    'সামনের হাঁটুর প্রস্থ (Front Knee Width): ${_fmt(draft.frontKneeWidth)}"',
    'পেছনের হাঁটুর প্রস্থ (Back Knee Width): ${_fmt(draft.backKneeWidth)}"',
    'সামনের পায়ের তলার প্রস্থ (Front Bottom Width): ${_fmt(draft.frontBottomWidth)}"',
    'পেছনের পায়ের তলার প্রস্থ (Back Bottom Width): ${_fmt(draft.backBottomWidth)}"',
    'কোমর থেকে হাঁটুর দূরত্ব (Knee from Waist): ${_fmt(draft.kneeFromWaist)}"',
    '',
    '— PatternLearn',
  ];
  return lines.join('\n');
}

/// কুর্তা ড্রাফটের শেয়ার-টেক্সট তৈরি করে — সাধারণ বাংলা লেখা,
/// শেষে "— PatternLearn"।
String buildKurtaShareText(KurtaDraft draft, KurtaInput input) {
  final lines = <String>[
    'আমার কুর্তা (Kurta) ড্রাফট',
    '',
    'মাপ (ইঞ্চিতে):',
    'বুক (Chest): ${_fmt(input.chest)}"',
    'কোমর (Waist): ${_fmt(input.waist)}"',
    'নিতম্ব (Hip): ${_fmt(input.hip)}"',
    'দৈর্ঘ্য (Length): ${_fmt(input.length)}"',
    'গলা (Neck): ${_fmt(input.neck)}"',
    '',
    'ড্রাফট (ইঞ্চিতে):',
    'অর্ধ-বুক (Half Chest): ${_fmt(draft.halfChest)}"',
    'অর্ধ-কোমর (Half Waist): ${_fmt(draft.halfWaist)}"',
    'অর্ধ-নিতম্ব (Half Hip): ${_fmt(draft.halfHip)}"',
    'গলার প্রস্থ (Neck Width): ${_fmt(draft.neckWidth)}"',
    'সামনের গলার গভীরতা (Front Neck Depth): ${_fmt(draft.frontNeckDepth)}"',
    'পেছনের গলার গভীরতা (Back Neck Depth): ${_fmt(draft.backNeckDepth)}"',
    'পাশের চেরা (Side Slit): ${_fmt(draft.sideSlit)}"',
    'প্ল্যাকেটের দৈর্ঘ্য (Placket Length): ${_fmt(draft.placketLength)}"',
    '',
    '— PatternLearn',
  ];
  return lines.join('\n');
}

/// কাপড়ের খরচের শেয়ার-টেক্সট তৈরি করে — সাধারণ বাংলা লেখা,
/// শেষে "— PatternLearn"।
String buildConsumptionShareText(
  String garment,
  double fabricWidth,
  ConsumptionResult result,
) {
  final lines = <String>[
    'কাপড়ের খরচ (Fabric Consumption) — $garment',
    '',
    'কাপড়ের প্রস্থ (Fabric Width): ${_fmt(fabricWidth)}"',
    'মোট ক্ষেত্রফল (Total Area): ${_fmt(result.totalAreaSqInch)} বর্গ ইঞ্চি',
    '',
    'কাপড় লাগবে:',
    '${_fmt(result.lengthMetres)} মিটার (${_fmt(result.lengthYards)} গজ)',
    '',
    'ধারণা: লে-আউট দক্ষতা ৭৫%, কাটার ভুল ও সঙ্কোচনের জন্য ১০% বাড়তি ধরা হয়েছে।',
    '',
    '— PatternLearn',
  ];
  return lines.join('\n');
}

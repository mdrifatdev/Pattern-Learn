import 'bodice.dart';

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

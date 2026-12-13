library;

/// নতুন পোশাকের ড্রাফট (New Garment Drafting) — v1.7.0।
///
/// টি-শার্ট, পোলো শার্ট, হুডি আর জিন্স প্যান্ট — বাংলাদেশের
/// ফ্যাক্টরিতে সবচেয়ে বেশি তৈরি হওয়া চারটি পোশাক। সব মাপ ইঞ্চিতে,
/// M সাইজের উদাহরণ এই অ্যাপের আগের লেভেলগুলোর সঙ্গে মিলিয়ে:
/// বুক ৩৮", গলা ১৫", শরীরের দৈর্ঘ্য ২৮" (লেভেল ২/৩, শার্ট প্রজেক্ট),
/// কোমর ৩২", নিতম্ব ৪০", ইনসিম ৩০", আউটসিম ৪১" (লেভেল ৫,
/// প্যান্ট প্রজেক্ট)।
///
/// সূত্রগুলো আগের লেভেলগুলোরই: অর্ধ-বুক = বুক/২ + ২" (লেভেল ৩),
/// আর্মহোল গভীরতা = বুক/৪ + ২ (লেভেল ৩), গলার প্রস্থ = গলা/৬
/// (লেভেল ৩), হাতার প্রস্থ = আর্মহোল পরিধি/২ + ১ (লেভেল ৪),
/// নেকব্যান্ড = গলার খোলা × ০.৮৫ (v1.6.0 নিজে বানাও), ট্রাউজারের
/// রাইজ/ফর্ক (লেভেল ৫)। পোলোর প্ল্যাকেট ৮" কুর্তার প্ল্যাকেটের
/// (লেভেল ৬) সমান। নতুন সূত্র উদ্ভাবন করা হয়নি — হুডি আর জিন্সে
/// বাড়তি ইজ়/অংশগুলো পোশাকের ধরন অনুযায়ী ব্যাখ্যা করে দেওয়া।

import 'bodice.dart';
import 'diy.dart';
import 'sleeve.dart';
import 'trouser.dart';

/// টি-শার্ট / পোলো / হুডির শরীরের ড্রাফট — অর্ধ-শরীরের মাপ।
class TopDraft {
  /// অর্ধ-বুক = বুক/২ + ইজ়ের অর্ধেক।
  final double halfChest;

  /// আর্মহোল গভীরতা = বুক/৪ + ২ (লেভেল ৩)।
  final double armholeDepth;

  /// গলার প্রস্থ = গলা/৬ (লেভেল ৩)।
  final double neckWidth;

  /// সামনের গলার গভীরতা = গলা/৬ + ১ (লেভেল ৩)।
  final double frontNeckDepth;

  /// পেছনের গলার গভীরতা — স্থির ০.৭৫" (লেভেল ৩)।
  final double backNeckDepth;

  /// কাঁধের ঢাল (Shoulder Drop) — স্থির ১.৫" (লেভেল ৩, পেছনে)।
  final double shoulderDrop;

  /// হাতার প্রস্থ = আর্মহোল পরিধি/২ + ১ (লেভেল ৪)।
  final double sleeveWidth;

  /// হাতার ক্যাপের উচ্চতা (Cap Height) — লেভেল ৪-এর সূত্র।
  final double capHeight;

  const TopDraft({
    required this.halfChest,
    required this.armholeDepth,
    required this.neckWidth,
    required this.frontNeckDepth,
    required this.backNeckDepth,
    required this.shoulderDrop,
    required this.sleeveWidth,
    required this.capHeight,
  });
}

TopDraft _topDraft({
  required double chest,
  required double neck,
  required double sleeveLength,
  required double easeHalf,
}) {
  if (chest <= 0 || neck <= 0 || sleeveLength <= 0) {
    throw ArgumentError('সব মাপ ০-এর বেশি হতে হবে।');
  }
  final bodice = calculateBodice(
    BodiceInput(
      chest: chest,
      waist: chest - 8,
      hip: chest + 2,
      backLength: 16,
      shoulder: 5,
      neck: neck,
    ),
  );
  final sleeve = calculateSleeve(
    SleeveInput(
      armholeCirc: estimateArmholeCirc(chest),
      sleeveLength: sleeveLength,
    ),
  );
  return TopDraft(
    halfChest: chest / 2 + easeHalf,
    armholeDepth: bodice.armholeDepth,
    neckWidth: bodice.neckWidth,
    frontNeckDepth: bodice.frontNeckDepth,
    backNeckDepth: bodice.backNeckDepth,
    shoulderDrop: bodice.shoulderDropBack,
    sleeveWidth: sleeve.sleeveWidth,
    capHeight: sleeve.capHeight,
  );
}

/// টি-শার্টের ড্রাফট — মোট ইজ় ৪" (লেভেল ৩-এর বডিসের সমান)।
///
/// উদাহরণ M: বুক ৩৮", গলা ১৫", ছোট হাতা ১০" হলে অর্ধ-বুক ২১",
/// আর্মহোল গভীরতা ১১.৫", গলার প্রস্থ ২.৫", সামনের গলার গভীরতা ৩.৫"।
TopDraft calculateTshirt({
  required double chest,
  required double neck,
  required double sleeveLength,
}) {
  return _topDraft(
    chest: chest,
    neck: neck,
    sleeveLength: sleeveLength,
    easeHalf: 2,
  );
}

/// পোলো শার্টের ড্রাফট — শরীর টি-শার্টের মতোই, সঙ্গে কলার আর প্ল্যাকেট।
class PoloDraft {
  /// শরীরের ড্রাফট (টি-শার্টের সমান)।
  final TopDraft body;

  /// প্ল্যাকেটের দৈর্ঘ্য — ৮" (লেভেল ৬-এর কুর্তার প্ল্যাকেটের সমান)।
  final double placketLength;

  /// কলারের দৈর্ঘ্য = গলার মাপ + ১" (দুই প্রান্তে সিমের জন্য)।
  final double collarLength;

  const PoloDraft({
    required this.body,
    required this.placketLength,
    required this.collarLength,
  });
}

/// পোলো শার্টের ড্রাফট হিসাব করে।
///
/// উদাহরণ M: বুক ৩৮", গলা ১৫" হলে অর্ধ-বুক ২১", প্ল্যাকেট ৮",
/// কলার ১৫ + ১ = ১৬" লম্বা।
PoloDraft calculatePolo({
  required double chest,
  required double neck,
  required double sleeveLength,
}) {
  return PoloDraft(
    body: calculateTshirt(chest: chest, neck: neck, sleeveLength: sleeveLength),
    placketLength: 8,
    collarLength: neck + 1,
  );
}

/// হুডির ড্রাফট — শরীরে বাড়তি ইজ়, সঙ্গে হুড আর ক্যাঙ্গারু পকেট।
class HoodieDraft {
  /// শরীরের ড্রাফট — মোট ইজ় ৬" (টি-শার্টের চেয়ে ঢিলে)।
  final TopDraft body;

  /// হুডের উচ্চতা — গলার মাপের অর্ধেক + ৪"।
  final double hoodHeight;

  /// হুডের প্রস্থ — গলার প্রস্থের দ্বিগুণ + ৪"।
  final double hoodWidth;

  /// ক্যাঙ্গারু পকেটের প্রস্থ — অর্ধ-বুকের অর্ধেক।
  final double pocketWidth;

  /// ক্যাঙ্গারু পকেটের উচ্চতা — স্থির ৭"।
  final double pocketHeight;

  const HoodieDraft({
    required this.body,
    required this.hoodHeight,
    required this.hoodWidth,
    required this.pocketWidth,
    required this.pocketHeight,
  });
}

/// হুডির ড্রাফট হিসাব করে।
///
/// হুডি টি-শার্টের চেয়ে ঢিলে পরে — তাই মোট ইজ় ৬" (অর্ধেকে ৩"),
/// যাতে ভেতরে আরেকটা জামা পরা যায়। উদাহরণ M: বুক ৩৮", গলা ১৫"
/// হলে অর্ধ-বুক ২২", হুডের উচ্চতা ১৫/২ + ৪ = ১১.৫", হুডের প্রস্থ
/// ২.৫ × ২ + ৪ = ৯", পকেট ১১" × ৭"।
HoodieDraft calculateHoodie({
  required double chest,
  required double neck,
  required double sleeveLength,
}) {
  final body = _topDraft(
    chest: chest,
    neck: neck,
    sleeveLength: sleeveLength,
    easeHalf: 3,
  );
  return HoodieDraft(
    body: body,
    hoodHeight: neck / 2 + 4,
    hoodWidth: body.neckWidth * 2 + 4,
    pocketWidth: body.halfChest / 2,
    pocketHeight: 7,
  );
}

/// জিন্স প্যান্টের ড্রাফট — লেভেল ৫-এর ট্রাউজার ব্লকের ওপর জিন্সের অংশ।
class JeansDraft {
  /// ট্রাউজার ব্লকের ড্রাফট (লেভেল ৫)।
  final TrouserDraft trouser;

  /// ওয়েস্টব্যান্ডের দৈর্ঘ্য = কোমর + ২" (v1.6.0-এর ব্যান্ডের নিয়ম)।
  final double waistbandLength;

  /// সামনের পকেটের খোলার দৈর্ঘ্য — স্থির ৬"।
  final double frontPocketOpening;

  /// পেছনের পকেটের প্রস্থ — স্থির ৫.৫"।
  final double backPocketWidth;

  /// পেছনের পকেটের উচ্চতা — স্থির ৬"।
  final double backPocketHeight;

  /// ফ্লাইয়ের (Zip Fly) দৈর্ঘ্য = সামনের রাইজ − ১"।
  final double flyLength;

  const JeansDraft({
    required this.trouser,
    required this.waistbandLength,
    required this.frontPocketOpening,
    required this.backPocketWidth,
    required this.backPocketHeight,
    required this.flyLength,
  });
}

/// জিন্স প্যান্টের ড্রাফট হিসাব করে।
///
/// উদাহরণ M: কোমর ৩২", নিতম্ব ৪০", ইনসিম ৩০", আউটসিম ৪১" হলে
/// সামনের রাইজ ১১", পেছনের রাইজ ১৩", সামনের ফর্ক ৩.৩৩",
/// পেছনের ফর্ক ৬.৬৭", ওয়েস্টব্যান্ড ৩৪", ফ্লাই ১০"।
JeansDraft calculateJeans({
  required double waist,
  required double hip,
  required double inseam,
  required double outseam,
}) {
  final trouser = calculateTrouser(
    TrouserInput(waist: waist, hip: hip, inseam: inseam, outseam: outseam),
  );
  return JeansDraft(
    trouser: trouser,
    waistbandLength: waistbandStripLength(waist),
    frontPocketOpening: 6,
    backPocketWidth: 5.5,
    backPocketHeight: 6,
    flyLength: trouser.frontRise - 1,
  );
}

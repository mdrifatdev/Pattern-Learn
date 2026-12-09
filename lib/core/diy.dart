library;
/// নিজে বানাও (Nije Banao / DIY) — v1.6.0।
///
/// নিজের টি-শার্ট আর ইলাস্টিক-কোমরের প্যান্ট নিজে বানানোর হিসাব —
/// বিশুদ্ধ (Pure) লজিক, কোনো UI বা SharedPreferences এখানে নেই,
/// তাই ইউনিট টেস্টে সরাসরি যাচাই করা যায়।
///
/// উৎস (ইউটিউব-ভিত্তিক গবেষণা, টিউটোরিয়াল পাতা):
/// - Melly Sews, "How to Sew a T-shirt" — ভিডিও:
///   https://www.youtube.com/embed/B1jVRDy4jok — জার্সি নিট, কাঁধের
///   সেলাই স্ট্রেচ/জিগজ্যাগ, নেকব্যান্ড টেনে লাগানো, হাতা ফ্ল্যাট
///   লাগানো, বগল+পাশ একসঙ্গে সেলাই, হেম।
/// - Made Everyday, "5 Steps to the Basic Tee" — ৫ ধাপের বেসিক টি।
/// - Melly Sews, "Sew Pajama Pants" — ভিডিও:
///   https://www.youtube.com/embed/xDqyp1DcRR8 — ইলাস্টিক-কোমরের
///   পাজামা প্যান্ট, ক্যাসিংয়ে ইলাস্টিক ঢোকানো।
/// - Sewing Therapy, "Pyjama Pants" — ভিডিও:
///   https://www.youtube.com/embed/I_RZmhWVQX4
///
/// সংখ্যা এই অ্যাপের আগের লেভেলগুলোর সঙ্গে মিলিয়ে লেখা:
/// - সিম অ্যালাউয়েন্স সব ধারে ০.৫" আর হেম ১" (লেভেল ১/৪-এর নিয়ম)।
/// - টি-শার্টের উদাহরণ M সাইজ: বুক ৩৮", শরীরের দৈর্ঘ্য ২৮"
///   (শার্ট প্রজেক্ট, v1.3.0), গলা ১৫" (লেভেল ২)।
/// - প্যান্টের উদাহরণ M সাইজ: কোমর ৩২", নিতম্ব ৪০", ইনসিম ৩০",
///   আউটসিম ৪১" (প্যান্ট প্রজেক্ট, v1.3.0)।
/// - কাপড়ের পরিমাণ টিউটোরিয়াল থেকে: টি-শার্টে M সাইজে ~১.৫
///   মিটার জার্সি; প্যান্টে ১.৫–২ গজ কটন/ফ্ল্যানেল।

/// সিম অ্যালাউয়েন্স — সব ধারে (লেভেল ১/৪-এর নিয়ম)।
const double diySeamAllowanceInches = 0.5;

/// হেমের অ্যালাউয়েন্স (লেভেল ৪-এর নিয়ম)।
const double diyHemAllowanceInches = 1.0;

/// নেকব্যান্ডের স্ট্রেচ অনুপাত — গলার খোলার ৮৫% লম্বা করে কাটা হয়,
/// যাতে টেনে লাগালে গলাটা সমানভাবে বসে (Melly Sews-এর নিয়ম)।
const double neckbandRatio = 0.85;

/// নেকব্যান্ডের দৈর্ঘ্য — গলার খোলার (Neckline) মাপ × ০.৮৫।
///
/// উদাহরণ: গলার খোলা ১৮" হলে নেকব্যান্ড ১৮ × ০.৮৫ = ১৫.৩"।
/// গলার খোলা ০ বা তার কম হলে [ArgumentError] ছোড়ে।
double neckbandLength(double necklineInches) {
  if (necklineInches <= 0) {
    throw ArgumentError('গলার খোলার মাপ ০-এর বেশি হতে হবে।');
  }
  return necklineInches * neckbandRatio;
}

/// ইলাস্টিকের দৈর্ঘ্য — কোমরের মাপের সমান (পাজামা প্যান্টের নিয়ম:
/// ১" চওড়া ইলাস্টিক, কোমরের মাপেই কাটা হয়)।
///
/// উদাহরণ: কোমর ৩২" হলে ইলাস্টিক ৩২"।
/// কোমর ০ বা তার কম হলে [ArgumentError] ছোড়ে।
double elasticLength(double waistInches) {
  if (waistInches <= 0) {
    throw ArgumentError('কোমরের মাপ ০-এর বেশি হতে হবে।');
  }
  return waistInches;
}

/// কোমরের ব্যান্ডের (Waistband Strip) দৈর্ঘ্য — কোমর + ২"
/// (দুই প্রান্তে সিমের জন্য, প্যান্ট প্রজেক্টের ওয়েস্টব্যান্ড
/// ৩৪" × ১.৫"-এর মতোই: কোমর ৩২" হলে ব্যান্ড ৩৪")।
///
/// কোমর ০ বা তার কম হলে [ArgumentError] ছোড়ে।
double waistbandStripLength(double waistInches) {
  if (waistInches <= 0) {
    throw ArgumentError('কোমরের মাপ ০-এর বেশি হতে হবে।');
  }
  return waistInches + 2.0;
}

/// কোমরের ব্যান্ডের (Waistband Strip) প্রস্থ — ইলাস্টিক ভাঁজ করে
/// ঢোকানোর ক্যাসিং (Casing): ইলাস্টিকের চওড়ার দ্বিগুণ + সিমের
/// জন্য ১"। ১" ইলাস্টিক হলে ব্যান্ডের প্রস্থ ৩"।
///
/// ইলাস্টিকের চওড়া ০ বা তার কম হলে [ArgumentError] ছোড়ে।
double waistbandStripWidth(double elasticWidthInches) {
  if (elasticWidthInches <= 0) {
    throw ArgumentError('ইলাস্টিকের চওড়া ০-এর বেশি হতে হবে।');
  }
  return elasticWidthInches * 2 + 1.0;
}

/// টি-শার্টের কাপড়ের পরিমাণ (মিটার) — ৬০" চওড়া জার্সি ধরে।
///
/// M সাইজ পর্যন্ত (বুক ৪০" পর্যন্ত) ১.৫ মিটার (Melly Sews-এর
/// সুপারিশ); তার বেশি বুকে সামনের আর পেছনের টুকরো পাশাপাশি বসে
/// না, তাই এক লাইন বেশি কাপড় লাগে — ২.০ মিটার।
/// বুক ০ বা তার কম হলে [ArgumentError] ছোড়ে।
double teeFabricMeters(double chestInches) {
  if (chestInches <= 0) {
    throw ArgumentError('বুকের মাপ ০-এর বেশি হতে হবে।');
  }
  return chestInches <= 40 ? 1.5 : 2.0;
}

/// প্যান্টের কাপড়ের পরিমাণ (গজ) — কটন/ফ্ল্যানেল, ৪৫" চওড়া ধরে।
///
/// নিতম্ব ৪২" পর্যন্ত ১.৫ গজ; তার বেশি নিতম্বে পায়ের টুকরো
/// পাশাপাশি বসে না, তাই ২ গজ লাগে। টিউটোরিয়ালের সীমা ১.৫–২ গজ।
/// নিতম্ব ০ বা তার কম হলে [ArgumentError] ছোড়ে।
double pantFabricYards(double hipInches) {
  if (hipInches <= 0) {
    throw ArgumentError('নিতম্বের মাপ ০-এর বেশি হতে হবে।');
  }
  return hipInches <= 42 ? 1.5 : 2.0;
}

/// ইঞ্চি থেকে মিটার — ১ মিটার = ৩৯.৩৭ ইঞ্চি।
double inchesToMeters(double inches) => inches / 39.37;

/// ইঞ্চি থেকে গজ — ১ গজ = ৩৬ ইঞ্চি।
double inchesToYards(double inches) => inches / 36;

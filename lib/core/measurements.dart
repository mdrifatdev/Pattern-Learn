library;
/// শরীরের মাপ যাচাই (Validation) ও মাপ নেওয়ার নির্দেশনা — সব মাপ ইঞ্চিতে।

/// প্রতিটি মাপের গ্রহণযোগ্য সীমা (ইঞ্চিতে): (কমপক্ষে, বেশি হলে)।
const Map<String, (double, double)> measurementRanges = {
  'chest': (28, 60),
  'waist': (22, 55),
  'hip': (30, 62),
  'shoulder': (4, 7.5),
  'neck': (12, 20),
  'backLength': (12, 20),
  'sleeveLength': (16, 28),
  'armholeCirc': (12, 24),
  'bodyLength': (24, 34),
};

/// মাপের বাংলা নাম — ভ্যালিডেশন বার্তায় দেখানো হয়।
const Map<String, String> measurementNamesBn = {
  'chest': 'বুক',
  'waist': 'কোমর',
  'hip': 'নিতম্ব',
  'shoulder': 'কাঁধ',
  'neck': 'গলা',
  'backLength': 'পেছনের দৈর্ঘ্য',
  'sleeveLength': 'হাতার দৈর্ঘ্য',
  'armholeCirc': 'আর্মহোলের পরিধি',
  'bodyLength': 'শরীরের দৈর্ঘ্য',
  'armholeDepth': 'আর্মহোলের গভীরতা',
  'frontLength': 'সামনের দৈর্ঘ্য',
  'wrist': 'কব্জি',
};

/// একটি মাপ যাচাই করে। ঠিক থাকলে `null` ফেরত দেয়,
/// না হলে বাংলায় ত্রুটির বার্তা ফেরত দেয়।
///
/// অজানা কী দিলে "অজানা মাপ" ফেরত দেয়।
String? validateMeasurement(String key, double value) {
  final range = measurementRanges[key];
  if (range == null) {
    return 'অজানা মাপ';
  }
  final (min, max) = range;
  final name = measurementNamesBn[key] ?? key;
  if (value <= 0) {
    return '$name-এর মাপ ০-এর বেশি হতে হবে।';
  }
  if (value < min || value > max) {
    return '$name-এর মাপ $min" থেকে $max"-এর মধ্যে হতে হবে।';
  }
  return null;
}

/// প্রতিটি মাপ কীভাবে নিতে হয় — এক লাইনে বাংলা নির্দেশনা।
const Map<String, String> measurementHints = {
  'chest': 'বুকের সবচেয়ে চওড়া জায়গায়, বগলের নিচ দিয়ে ফিতা ঘুরিয়ে মাপুন।',
  'waist': 'কোমরের সবচেয়ে সরু জায়গায়, স্বাভাবিক শ্বাসে ফিতা ঘুরিয়ে মাপুন।',
  'hip': 'নিতম্বের সবচেয়ে চওড়া জায়গায় ফিতা ঘুরিয়ে মাপুন।',
  'shoulder': 'এক কাঁধের প্রান্ত থেকে অন্য কাঁধের প্রান্ত পর্যন্ত মাপুন।',
  'sleeveLength': 'কাঁধের প্রান্ত থেকে কব্জি পর্যন্ত, হাত হালকা ভাঁজ করে মাপুন।',
  'bodyLength': 'কাঁধের সবচেয়ে উঁচু জায়গা থেকে যতটা লম্বা চান, সেখান পর্যন্ত মাপুন।',
  'neck': 'গলার গোড়ায়, ফিতায় এক আঙুলের ফাঁক রেখে ঘুরিয়ে মাপুন।',
  'armholeDepth': 'কাঁধের উঁচু জায়গা থেকে বগলের নিচ পর্যন্ত সোজা মাপুন।',
  'armholeCirc': 'কাঁধ ঘিরে বগলের নিচ দিয়ে ফিতা ঘুরিয়ে মাপুন।',
  'backLength': 'ঘাড়ের গোড়া (Nape) থেকে কোমর পর্যন্ত পিঠের মাঝখান দিয়ে মাপুন।',
  'frontLength': 'কাঁধের উঁচু জায়গা থেকে কোমর পর্যন্ত সামনের দিক দিয়ে মাপুন।',
  'wrist': 'কব্জির হাড়ের ওপর দিয়ে ফিতা ঘুরিয়ে মাপুন।',
};

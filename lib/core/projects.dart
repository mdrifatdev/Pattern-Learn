library;

import 'bodice.dart';
import 'kurta.dart';
import 'trouser.dart';

/// প্রজেক্ট ও লাইব্রেরির বিশুদ্ধ (Pure) লজিক — v1.3.0।
///
/// কোনো UI বা SharedPreferences এখানে নেই, তাই ইউনিট টেস্টে
/// সরাসরি যাচাই করা যায়। শেয়ার-টেক্সটের শেষে "— PatternLearn"।

/// সংখ্যাকে পরিষ্কারভাবে দেখায় — পূর্ণসংখ্যা হলে দশমিক ছাড়া,
/// না হলে দশমিকের পর সর্বোচ্চ ২ ঘর পর্যন্ত।
String fmtProject(double value) {
  if (value == value.truncateToDouble()) {
    return value.truncate().toString();
  }
  return value.toStringAsFixed(2);
}

/// একটি মাপ যুক্তিসংগত সীমার মধ্যে আছে কি না।
///
/// শরীরের মাপ সাধারণত ৫" থেকে ৮০"-এর মধ্যে হয়; এর বাইরে হলে
/// প্রায় নিশ্চিতভাবে টাইপের ভুল বা ভুল জায়গায় মাপ নেওয়া হয়েছে।
bool isPlausibleMeasurement(double value) => value >= 5 && value <= 80;

/// একটি প্রজেক্টের সব মাপ যুক্তিসংগত কি না।
bool allMeasurementsPlausible(Map<String, double> measurements) {
  if (measurements.isEmpty) return false;
  return measurements.values.every(isPlausibleMeasurement);
}

/// A4 সারাংশে এক পাতায় কত লাইন ধরে — A4 পাতায় সাধারণত ৪০–৪৫
/// লাইন বাংলা লেখা ধরে। ৪৫ লাইন ধরে হিসাব করা হয়।
const int a4LinesPerPage = 45;

/// A4 সারাংশের লেখা কয় পাতায় ছাপা যাবে (কমপক্ষে ১ পাতা)।
int a4PageCount(int lineCount) {
  if (lineCount <= 0) return 1;
  return (lineCount + a4LinesPerPage - 1) ~/ a4LinesPerPage;
}

/// একটি প্রজেক্টের শেয়ার-টেক্সট — মাপ, ড্রাফটের সারাংশ আর ধাপের
/// তালিকা, শেষে "— PatternLearn"।
String buildProjectShareText({
  required String projectTitle,
  required Map<String, double> measurements,
  required List<String> draftLines,
  required int completedStages,
  required int totalStages,
}) {
  final lines = <String>[
    projectTitle,
    '',
    'মাপ (ইঞ্চিতে):',
    for (final entry in measurements.entries)
      '${entry.key}: ${fmtProject(entry.value)}"',
    '',
    'ড্রাফট (ইঞ্চিতে):',
    ...draftLines,
    '',
    'অগ্রগতি: $completedStages/$totalStages ধাপ সম্পন্ন',
    '',
    '— PatternLearn',
  ];
  return lines.join('\n');
}

/// A4 প্রিন্ট-সারাংশ — টাইলড A4 পাতার মতো করে সাজানো সাধারণ
/// বাংলা লেখা: শিরোনাম, মাপ, ড্রাফট, ধাপের চেকলিস্ট, পাতার
/// নম্বরসহ; শেষে "— PatternLearn"।
///
/// প্রতিটি পাতায় [a4LinesPerPage] লাইন ধরে — পাতার শেষে
/// "— পাতা X/Y —" চিহ্ন থাকে, যাতে ছাপার পর পাতাগুলো সাজানো যায়।
String buildA4SummaryText({
  required String projectTitle,
  required Map<String, double> measurements,
  required List<String> draftLines,
  required List<String> stageTitles,
}) {
  final body = <String>[
    projectTitle,
    'প্যাটার্ন সারাংশ (A4 প্রিন্ট)',
    '',
    'মাপ (ইঞ্চিতে):',
    for (final entry in measurements.entries)
      '${entry.key}: ${fmtProject(entry.value)}"',
    '',
    'ড্রাফট (ইঞ্চিতে):',
    ...draftLines,
    '',
    'ধাপের চেকলিস্ট:',
    for (var i = 0; i < stageTitles.length; i++)
      '[ ] ${i + 1}. ${stageTitles[i]}',
    '',
    'নির্দেশনা: এই সারাংশটি A4 কাগজে ছাপিয়ে প্যাটার্নের সঙ্গে রাখুন।',
    'সব মাপ ইঞ্চিতে; কাটার সময় সব ধারে ০.৫" সিম অ্যালাউয়েন্স যোগ করুন।',
  ];
  final totalPages = a4PageCount(body.length);
  final out = <String>[];
  for (var page = 0; page < totalPages; page++) {
    final start = page * a4LinesPerPage;
    final end = (start + a4LinesPerPage).clamp(0, body.length);
    out.addAll(body.sublist(start, end));
    out.add('— পাতা ${page + 1}/$totalPages —');
    if (page + 1 < totalPages) out.add('');
  }
  out.add('');
  out.add('— PatternLearn');
  return out.join('\n');
}

/// শার্ট প্রজেক্টের উদাহরণের মাপের ড্রাফট-লাইন — বডিস ক্যালকুলেটর
/// থেকে হাতে যাচাই করা সংখ্যা (বুক ৩৮, কোমর ৩০, নিতম্ব ৪০, গলা ১৫)।
List<String> shirtExampleDraftLines() {
  final draft = calculateBodice(
    const BodiceInput(
      chest: 38,
      waist: 30,
      hip: 40,
      backLength: 16,
      shoulder: 5,
      neck: 15,
    ),
  );
  return [
    'অর্ধ-বুক: ${fmtProject(draft.halfBust)}"',
    'অর্ধ-কোমর: ${fmtProject(draft.halfWaist)}"',
    'অর্ধ-নিতম্ব: ${fmtProject(draft.halfHip)}"',
    'আর্মহোলের গভীরতা: ${fmtProject(draft.armholeDepth)}"',
    'গলার প্রস্থ: ${fmtProject(draft.neckWidth)}"',
  ];
}

/// প্যান্ট প্রজেক্টের উদাহরণের মাপের ড্রাফট-লাইন (কোমর ৩২,
/// নিতম্ব ৪০, ইনসিম ৩০, আউটসিম ৪১)।
List<String> pantExampleDraftLines() {
  final draft = calculateTrouser(
    const TrouserInput(waist: 32, hip: 40, inseam: 30, outseam: 41),
  );
  return [
    'সামনের রাইজ: ${fmtProject(draft.frontRise)}"',
    'পেছনের রাইজ: ${fmtProject(draft.backRise)}"',
    'সামনের ফর্ক: ${fmtProject(draft.frontFork)}"',
    'পেছনের ফর্ক: ${fmtProject(draft.backFork)}"',
    'হাঁটুর দূরত্ব: ${fmtProject(draft.kneeFromWaist)}"',
  ];
}

/// কুর্তা প্রজেক্টের উদাহরণের মাপের ড্রাফট-লাইন (বুক ৩৮, কোমর ৩২,
/// নিতম্ব ৪০, দৈর্ঘ্য ৪২, গলা ১৫)।
List<String> kurtaExampleDraftLines() {
  final draft = calculateKurta(
    const KurtaInput(
      chest: 38,
      waist: 32,
      hip: 40,
      length: 42,
      neck: 15,
    ),
  );
  return [
    'অর্ধ-বুক: ${fmtProject(draft.halfChest)}"',
    'অর্ধ-কোমর: ${fmtProject(draft.halfWaist)}"',
    'অর্ধ-নিতম্ব: ${fmtProject(draft.halfHip)}"',
    'সামনের গলার গভীরতা: ${fmtProject(draft.frontNeckDepth)}"',
    'পাশের চেরা: ${fmtProject(draft.sideSlit)}"',
  ];
}

library;
/// চাকরির প্রস্তুতি (Job Ready) — লেভেল ১২, v1.5.0।
///
/// পোর্টফোলিও, ফ্যাক্টরি ওয়ার্কফ্লো আর সার্টিফিকেটের বিশুদ্ধ (Pure)
/// লজিক — কোনো UI বা SharedPreferences এখানে নেই, তাই ইউনিট
/// টেস্টে সরাসরি যাচাই করা যায়। শেয়ার-টেক্সটের শেষে "— PatternLearn"।
///
/// উৎস:
/// - Gerber Technology, AccuMark পণ্য বিবরণ; Lectra, Modaris পণ্য
///   বিবরণ; Optitex ও Tukatech (TUKAcad) পণ্য বিবরণ — লেভেল ১০/১১-এর
///   মতোই, CAD সফটওয়্যারের নাম ও কাজের জন্য।
/// - AAMA DXF ফরম্যাট; ASTM D6673 (প্যাটার্ন ডেটা আদান-প্রদানের
///   স্ট্যান্ডার্ড) — লেভেল ১১-এর মতোই।
/// - সংখ্যাগুলো এই অ্যাপের আগের লেভেলগুলোর সঙ্গে মিলিয়ে লেখা:
///   বডিস ব্লক (লেভেল ৩, বুক ৩৮), গ্রেড রুল টেবিল (লেভেল ১১),
///   মার্কার এফিশিয়েন্সি (লেভেল ৮/১১), স্যাম্পল অ্যাপ্রুভালের
///   ধাপ (লেভেল ১১)। নতুন সূত্র উদ্ভাবন করা হয়নি।

import '../services/saved_patterns.dart';
import 'projects.dart';

/// পোর্টফোলিওর ৫টি আবশ্যিক অংশ (Slot) — চাকরির জন্য যেগুলো
/// দেখাতে হয়।
const List<String> portfolioRequiredSlots = [
  'bodice',
  'sleeve',
  'trouser',
  'kurta',
  'cadGraded',
];

/// পোর্টফোলিওর অংশের বাংলা নাম।
const Map<String, String> portfolioSlotNames = {
  'bodice': 'বডিস / শার্ট (Bodice)',
  'sleeve': 'হাতা (Sleeve)',
  'trouser': 'প্যান্ট (Trouser)',
  'kurta': 'কুর্তা (Kurta)',
  'cadGraded': 'CAD-গ্রেডেড সেট (S/M/L/XL)',
};

/// সংরক্ষিত প্যাটার্নগুলো দিয়ে পোর্টফোলিওর কোন অংশগুলো ঢাকা
/// পড়েছে, তা বের করে।
///
/// মেলানোর নিয়ম (পোশাকের ধরন দেখে):
/// - 'শার্ট', 'বডিস' বা 'জ্যাকেট' থাকলে বডিস + হাতা ধরা হয় —
///   এই অ্যাপের শার্ট প্রজেক্টে (লেভেল ৪) হাতার ড্রাফটও থাকে।
/// - 'হাতা' থাকলে শুধু হাতা।
/// - 'প্যান্ট' বা 'ট্রাউজার' থাকলে প্যান্ট।
/// - 'কুর্তা' থাকলে কুর্তা।
/// - পোশাকের ধরন বা সারাংশে 'গ্রেড' থাকলে CAD-গ্রেডেড সেট ধরা
///   হয় — অর্থাৎ প্যাটার্নটা CAD-এ গ্রেড করা হয়েছে (সব সাইজ
///   বানানো হয়েছে)। এটা একটা নিয়ম-অনুমান (Heuristic): সারাংশে
///   'গ্রেড' লেখা থাকলেই ধরা হয়, CAD ফাইল যাচাই করা হয় না।
///
/// উদাহরণ: শার্ট একটা থাকলে {bodice, sleeve} ঢাকে; শার্ট +
/// প্যান্ট + কুর্তা থাকলে {bodice, sleeve, trouser, kurta} ঢাকে —
/// শুধু CAD-গ্রেডেড সেট বাকি থাকে।
Set<String> portfolioCoveredSlots(List<SavedPattern> patterns) {
  final covered = <String>{};
  for (final pattern in patterns) {
    final garment = pattern.garment;
    final summary = pattern.summary;
    if (garment.contains('শার্ট') ||
        garment.contains('বডিস') ||
        garment.contains('জ্যাকেট')) {
      covered.add('bodice');
      covered.add('sleeve');
    }
    if (garment.contains('হাতা')) {
      covered.add('sleeve');
    }
    if (garment.contains('প্যান্ট') || garment.contains('ট্রাউজার')) {
      covered.add('trouser');
    }
    if (garment.contains('কুর্তা')) {
      covered.add('kurta');
    }
    if (garment.contains('গ্রেড') || summary.contains('গ্রেড')) {
      covered.add('cadGraded');
    }
  }
  return covered;
}

/// পোর্টফোলিওর কোন অংশগুলো এখনো বাকি আছে।
Set<String> portfolioMissingSlots(List<SavedPattern> patterns) {
  return portfolioRequiredSlots.toSet()
    ..removeAll(portfolioCoveredSlots(patterns));
}

/// পোর্টফোলিও সম্পূর্ণতার স্কোর (০–১০০)।
///
/// ৫টি অংশের প্রতিটি ২০ পয়েন্ট: ০টি থাকলে ০, ১টি থাকলে ২০,
/// ৩টি থাকলে ৬০, ৫টি থাকলে ১০০।
int portfolioScore(List<SavedPattern> patterns) {
  return portfolioCoveredSlots(patterns).length * 20;
}

/// পোর্টফোলিও চাকরিতে দেখানোর মতো সম্পূর্ণ কি না — ৫টি অংশই
/// থাকতে হবে (স্কোর ১০০)।
bool portfolioReady(List<SavedPattern> patterns) {
  return portfolioScore(patterns) == 100;
}

/// পোর্টফোলিওর শেয়ার-টেক্সট — সংরক্ষিত প্যাটার্নের তালিকা,
/// কোন অংশ ঢাকা পড়েছে আর কোনটা বাকি, স্কোরসহ।
/// শেষে "— PatternLearn"।
String buildPortfolioShareText({
  required List<SavedPattern> patterns,
  required String ownerName,
}) {
  final covered = portfolioCoveredSlots(patterns);
  final missing = portfolioMissingSlots(patterns);
  final score = portfolioScore(patterns);
  final lines = <String>[
    'আমার প্যাটার্ন পোর্টফোলিও (Portfolio) — $ownerName',
    '',
    'পোর্টফোলিও স্কোর: $score/100 (${covered.length}/5টি অংশ)',
    '',
    'আমার প্যাটার্ন (${patterns.length}টি):',
    if (patterns.isEmpty) 'এখনো কোনো প্যাটার্ন সংরক্ষণ করা হয়নি।',
    for (final pattern in patterns)
      '• ${pattern.name} (${pattern.garment})',
    '',
    'যা আছে:',
    if (covered.isEmpty) 'এখনো কিছুই নেই।',
    for (final slot in portfolioRequiredSlots)
      if (covered.contains(slot)) '✓ ${portfolioSlotNames[slot]}',
    '',
    'যা বাকি:',
    if (missing.isEmpty) 'কিছুই বাকি নেই — পোর্টফোলিও সম্পূর্ণ!',
    for (final slot in portfolioRequiredSlots)
      if (missing.contains(slot)) '• ${portfolioSlotNames[slot]}',
    '',
    '— PatternLearn',
  ];
  return lines.join('\n');
}

/// ফ্যাক্টরি ওয়ার্কফ্লোর একটি ধাপ।
class WorkflowStage {
  /// ধাপের নাম, যেমন 'সেলাই (Sewing)'।
  final String name;

  /// এই ধাপে প্যাটার্ন/CAD-এর মানুষের কাজ।
  final String patternRole;

  /// কার কাছে হস্তান্তর (Handoff) করা হয়।
  final String handoffTo;

  /// এই ধাপে কোন ফাইল/কাগজ যায়।
  final String document;

  /// উদাহরণের অর্ডারে কত দিন লাগে।
  final int days;

  const WorkflowStage({
    required this.name,
    required this.patternRole,
    required this.handoffTo,
    required this.document,
    required this.days,
  });
}

/// কাজ করা উদাহরণ — ৫০০০ পিস পুরুষের শার্টের অর্ডার।
///
/// দিনের হিসাব (হাতে যাচাই করা):
/// - সেলাই: ৫০০০ পিস ÷ ৫০০ পিস/দিন = ১০ দিন।
/// - কাটিং: ৫০০০ পিস ÷ ২০০০ পিস/দিন = ২.৫ দিন → ৩ দিন (ভাগশেষ
///   থাকলে পুরো এক দিন ধরা হয়)।
/// - স্যাম্পল অ্যাপ্রুভাল: প্রোটো ২ + ফিট ২ + সাইজ সেট ১ + PP ২
///   = ৭ দিন।
/// মোট: ২ + ৩ + ২ + ১ + ৭ + ৩ + ১০ + ২ = ৩০ দিন।
const List<WorkflowStage> exampleWorkflow = [
  WorkflowStage(
    name: '১. বায়ার স্পেক পড়া (Buyer Spec)',
    patternRole: 'স্পেকের মাপের টেবিল, টলারেন্স আর সিম অ্যালাউয়েন্স পড়ে বোঝা।',
    handoffTo: 'নিজের কাছে — এখান থেকেই কাজ শুরু',
    document: 'বায়ারের টেক প্যাক (Tech Pack) ও স্পেক শিট',
    days: 2,
  ),
  WorkflowStage(
    name: '২. ডিজিটাল প্যাটার্ন (Digital Pattern)',
    patternRole: 'CAD-এ বডিস ব্লক আঁকা, সিম অ্যালাউয়েন্স, নচ, গ্রেইনলাইন দেওয়া।',
    handoffTo: 'গ্রেডিং (নিজেরই পরের ধাপ)',
    document: 'CAD ফাইল (AccuMark/Modaris মডেল) ও DXF',
    days: 3,
  ),
  WorkflowStage(
    name: '৩. গ্রেডিং (Grading)',
    patternRole: 'গ্রেড রুল টেবিল দিয়ে S থেকে XXL পর্যন্ত সব সাইজ বানানো।',
    handoffTo: 'মার্কার (নিজেরই পরের ধাপ)',
    document: 'গ্রেডেড প্যাটার্ন (সব সাইজের নেস্টেড ভিউ)',
    days: 2,
  ),
  WorkflowStage(
    name: '৪. মার্কার (Marker)',
    patternRole: 'টুকরো সাজিয়ে মার্কার বানানো — এফিশিয়েন্সি ৮০% বা তার বেশি রাখা।',
    handoffTo: 'কাটিং বিভাগ (Cutting Department)',
    document: 'মার্কার ফাইল ও প্লট (Plot)',
    days: 1,
  ),
  WorkflowStage(
    name: '৫. স্যাম্পল অ্যাপ্রুভাল (Sample Approval)',
    patternRole: 'স্যাম্পলের মাপ মিলিয়ে দেখা — টলারেন্সের মধ্যে আছে কি না।',
    handoffTo: 'বায়ার (অ্যাপ্রুভালের জন্য)',
    document: 'প্রোটো → ফিট → সাইজ সেট → PP স্যাম্পল',
    days: 7,
  ),
  WorkflowStage(
    name: '৬. কাটিং (Cutting)',
    patternRole: 'মার্কার অনুযায়ী কাটা হয়েছে কি না, টুকরো গুনে মেলানো।',
    handoffTo: 'সেলাই লাইন (Sewing Line)',
    document: 'কাটা টুকরোর বান্ডল (Bundle) ও কাটিং রিপোর্ট',
    days: 3,
  ),
  WorkflowStage(
    name: '৭. সেলাই (Sewing)',
    patternRole: 'সেলাইয়ে প্যাটার্নের ভুল ধরা পড়লে প্যাটার্ন ঠিক করা।',
    handoffTo: 'ফিনিশিং বিভাগ (Finishing Department)',
    document: 'সেলাই করা পোশাক ও ফিটিং রিপোর্ট',
    days: 10,
  ),
  WorkflowStage(
    name: '৮. ফিনিশিং ও প্যাকিং (Finishing & Packing)',
    patternRole: 'শেষ মাপ যাচাই — স্যাম্পলের মাপের সঙ্গে মিলিয়ে দেখা।',
    handoffTo: 'বায়ারের কাছে শিপমেন্ট',
    document: 'ফাইনাল মাপের রিপোর্ট ও প্যাকিং লিস্ট',
    days: 2,
  ),
];

/// উৎপাদনের দিনের হিসাব — মোট পিস ÷ প্রতিদিনের আউটপুট।
///
/// ভাগশেষ থাকলে পুরো এক দিন ধরা হয় (ঊর্ধ্বমুখী ভাগ): ৫০০০ ÷ ৫০০
/// = ১০ দিন; ৫০০০ ÷ ২০০০ = ২.৫ → ৩ দিন; ১ ÷ ৫০০ = ১ দিন।
/// পরিমাণ বা আউটপুট ০ বা তার কম হলে [ArgumentError] ছোড়ে।
int productionDays(int orderQty, int dailyOutput) {
  if (orderQty <= 0) {
    throw ArgumentError('অর্ডারের পরিমাণ ০-এর বেশি হতে হবে।');
  }
  if (dailyOutput <= 0) {
    throw ArgumentError('প্রতিদিনের আউটপুট ০-এর বেশি হতে হবে।');
  }
  return (orderQty + dailyOutput - 1) ~/ dailyOutput;
}

/// ওয়ার্কফ্লোর সব ধাপ মিলিয়ে মোট কত দিন।
///
/// উদাহরণের ৮ ধাপে: ২ + ৩ + ২ + ১ + ৭ + ৩ + ১০ + ২ = ৩০ দিন।
int workflowTotalDays(List<WorkflowStage> stages) {
  var total = 0;
  for (final stage in stages) {
    total += stage.days;
  }
  return total;
}

/// ওয়ার্কফ্লোর সময়সূচি — প্রতিটি ধাপ কোন দিন থেকে কোন দিন।
///
/// দিন ১ থেকে শুরু: প্রথম ধাপ (২ দিন) ১–২ দিন, দ্বিতীয় ধাপ
/// (৩ দিন) ৩–৫ দিন... শেষ ধাপ (২ দিন) ২৯–৩০ দিন।
List<(WorkflowStage stage, int startDay, int endDay)> workflowSchedule(
  List<WorkflowStage> stages,
) {
  final result = <(WorkflowStage, int, int)>[];
  var day = 1;
  for (final stage in stages) {
    result.add((stage, day, day + stage.days - 1));
    day += stage.days;
  }
  return result;
}

/// সার্টিফিকেটের তথ্য — লেভেল, পরীক্ষা, প্রজেক্ট, কুইজ আর
/// পোর্টফোলিওর সারাংশ একসঙ্গে।
class CertificateData {
  /// কতগুলো লেভেল শেষ হয়েছে।
  final int levelsDone;

  /// মোট লেভেল (১২)।
  final int totalLevels;

  /// ফাইনাল পরীক্ষায় সেরা স্কোর।
  final int examBest;

  /// ফাইনাল পরীক্ষার মোট প্রশ্ন (২০)।
  final int examTotal;

  /// কতগুলো প্রজেক্ট শেষ হয়েছে (শার্ট, প্যান্ট, কুর্তা, ক্যাপস্টোন)।
  final int projectsDone;

  /// মোট প্রজেক্ট (৪)।
  final int totalProjects;

  /// কতগুলো কুইজে অন্তত একবার অংশ নেওয়া হয়েছে।
  final int quizzesDone;

  /// পোর্টফোলিও স্কোর (০–১০০)।
  final int portfolioScore;

  /// ক্যাপস্টোন প্রজেক্ট শেষ হয়েছে কি না।
  final bool capstoneDone;

  const CertificateData({
    required this.levelsDone,
    required this.totalLevels,
    required this.examBest,
    required this.examTotal,
    required this.projectsDone,
    required this.totalProjects,
    required this.quizzesDone,
    required this.portfolioScore,
    required this.capstoneDone,
  });

  /// সার্টিফিকেট পাওয়ার যোগ্য কি না — তিনটি শর্তই লাগবে:
  /// সব লেভেল শেষ, ফাইনাল পরীক্ষায় ৬০% বা তার বেশি, আর
  /// ক্যাপস্টোন প্রজেক্ট শেষ।
  bool get eligible => isCertificateEligible(
    levelsDone: levelsDone,
    totalLevels: totalLevels,
    examBest: examBest,
    examTotal: examTotal,
    capstoneDone: capstoneDone,
  );
}

/// সার্টিফিকেট পাওয়ার যোগ্য কি না — তিনটি শর্ত:
///
/// ১) সব লেভেল শেষ (levelsDone == totalLevels)।
/// ২) ফাইনাল পরীক্ষায় ৬০% বা তার বেশি — ভগ্নাংশ এড়াতে
///    examBest × ৫ >= examTotal × ৩ দিয়ে যাচাই (১২/২০ = ৬০%
///    চলে, ১১/২০ = ৫৫% চলে না)।
/// ৩) ক্যাপস্টোন প্রজেক্ট শেষ।
bool isCertificateEligible({
  required int levelsDone,
  required int totalLevels,
  required int examBest,
  required int examTotal,
  required bool capstoneDone,
}) {
  if (levelsDone < totalLevels) return false;
  if (examTotal <= 0) return false;
  if (examBest * 5 < examTotal * 3) return false;
  return capstoneDone;
}

/// সার্টিফিকেটের শেয়ার-টেক্সট — সার্টিফিকেটের মতো করে সাজানো
/// বাংলা সারাংশ: লেভেল, পরীক্ষা, প্রজেক্ট, কুইজ, পোর্টফোলিও।
/// শেষে "— PatternLearn"।
String buildCertificateShareText(CertificateData data) {
  final lines = <String>[
    '— Pattern শিখি — সমাপনী সার্টিফিকেট —',
    '',
    'প্যাটার্ন মেকিং (Pattern Making) — Job Ready কোর্স সম্পন্ন',
    '',
    'লেভেল: ${data.levelsDone}/${data.totalLevels} সম্পন্ন',
    'ফাইনাল পরীক্ষা: সেরা স্কোর ${data.examBest}/${data.examTotal}',
    'প্রজেক্ট: ${data.projectsDone}/${data.totalProjects} সম্পন্ন'
        '${data.capstoneDone ? ' (ক্যাপস্টোনসহ)' : ' (ক্যাপস্টোন বাকি)'}',
    'কুইজে অংশগ্রহণ: ${data.quizzesDone}টি',
    'পোর্টফোলিও স্কোর: ${data.portfolioScore}/100',
    '',
    data.eligible
        ? 'এই সার্টিফিকেট প্রমাণ করে যে ধারক বেসিক বডিস ব্লক, হাতা, '
            'প্যান্ট, কুর্তা, CAD, গ্রেডিং, মার্কার, বায়ার স্পেক ও '
            'স্যাম্পল অ্যাপ্রুভাল শিখেছেন এবং একটি সম্পূর্ণ শার্টের '
            'ক্যাপস্টোন প্রজেক্ট শেষ করেছেন।'
        : 'সার্টিফিকেট পেতে এখনো বাকি: '
            '${_certificateMissing(data)}',
    '',
    '— PatternLearn',
  ];
  return lines.join('\n');
}

/// সার্টিফিকেট পেতে কী কী বাকি আছে — এক লাইনে।
String _certificateMissing(CertificateData data) {
  final missing = <String>[];
  if (data.levelsDone < data.totalLevels) {
    missing.add('${data.totalLevels - data.levelsDone}টি লেভেল');
  }
  if (data.examTotal > 0 && data.examBest * 5 < data.examTotal * 3) {
    missing.add('ফাইনাল পরীক্ষায় ৬০%');
  }
  if (!data.capstoneDone) {
    missing.add('ক্যাপস্টোন প্রজেক্ট');
  }
  return missing.join(', ');
}

/// সার্টিফিকেটের A4 প্রিন্ট-সারাংশ — পাতার নম্বরসহ, যাতে
/// ছাপিয়ে রাখা যায় (প্র্যাকটিস প্রজেক্টের A4 সারাংশের মতো)।
String buildCertificateA4Text(CertificateData data) {
  final body = buildCertificateShareText(data).split('\n');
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

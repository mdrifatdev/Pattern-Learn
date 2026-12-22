library;

/// হাতে-কলমে শেখা (Hands-on) — v1.8.0। সব মাপ ইঞ্চিতে।
///
/// পড়ে আর MCQ দিয়ে প্যাটার্ন শেখা যায় না — নিজে পয়েন্ট বসিয়ে,
/// ভুল ধরে, ধাপ সাজিয়ে আর মাপ বদলে দেখে শিখতে হয়। এই ফাইলে সেই
/// পাঁচটি মোডের হিসাব আর ডেটা আছে; সংখ্যাগুলো আগের লেভেলের যাচাই
/// করা সূত্র থেকেই আসে (bodice.dart, cad.dart, sleeve.dart,
/// trouser.dart) — নতুন সূত্র উদ্ভাবন করা হয়নি।
///
/// স্থানাঙ্ক: মূলবিন্দু (০, ০) ফ্রেমের বাঁদিকের ওপরের কোণা; X ডানে
/// বাড়ে, Y নিচে বাড়ে — কাগজে আঁকার মতোই।

import 'dart:math' as math;

import 'bodice.dart';
import 'cad.dart';
import 'sleeve.dart';
import 'trouser.dart';

/// ইঞ্চির সংখ্যা সুন্দর করে লেখে: ২১.০ → '21"', ১১.৫ → '11.5"'।
String fmtInch(double value) {
  if (value == value.roundToDouble()) {
    return '${value.toInt()}"';
  }
  var text = value.toStringAsFixed(2);
  while (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  if (text.endsWith('.')) {
    text = text.substring(0, text.length - 1);
  }
  return '$text"';
}

/// ড্রাফটের একটি পয়েন্ট — নাম + X/Y স্থানাঙ্ক (ইঞ্চিতে)।
class DraftPoint {
  final String id;
  final String name;
  final double x;
  final double y;

  const DraftPoint({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
  });
}

/// রেখার ধরন — আঁকার স্টাইল ঠিক করে।
enum SegmentKind {
  /// প্যাটার্নের বাইরের রেখা (কালি, মোটা)।
  outline,

  /// বাঁকা রেখা (আর্মহোল, গলা, ফর্ক) — control পয়েন্ট লাগে।
  curve,

  /// সাহায্যকারী রেখা (বুক/কোমরের রেখা) — ড্যাশ করা নীল।
  guide,

  /// গ্রেইনলাইন (Grainline) — দুই মাথায় তির।
  grainline,

  /// নচ (Notch) — সেলাইয়ের ওপর ছোট দাগ; fromId থেকে toId-এর দিকে।
  notch,

  /// ডার্ট (Dart) — fromId/toId থেকে control পয়েন্টে (মাথায়) দুই রেখা।
  dart,
}

/// দুটি পয়েন্টের মধ্যে একটি রেখা।
class DraftSegment {
  final String fromId;
  final String toId;
  final SegmentKind kind;

  /// বাঁকের কন্ট্রোল পয়েন্ট (curve/dart-এর জন্য), ইঞ্চিতে।
  final double? controlX;
  final double? controlY;

  const DraftSegment({
    required this.fromId,
    required this.toId,
    this.kind = SegmentKind.outline,
    this.controlX,
    this.controlY,
  });
}

/// ছবির ওপর লেখা লেবেল।
class DraftLabel {
  final String text;
  final double x;
  final double y;

  const DraftLabel({required this.text, required this.x, required this.y});
}

/// ড্রাফটের একটি ধাপ — কোন পয়েন্ট বসাতে হবে, কীভাবে, কেন।
class DraftStep {
  final String pointId;

  /// বাংলায় নির্দেশনা — কোথায় ট্যাপ করতে হবে, সংখ্যাসহ।
  final String instruction;

  /// এই পয়েন্টটা কেন গুরুত্বপূর্ণ / ভুল হলে কী হয়।
  final String why;

  /// এই ধাপ শেষ হলে যেসব রেখা দেখা যাবে (segment-এর সূচক)।
  final List<int> revealSegments;

  const DraftStep({
    required this.pointId,
    required this.instruction,
    required this.why,
    this.revealSegments = const [],
  });
}

/// একটি পোশাকের পুরো ড্রাফট অনুশীলন — পয়েন্ট, রেখা আর ধাপ।
class DraftExercise {
  final String id;
  final String title;
  final String subtitle;

  /// ফ্রেমের প্রস্থ/উচ্চতা (ইঞ্চিতে) — ক্যানভাসের স্কেল ঠিক করে।
  final double frameWidth;
  final double frameHeight;

  final List<DraftPoint> points;
  final List<DraftSegment> segments;
  final List<DraftLabel> labels;
  final List<DraftStep> steps;

  const DraftExercise({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.frameWidth,
    required this.frameHeight,
    required this.points,
    required this.segments,
    this.labels = const [],
    required this.steps,
  });

  DraftPoint pointById(String id) => points.firstWhere((p) => p.id == id);
}

/// লেভেল ৩/১১-এর মাপ: বুক ৩৮, কোমর ৩০, নিতম্ব ৪০, পেছনের দৈর্ঘ্য
/// ১৬, কাঁধ ৫, গলা ১৫।
const BodiceInput handsOnBodiceInput = BodiceInput(
  chest: 38,
  waist: 30,
  hip: 40,
  backLength: 16,
  shoulder: 5,
  neck: 15,
);

/// বেসিক বডিস ব্লক নিজে আঁকার অনুশীলন — ৯টি পয়েন্ট।
///
/// পয়েন্টগুলো cad.dart-এর calculateCadBodice থেকেই: গলার পাশ
/// (২.৫, ০), কাঁধের মাথা (৭.৫, ১.৫), বুকের পাশ (২১, ১১.৫),
/// কোমরের পাশ (১৬, ১৬), পেছনের গলার গভীরতা ০.৭৫, সামনের ৩.৫।
DraftExercise bodiceDraftExercise() {
  final input = handsOnBodiceInput;
  final draft = calculateBodice(input);
  final cadPoints = calculateCadBodice(input);
  double cadX(int i) => cadPoints[i].x;
  double cadY(int i) => cadPoints[i].y;

  final points = [
    DraftPoint(id: 'cb_neck', name: 'সেন্টার ব্যাক গলা', x: cadX(0), y: cadY(0)),
    DraftPoint(id: 'neck_side', name: 'গলার পাশ', x: cadX(1), y: cadY(1)),
    DraftPoint(
      id: 'shoulder_tip',
      name: 'কাঁধের মাথা',
      x: cadX(2),
      y: cadY(2),
    ),
    DraftPoint(id: 'bust_cb', name: 'বুকের রেখার কেন্দ্র', x: cadX(3), y: cadY(3)),
    DraftPoint(id: 'bust_side', name: 'বুকের পাশ', x: cadX(4), y: cadY(4)),
    DraftPoint(id: 'waist_cb', name: 'কোমরের কেন্দ্র', x: cadX(5), y: cadY(5)),
    DraftPoint(id: 'waist_side', name: 'কোমরের পাশ', x: cadX(6), y: cadY(6)),
    DraftPoint(
      id: 'back_neck',
      name: 'পেছনের গলার গভীরতা',
      x: cadX(7),
      y: cadY(7),
    ),
    DraftPoint(
      id: 'front_neck',
      name: 'সামনের গলার গভীরতা',
      x: cadX(8),
      y: cadY(8),
    ),
  ];

  final segments = [
    // 0: গলার ওপরের রেখা।
    const DraftSegment(
      fromId: 'cb_neck',
      toId: 'neck_side',
      kind: SegmentKind.guide,
    ),
    // 1: কাঁধের রেখা।
    const DraftSegment(fromId: 'neck_side', toId: 'shoulder_tip'),
    // 2: আর্মহোলের বাঁক (bodice_painter-এর কন্ট্রোল পয়েন্ট)।
    DraftSegment(
      fromId: 'shoulder_tip',
      toId: 'bust_side',
      kind: SegmentKind.curve,
      controlX: draft.backFrame + 2.5,
      controlY: draft.armholeDepth - 2,
    ),
    // 3: বুকের রেখা।
    const DraftSegment(
      fromId: 'bust_cb',
      toId: 'bust_side',
      kind: SegmentKind.guide,
    ),
    // 4: পাশের সেলাইয়ের বাঁক (bodice_painter-এর কন্ট্রোল পয়েন্ট)।
    DraftSegment(
      fromId: 'bust_side',
      toId: 'waist_side',
      kind: SegmentKind.curve,
      controlX: draft.halfBust - draft.waistSuppression * 0.25,
      controlY: (draft.armholeDepth + input.backLength) / 2,
    ),
    // 5: কোমরের রেখা।
    const DraftSegment(
      fromId: 'waist_cb',
      toId: 'waist_side',
      kind: SegmentKind.guide,
    ),
    // 6: সেন্টার ব্যাক।
    const DraftSegment(fromId: 'waist_cb', toId: 'cb_neck'),
    // 7: পেছনের গলার বাঁক।
    DraftSegment(
      fromId: 'back_neck',
      toId: 'neck_side',
      kind: SegmentKind.curve,
      controlX: draft.neckWidth * 0.4,
      controlY: 0,
    ),
    // 8: সামনের গলার বাঁক (ড্যাশ — পরামর্শ)।
    DraftSegment(
      fromId: 'front_neck',
      toId: 'neck_side',
      kind: SegmentKind.curve,
      controlX: draft.neckWidth * 0.5,
      controlY: draft.frontNeckDepth,
    ),
  ];

  final steps = [
    const DraftStep(
      pointId: 'cb_neck',
      instruction:
          'শুরুটা বসাও: বাঁদিকের ওপরের কোণায় ট্যাপ করো — যেখানে সেন্টার ব্যাক আর গলার রেখা মেশে (0, 0)।',
      why:
          'প্রতিটা ড্রাফট একটা নির্দিষ্ট শুরু থেকে হয়। শুরু ভুল হলে পরের সব পয়েন্ট সরে যায়।',
    ),
    DraftStep(
      pointId: 'neck_side',
      instruction:
          'গলার পাশের পয়েন্ট বসাও: ওপরের রেখা ধরে সেন্টার থেকে ${fmtInch(draft.neckWidth)} ডানে। '
          'গলার প্রস্থ = গলা ÷ 6 = 15 ÷ 6 = ${fmtInch(draft.neckWidth)}।',
      why: 'এখান থেকেই কাঁধ শুরু হয়। বেশি ডানে গেলে গলা বড় হয়ে ঝুলে যাবে।',
      revealSegments: const [0],
    ),
    DraftStep(
      pointId: 'shoulder_tip',
      instruction:
          'কাঁধের মাথা বসাও: গলার পাশ থেকে ${fmtInch(input.shoulder)} ডানে আর '
          '${fmtInch(draft.shoulderDropBack)} নিচে। কাঁধ সোজা নয়, ঢালু — তাই নিচে নামতে হয়।',
      why:
          'কাঁধের ঢাল না দিলে পোশাক কাঁধে টান খাবে আর হাতা ঠিকমতো বসবে না।',
      revealSegments: const [1],
    ),
    DraftStep(
      pointId: 'bust_cb',
      instruction:
          'বুকের রেখার কেন্দ্র বসাও: সেন্টার ব্যাক ধরে ওপর থেকে ${fmtInch(draft.armholeDepth)} নিচে। '
          'আর্মহোল গভীরতা = বুক ÷ 4 + 2 = 38 ÷ 4 + 2 = ${fmtInch(draft.armholeDepth)}।',
      why:
          'এই গভীরতাই ঠিক করে হাতা কোথায় বসবে। কম হলে বগলে টান, বেশি হলে ঝুলে যাবে।',
    ),
    DraftStep(
      pointId: 'bust_side',
      instruction:
          'বুকের পাশের পয়েন্ট বসাও: বুকের রেখায় কেন্দ্র থেকে ${fmtInch(draft.halfBust)} ডানে। '
          'অর্ধ-বুক = বুক ÷ 2 + ইজ় 2" = 19 + 2 = ${fmtInch(draft.halfBust)}।',
      why:
          'ইজ় না দিলে পোশাক গায়ে আটকে যাবে — নড়াচড়া করা যাবে না।',
      revealSegments: const [3, 2],
    ),
    DraftStep(
      pointId: 'waist_cb',
      instruction:
          'কোমরের কেন্দ্র বসাও: সেন্টার ব্যাক ধরে ওপর থেকে ${fmtInch(input.backLength)} নিচে — '
          'এটাই পেছনের দৈর্ঘ্য।',
      why: 'কোমরের রেখা ভুল জায়গায় হলে পুরো ফিটিংটাই ভুল জায়গায় চাপ দেবে।',
      revealSegments: const [6],
    ),
    DraftStep(
      pointId: 'waist_side',
      instruction:
          'কোমরের পাশের পয়েন্ট বসাও: কোমরের রেখায় কেন্দ্র থেকে ${fmtInch(draft.halfWaist)} ডানে। '
          'অর্ধ-কোমর = কোমর ÷ 2 + ইজ় 1" = 15 + 1 = ${fmtInch(draft.halfWaist)}।',
      why:
          'বুক ${fmtInch(draft.halfBust)} থেকে কোমর ${fmtInch(draft.halfWaist)} — এই '
          '${fmtInch(draft.waistSuppression)} চাপই (Suppression) পোশাককে শরীরের আকার দেয়।',
      revealSegments: const [5, 4],
    ),
    DraftStep(
      pointId: 'back_neck',
      instruction:
          'পেছনের গলার গভীরতা বসাও: সেন্টার ব্যাকে ওপর থেকে মাত্র '
          '${fmtInch(draft.backNeckDepth)} নিচে। পেছনের গলা প্রায় সোজা থাকে।',
      why: 'পেছনের গলা বেশি গভীর হলে কলার পেছনে ঝুলে যাবে।',
      revealSegments: const [7],
    ),
    DraftStep(
      pointId: 'front_neck',
      instruction:
          'সামনের গলার গভীরতা বসাও: সেন্টার লাইনে ওপর থেকে ${fmtInch(draft.frontNeckDepth)} নিচে। '
          'সামনের গলা = গলা ÷ 6 + 1 = ${fmtInch(draft.frontNeckDepth)} — পেছনের চেয়ে অনেক গভীর।',
      why:
          'সামনে-পেছনে গলার গভীরতা উল্টে গেলে স্যাম্পল বাতিল — এটা ফ্যাক্টরির সবচেয়ে সাধারণ ভুলগুলোর একটা।',
      revealSegments: const [8],
    ),
  ];

  return DraftExercise(
    id: 'bodice',
    title: 'বেসিক বডিস ব্লক',
    subtitle: 'বুক 38", কোমর 30", গলা 15" — ৯টি পয়েন্ট নিজে বসাও',
    frameWidth: draft.halfBust,
    frameHeight: input.backLength,
    points: points,
    segments: segments,
    labels: const [
      DraftLabel(text: 'গলা', x: 3.2, y: 0.4),
      DraftLabel(text: 'বুক', x: 17.5, y: 10.4),
      DraftLabel(text: 'কোমর', x: 12.5, y: 15),
    ],
    steps: steps,
  );
}

/// হাতা নিজে আঁকার অনুশীলন — ৫টি পয়েন্ট।
///
/// sleeve.dart-এর মাপ: আর্মহোল ১৮", হাতার দৈর্ঘ্য ২৪" → ক্যাপের
/// উচ্চতা ৪.৫", হাতার প্রস্থ ১০", কাফ ৬"। আকৃতি diagrams.dart-এর
/// SleeveDrawing-এর মতোই।
DraftExercise sleeveDraftExercise() {
  const input = SleeveInput(armholeCirc: 18, sleeveLength: 24);
  final draft = calculateSleeve(input);
  final totalHeight = input.sleeveLength + draft.capHeight;
  final cuffInset = (draft.sleeveWidth - draft.cuffWidth) / 2;

  final points = [
    DraftPoint(id: 'bicep_left', name: 'বাইসেপের বাঁ মাথা', x: 0, y: draft.capHeight),
    DraftPoint(
      id: 'bicep_right',
      name: 'বাইসেপের ডান মাথা',
      x: draft.sleeveWidth,
      y: draft.capHeight,
    ),
    DraftPoint(
      id: 'cap_top',
      name: 'ক্যাপের মাথা',
      x: draft.sleeveWidth / 2,
      y: 0,
    ),
    DraftPoint(
      id: 'cuff_left',
      name: 'কাফের বাঁ মাথা',
      x: cuffInset,
      y: totalHeight,
    ),
    DraftPoint(
      id: 'cuff_right',
      name: 'কাফের ডান মাথা',
      x: cuffInset + draft.cuffWidth,
      y: totalHeight,
    ),
  ];

  final segments = [
    // 0: বাইসেপ রেখা।
    const DraftSegment(
      fromId: 'bicep_left',
      toId: 'bicep_right',
      kind: SegmentKind.guide,
    ),
    // 1: ক্যাপের বাঁক (SleeveDrawing-এর কন্ট্রোল পয়েন্ট)।
    DraftSegment(
      fromId: 'bicep_left',
      toId: 'bicep_right',
      kind: SegmentKind.curve,
      controlX: draft.sleeveWidth / 2,
      controlY: -draft.capHeight * 0.4,
    ),
    // 2: বাঁ পাশের সেলাই।
    const DraftSegment(fromId: 'bicep_left', toId: 'cuff_left'),
    // 3: ডান পাশের সেলাই।
    const DraftSegment(fromId: 'bicep_right', toId: 'cuff_right'),
    // 4: কাফের রেখা।
    const DraftSegment(fromId: 'cuff_left', toId: 'cuff_right'),
  ];

  final steps = [
    DraftStep(
      pointId: 'bicep_left',
      instruction:
          'বাইসেপ রেখার বাঁ মাথা বসাও: বাঁদিকে, ওপর থেকে ${fmtInch(draft.capHeight)} নিচে। '
          'ক্যাপের উচ্চতা = আর্মহোল ÷ 4 = 18 ÷ 4 = ${fmtInch(draft.capHeight)}।',
      why: 'ক্যাপের উচ্চতা ঠিক করে হাতা কাঁধে কতটা উঁচু হয়ে বসবে।',
    ),
    DraftStep(
      pointId: 'bicep_right',
      instruction:
          'বাইসেপ রেখার ডান মাথা বসাও: বাঁ মাথা থেকে ${fmtInch(draft.sleeveWidth)} ডানে। '
          'হাতার প্রস্থ = আর্মহোল ÷ 2 + 1 = 9 + 1 = ${fmtInch(draft.sleeveWidth)}।',
      why: 'প্রস্থ কম হলে হাতে টান খাবে, বেশি হলে হাতা ঝুলে যাবে।',
      revealSegments: const [0],
    ),
    DraftStep(
      pointId: 'cap_top',
      instruction:
          'ক্যাপের সবচেয়ে উঁচু পয়েন্ট বসাও: ঠিক মাঝখানে (${fmtInch(draft.sleeveWidth / 2)} ডানে), '
          'একদম ওপরে। এখানেই ক্যাপ নচ বসে।',
      why:
          'ক্যাপ নচ কাঁধের সেলাইয়ের সঙ্গে মেলানো হয় — ভুল জায়গায় হলে হাতা ঘুরে যাবে।',
      revealSegments: const [1],
    ),
    DraftStep(
      pointId: 'cuff_left',
      instruction:
          'কাফের বাঁ মাথা বসাও: একদম নিচে, বাঁদিক থেকে ${fmtInch(cuffInset)} ডানে। '
          'কাফ মাঝখানে থাকে, তাই দুই পাশে সমান জায়গা ছাড়তে হয়।',
      why: 'কাফ মাঝখানে না থাকলে হাতার নিচটা একদিকে বেঁকে যাবে।',
      revealSegments: const [2],
    ),
    DraftStep(
      pointId: 'cuff_right',
      instruction:
          'কাফের ডান মাথা বসাও: কাফের বাঁ মাথা থেকে ${fmtInch(draft.cuffWidth)} ডানে। '
          'কাফের প্রস্থ = হাতার প্রস্থ − 4 = ${fmtInch(draft.cuffWidth)}।',
      why: 'কাফ হাতের কবজির মাপ — বেশি বড় হলে ঝুলবে, ছোট হলে হাত ঢুকবে না।',
      revealSegments: const [3, 4],
    ),
  ];

  return DraftExercise(
    id: 'sleeve',
    title: 'হাতা (Sleeve)',
    subtitle: 'আর্মহোল 18", দৈর্ঘ্য 24" — ৫টি পয়েন্ট নিজে বসাও',
    frameWidth: draft.sleeveWidth,
    frameHeight: totalHeight,
    points: points,
    segments: segments,
    labels: [
      const DraftLabel(text: 'ক্যাপ', x: 5.6, y: 0.4),
      DraftLabel(text: 'কাফ', x: 8.4, y: totalHeight - 1.2),
    ],
    steps: steps,
  );
}

/// প্যান্টের সামনের পা নিজে আঁকার অনুশীলন — ৯টি পয়েন্ট।
///
/// trouser.dart-এর মাপ: কোমর ৩২, নিতম্ব ৩৮, ইনসিম ৩০, আউটসিম ৪০
/// → সামনের কোমর ৮.৫, সামনের নিতম্ব ১০, রাইজ ১০.৫, ফর্ক ৩.১৭,
/// হাঁটু ৪.৭৫, তলা ৪.৫, হাঁটুর দূরত্ব ২৫.৫। আকৃতি diagrams.dart-এর
/// TrouserDrawing-এর মতোই।
DraftExercise trouserDraftExercise() {
  const input = TrouserInput(waist: 32, hip: 38, inseam: 30, outseam: 40);
  final draft = calculateTrouser(input);

  final points = [
    const DraftPoint(id: 'waist_cf', name: 'কোমরের সামনের কেন্দ্র', x: 0, y: 0),
    DraftPoint(
      id: 'waist_side',
      name: 'কোমরের পাশ',
      x: draft.frontWaistWidth,
      y: 0,
    ),
    DraftPoint(id: 'rise_cf', name: 'রাইজের রেখার কেন্দ্র', x: 0, y: draft.frontRise),
    DraftPoint(
      id: 'hip_side',
      name: 'নিতম্বের পাশ',
      x: draft.frontHipWidth,
      y: draft.frontRise,
    ),
    DraftPoint(
      id: 'fork_tip',
      name: 'ফর্কের মাথা',
      x: draft.frontFork,
      y: draft.frontRise,
    ),
    DraftPoint(
      id: 'knee_cf',
      name: 'হাঁটুর রেখার কেন্দ্র',
      x: 0,
      y: draft.kneeFromWaist,
    ),
    DraftPoint(
      id: 'knee_side',
      name: 'হাঁটুর পাশ',
      x: draft.frontKneeWidth,
      y: draft.kneeFromWaist,
    ),
    DraftPoint(
      id: 'bottom_inner',
      name: 'তলার ভেতরের মাথা',
      x: 0,
      y: input.outseam,
    ),
    DraftPoint(
      id: 'bottom_side',
      name: 'তলার পাশের মাথা',
      x: draft.frontBottomWidth,
      y: input.outseam,
    ),
  ];

  final segments = [
    // 0: কোমরের রেখা।
    const DraftSegment(fromId: 'waist_cf', toId: 'waist_side'),
    // 1: পাশের ওপরের অংশ।
    const DraftSegment(fromId: 'waist_side', toId: 'hip_side'),
    // 2: নিতম্ব থেকে হাঁটু।
    const DraftSegment(fromId: 'hip_side', toId: 'knee_side'),
    // 3: হাঁটু থেকে তলা।
    const DraftSegment(fromId: 'knee_side', toId: 'bottom_side'),
    // 4: তলার রেখা।
    const DraftSegment(fromId: 'bottom_side', toId: 'bottom_inner'),
    // 5: ভেতরের সেলাই।
    const DraftSegment(fromId: 'bottom_inner', toId: 'fork_tip'),
    // 6: ফর্কের বাঁক (TrouserDrawing-এর কন্ট্রোল পয়েন্ট)।
    DraftSegment(
      fromId: 'fork_tip',
      toId: 'waist_cf',
      kind: SegmentKind.curve,
      controlX: draft.frontFork * 0.4,
      controlY: draft.frontRise * 0.5,
    ),
    // 7: রাইজের রেখা।
    const DraftSegment(
      fromId: 'rise_cf',
      toId: 'hip_side',
      kind: SegmentKind.guide,
    ),
    // 8: হাঁটুর রেখা।
    const DraftSegment(
      fromId: 'knee_cf',
      toId: 'knee_side',
      kind: SegmentKind.guide,
    ),
  ];

  final steps = [
    const DraftStep(
      pointId: 'waist_cf',
      instruction:
          'শুরুটা বসাও: বাঁদিকের ওপরের কোণায় ট্যাপ করো — কোমরের সামনের কেন্দ্র (0, 0)।',
      why: 'প্যান্টের সব মাপ এই কেন্দ্রের লাইন থেকে ধরা হয়।',
    ),
    DraftStep(
      pointId: 'waist_side',
      instruction:
          'কোমরের পাশের পয়েন্ট বসাও: ওপরের রেখায় কেন্দ্র থেকে '
          '${fmtInch(draft.frontWaistWidth)} ডানে। সামনের কোমর = কোমর ÷ 4 + 0.5 = '
          '8 + 0.5 = ${fmtInch(draft.frontWaistWidth)}।',
      why: 'চার ভাগের এক ভাগ — কারণ সামনে-পেছনে, বাঁ-ডান মিলে চারটা অংশ।',
      revealSegments: const [0],
    ),
    DraftStep(
      pointId: 'rise_cf',
      instruction:
          'রাইজের রেখার কেন্দ্র বসাও: কেন্দ্রের লাইন ধরে কোমর থেকে '
          '${fmtInch(draft.frontRise)} নিচে। রাইজ = নিতম্ব ÷ 4 + 1 = 9.5 + 1 = '
          '${fmtInch(draft.frontRise)}।',
      why:
          'রাইজ কম হলে বসলে টান খাবে, বেশি হলে কুঁচকিতে কাপড় ঝুলবে।',
    ),
    DraftStep(
      pointId: 'hip_side',
      instruction:
          'নিতম্বের পাশের পয়েন্ট বসাও: রাইজের রেখায় কেন্দ্র থেকে '
          '${fmtInch(draft.frontHipWidth)} ডানে। সামনের নিতম্ব = নিতম্ব ÷ 4 + 0.5 = '
          '${fmtInch(draft.frontHipWidth)}।',
      why: 'নিতম্ব কোমরের চেয়ে চওড়া — তাই পাশের রেখা বাইরে বেরিয়ে যায়।',
      revealSegments: const [7, 1],
    ),
    DraftStep(
      pointId: 'fork_tip',
      instruction:
          'ফর্কের মাথা বসাও: রাইজের রেখায় কেন্দ্র থেকে ${fmtInch(draft.frontFork)} ডানে। '
          'সামনের ফর্ক = নিতম্ব ÷ 12 = 38 ÷ 12 ≈ ${fmtInch(draft.frontFork)}। '
          'এখানেই দুই পা মেশে।',
      why:
          'ফর্ক ছোট হলে হাঁটতে টান খাবে, বড় হলে কুঁচকিতে ভাঁজ পড়বে।',
      revealSegments: const [6],
    ),
    DraftStep(
      pointId: 'knee_cf',
      instruction:
          'হাঁটুর রেখার কেন্দ্র বসাও: কেন্দ্রের লাইন ধরে কোমর থেকে '
          '${fmtInch(draft.kneeFromWaist)} নিচে। হাঁটুর দূরত্ব = রাইজ + ইনসিম ÷ 2 = '
          '${fmtInch(draft.frontRise)} + 15 = ${fmtInch(draft.kneeFromWaist)}।',
      why: 'হাঁটুর রেখা ঠিক জায়গায় না হলে প্যান্টের পা বেঁকে দেখাবে।',
    ),
    DraftStep(
      pointId: 'knee_side',
      instruction:
          'হাঁটুর পাশের পয়েন্ট বসাও: হাঁটুর রেখায় কেন্দ্র থেকে '
          '${fmtInch(draft.frontKneeWidth)} ডানে। সামনের হাঁটু = নিতম্ব ÷ 8 = '
          '${fmtInch(draft.frontKneeWidth)}।',
      why: 'পা নিচের দিকে সরু হয় — নিতম্ব 10" থেকে হাঁটুতে 4.75"।',
      revealSegments: const [8, 2],
    ),
    DraftStep(
      pointId: 'bottom_inner',
      instruction:
          'পায়ের তলার ভেতরের মাথা বসাও: একদম নিচে বাঁদিকে, কোমর থেকে '
          '${fmtInch(input.outseam)} নিচে — এটাই আউটসিম, প্যান্টের মোট দৈর্ঘ্য।',
      why: 'আউটসিমই ঠিক করে প্যান্ট কত লম্বা হবে।',
      revealSegments: const [5],
    ),
    DraftStep(
      pointId: 'bottom_side',
      instruction:
          'পায়ের তলার পাশের মাথা বসাও: তলার রেখায় ভেতরের মাথা থেকে '
          '${fmtInch(draft.frontBottomWidth)} ডানে। সামনের তলা = নিতম্ব ÷ 8 − 0.25 = '
          '${fmtInch(draft.frontBottomWidth)}।',
      why: 'তলার প্রস্থই প্যান্টের স্টাইল — সরু মানে স্লিম, চওড়া মানে ঢিলা।',
      revealSegments: const [4, 3],
    ),
  ];

  return DraftExercise(
    id: 'trouser',
    title: 'প্যান্টের সামনের পা',
    subtitle: 'কোমর 32", নিতম্ব 38", দৈর্ঘ্য 40" — ৯টি পয়েন্ট নিজে বসাও',
    frameWidth: draft.frontHipWidth,
    frameHeight: input.outseam,
    points: points,
    segments: segments,
    labels: [
      const DraftLabel(text: 'কোমর', x: 6, y: 0.6),
      DraftLabel(text: 'নিতম্ব', x: 7.5, y: draft.frontRise - 1),
      DraftLabel(text: 'হাঁটু', x: 5.4, y: draft.kneeFromWaist - 0.6),
      const DraftLabel(text: 'তলা', x: 5.4, y: 38.8),
    ],
    steps: steps,
  );
}

/// নিজে আঁকো / দেখে শেখো — তিনটি পোশাকের অনুশীলন।
List<DraftExercise> get draftExercises => [
  bodiceDraftExercise(),
  sleeveDraftExercise(),
  trouserDraftExercise(),
];

// ---------------------------------------------------------------------------
// ট্যাপ যাচাই (Tap checking)
// ---------------------------------------------------------------------------

/// ট্যাপের ফল — ঠিক, নাকি কোন দিকে সরে গেছে।
enum TapVerdict {
  correct,

  /// ট্যাপ বাঁয়ে পড়েছে — ডানে যেতে হবে।
  tooLeft,

  /// ট্যাপ ডানে পড়েছে — বাঁয়ে যেতে হবে।
  tooRight,

  /// ট্যাপ ওপরে পড়েছে — নিচে যেতে হবে।
  tooUp,

  /// ট্যাপ নিচে পড়েছে — ওপরে যেতে হবে।
  tooDown,
}

/// একটি ট্যাপের যাচাইয়ের ফল।
class TapCheck {
  final TapVerdict verdict;

  /// ট্যাপ − লক্ষ্য (ইঞ্চিতে)। ধনাত্মক মানে ডানে/নিচে।
  final double dx;
  final double dy;

  /// লক্ষ্য থেকে দূরত্ব (ইঞ্চিতে)।
  final double distance;

  const TapCheck({
    required this.verdict,
    required this.dx,
    required this.dy,
    required this.distance,
  });

  bool get isCorrect => verdict == TapVerdict.correct;
}

/// ট্যাপের সহনশীলতা (Tolerance) — লক্ষ্য থেকে ০.৭৫"-এর মধ্যে
/// ট্যাপ পড়লেই ঠিক। আঙুলের ট্যাপের জন্য ন্যায্য সীমা; গ্রিডের
/// ১" ঘরের মধ্যে পড়লেই প্রায় ঠিক ধরা হয়।
const double tapToleranceInch = 0.75;

/// ট্যাপটা লক্ষ্য পয়েন্টের কতটা কাছে পড়েছে যাচাই করে।
TapCheck checkTap({
  required double tapX,
  required double tapY,
  required DraftPoint target,
  double tolerance = tapToleranceInch,
}) {
  final dx = tapX - target.x;
  final dy = tapY - target.y;
  final distance = math.sqrt(dx * dx + dy * dy);
  final TapVerdict verdict;
  if (distance <= tolerance) {
    verdict = TapVerdict.correct;
  } else if (dx.abs() >= dy.abs()) {
    verdict = dx < 0 ? TapVerdict.tooLeft : TapVerdict.tooRight;
  } else {
    verdict = dy < 0 ? TapVerdict.tooUp : TapVerdict.tooDown;
  }
  return TapCheck(verdict: verdict, dx: dx, dy: dy, distance: distance);
}

/// ট্যাপের ফলের বাংলা বার্তা — কোন দিকে সরতে হবে।
String tapFeedbackBangla(TapCheck check) {
  return switch (check.verdict) {
    TapVerdict.correct => 'ঠিক হয়েছে!',
    TapVerdict.tooLeft => 'আরেকটু ডানে যাও',
    TapVerdict.tooRight => 'আরেকটু বাঁয়ে যাও',
    TapVerdict.tooUp => 'আরেকটু নিচে যাও',
    TapVerdict.tooDown => 'আরেকটু ওপরে যাও',
  };
}

// ---------------------------------------------------------------------------
// ভুল ধরো (Mistake spotting)
// ---------------------------------------------------------------------------

/// একটি ভুল-ধরার অনুশীলন — ছবিতে একটাই ভুল আছে, ট্যাপ করে ধরতে হবে।
class MistakeExercise {
  final String id;
  final String title;

  /// বাংলায় প্রশ্ন — কী খুঁজতে হবে।
  final String question;

  final double frameWidth;
  final double frameHeight;
  final List<DraftPoint> points;
  final List<DraftSegment> segments;
  final List<DraftLabel> labels;

  /// ভুলের জায়গা (ইঞ্চিতে) আর গ্রহণযোগ্য ব্যাসার্ধ।
  final double errorX;
  final double errorY;
  final double errorRadius;

  /// ভুলটা কী আর ফ্যাক্টরিতে কেন সমস্যা হয় — বাংলায়।
  final String explanation;

  const MistakeExercise({
    required this.id,
    required this.title,
    required this.question,
    required this.frameWidth,
    required this.frameHeight,
    required this.points,
    required this.segments,
    this.labels = const [],
    required this.errorX,
    required this.errorY,
    this.errorRadius = 2.5,
    required this.explanation,
  });
}

/// ট্যাপটা ভুলের জায়গায় পড়েছে কি না।
bool isMistakeTapCorrect(MistakeExercise exercise, double tapX, double tapY) {
  final dx = tapX - exercise.errorX;
  final dy = tapY - exercise.errorY;
  return math.sqrt(dx * dx + dy * dy) <= exercise.errorRadius;
}

// ---------------------------------------------------------------------------
// ধাপ সাজাও (Step ordering)
// ---------------------------------------------------------------------------

/// একটি ধাপ-সাজানোর অনুশীলন — [steps] সঠিক ক্রমে লেখা।
class OrderExercise {
  final String id;
  final String title;
  final String subtitle;

  /// ধাপগুলো সঠিক ক্রমে।
  final List<String> steps;

  /// শেষে দেখানোর ব্যাখ্যা — ক্রমটা কেন এমন।
  final String explanation;

  const OrderExercise({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.steps,
    required this.explanation,
  });
}

/// ধাপগুলো এলোমেলো ক্রমে দেখানোর সূচক — [seed] দিলে একই এলোমেলো
/// ক্রম বারবার পাওয়া যায় (টেস্টের জন্য)। কখনোই সঠিক ক্রমে
/// ফেরত দেয় না (১-এর বেশি ধাপ থাকলে)।
List<int> shuffledStepOrder(OrderExercise exercise, int seed) {
  final order = List<int>.generate(exercise.steps.length, (i) => i);
  order.shuffle(math.Random(seed));
  var isIdentity = true;
  for (var i = 0; i < order.length; i++) {
    if (order[i] != i) {
      isIdentity = false;
      break;
    }
  }
  if (isIdentity && order.length > 1) {
    final first = order[0];
    order[0] = order[1];
    order[1] = first;
  }
  return order;
}

/// ট্যাপ করা ধাপটা এখনকার সঠিক ধাপ কি না — [alreadyPlaced]টা ধাপ
/// ইতিমধ্যে ঠিকমতো বসানো হয়েছে।
bool isOrderTapCorrect(
  OrderExercise exercise,
  int alreadyPlaced,
  int tappedStepIndex,
) {
  return tappedStepIndex == alreadyPlaced &&
      alreadyPlaced < exercise.steps.length;
}

// ---------------------------------------------------------------------------
// মাপ বদলে দেখো (Measurement playground)
// ---------------------------------------------------------------------------

/// প্লেগ্রাউন্ডের হিসাব — বডিস ড্রাফট + হাতার আনুমানিক মাপ।
class PlaygroundReadout {
  final BodiceDraft draft;

  /// বুক থেকে আর্মহোলের পরিধির আনুমানিক হিসাব (sleeve.dart)।
  final double armholeCircEstimate;

  /// সেই আর্মহোল থেকে হাতার ড্রাফট।
  final SleeveDraft sleeve;

  const PlaygroundReadout({
    required this.draft,
    required this.armholeCircEstimate,
    required this.sleeve,
  });
}

/// মাপ থেকে প্লেগ্রাউন্ডের সব সংখ্যা বের করে।
PlaygroundReadout playgroundReadout(
  BodiceInput input, {
  double sleeveLength = 24,
}) {
  final armholeCirc = estimateArmholeCirc(input.chest);
  return PlaygroundReadout(
    draft: calculateBodice(input),
    armholeCircEstimate: armholeCirc,
    sleeve: calculateSleeve(
      SleeveInput(armholeCirc: armholeCirc, sleeveLength: sleeveLength),
    ),
  );
}

/// মাপ বদলালে কী বদলায় আর কেন — বাংলায় নোটের তালিকা।
///
/// [before] থেকে [after]-এ গেলে যেসব মাপ বদলেছে, প্রতিটার জন্য
/// একটা নোট (সংখ্যাসহ)। কিছু না বদলালে খালি তালিকা।
List<String> playgroundChangeNotes(BodiceInput before, BodiceInput after) {
  final notes = <String>[];
  final b = calculateBodice(before);
  final a = calculateBodice(after);

  if (after.chest != before.chest) {
    final direction = after.chest > before.chest ? 'বাড়ালে' : 'কমালে';
    notes.add(
      'বুক ${fmtInch(before.chest)} → ${fmtInch(after.chest)} $direction অর্ধ-বুক '
      '${fmtInch(b.halfBust)} → ${fmtInch(a.halfBust)} হয়, আর আর্মহোল গভীরতা '
      '${fmtInch(b.armholeDepth)} → ${fmtInch(a.armholeDepth)} — বুক বাড়লে হাতা বসানোর '
      'জায়গাও গভীর হয়।',
    );
  }
  if (after.waist != before.waist) {
    final direction = after.waist > before.waist ? 'বাড়ালে' : 'কমালে';
    final effect = after.waist > before.waist
        ? 'চাপ কমে — পোশাক ঢিলা হয়'
        : 'চাপ বাড়ে — ফিটিং টাইট হয়, ডার্ট বড় লাগে';
    notes.add(
      'কোমর ${fmtInch(before.waist)} → ${fmtInch(after.waist)} $direction অর্ধ-কোমর '
      '${fmtInch(b.halfWaist)} → ${fmtInch(a.halfWaist)} হয়, কোমরের চাপ (Suppression) '
      '${fmtInch(b.waistSuppression)} → ${fmtInch(a.waistSuppression)} — $effect।',
    );
  }
  if (after.hip != before.hip) {
    final direction = after.hip > before.hip ? 'বাড়ালে' : 'কমালে';
    notes.add(
      'নিতম্ব ${fmtInch(before.hip)} → ${fmtInch(after.hip)} $direction অর্ধ-নিতম্ব '
      '${fmtInch(b.halfHip)} → ${fmtInch(a.halfHip)} হয় — নিচের অংশ সেই অনুযায়ী '
      'চওড়া বা সরু হয়।',
    );
  }
  if (after.backLength != before.backLength) {
    final direction = after.backLength > before.backLength
        ? 'বাড়ালে'
        : 'কমালে';
    final effect = after.backLength > before.backLength
        ? 'কোমরের রেখা নিচে নামে — বডিস লম্বা হয়'
        : 'কোমরের রেখা ওপরে ওঠে — বডিস ছোট হয়';
    notes.add(
      'পেছনের দৈর্ঘ্য ${fmtInch(before.backLength)} → ${fmtInch(after.backLength)} '
      '$direction $effect।',
    );
  }
  return notes;
}

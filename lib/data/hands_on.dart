library;

/// হাতে-কলমে শেখা (Hands-on) — v1.8.0-এর অনুশীলন ডেটা।
///
/// দুটি মোডের ডেটা এখানে: "ভুল ধরো" (Mistake spotting) আর
/// "ধাপ সাজাও" (Step ordering)। ছবিগুলো lib/core/hands_on.dart-এর
/// একই মাপে আঁকা — বুক ৩৮", কোমর ৩০", গলা ১৫" (handsOnBodiceInput) —
/// আর সব স্থানাঙ্ক lib/core/bodice.dart / sleeve.dart-এর সূত্র থেকে
/// হিসাব করা, হাতে বসানো নয়। ফলে ড্রাফটের সংখ্যা বদলালে ছবিও
/// সঙ্গে সঙ্গে বদলে যাবে।
///
/// প্রতিটি "ভুল ধরো" ছবিতে ঠিক একটাই ভুল আছে। বাকি সব — গ্রেইনলাইন,
/// নচ, ডার্ট, টুকরোর নাম — ঠিক জায়গায় আছে, যাতে নতুনরা ভুলটা
/// খুঁজতে গিয়ে সঠিক প্যাটার্নটাও চিনে ফেলে।

import '../core/bodice.dart';
import '../core/hands_on.dart';
import '../core/sleeve.dart';

// ---------------------------------------------------------------------------
// সঠিক বডিসের টুকরো (ভিত্তি) — প্রতিটি অনুশীলন এখান থেকে একটা ভুল বসায়
// ---------------------------------------------------------------------------

/// গ্রেইনলাইন কীভাবে আঁকা হবে।
enum _Grainline { vertical, horizontal, missing }

/// একটি আঁকা টুকরোর অংশগুলো — পয়েন্ট, রেখা আর লেবেল।
class _Piece {
  final List<DraftPoint> points;
  final List<DraftSegment> segments;
  final List<DraftLabel> labels;

  const _Piece(this.points, this.segments, this.labels);
}

/// সঠিক পেছনের বডিসের টুকরো বানায়; প্যারামিটার দিয়ে একটা করে
/// ভুল বসানো যায়। ফ্রেম: অর্ধ-বুক (২১") × পেছনের দৈর্ঘ্য (১৬")।
///
/// সঠিক টুকরোতে থাকে: বাইরের রেখা (গলার বাঁক, কাঁধ, আর্মহোল,
/// পাশের সেলাই, কোমর, সেন্টার ব্যাক), বুকের গাইড রেখা, মাঝখানে
/// খাড়া গ্রেইনলাইন, কোমরের রেখায় নচ, ওপরের দিকে মুখ করা কোমরের
/// ডার্ট, আর দুটি লেবেল — টুকরোর নাম 'পেছন (Back)' ও
/// 'Pattern শিখি — বডিস'।
_Piece _bodicePiece({
  _Grainline grainline = _Grainline.vertical,
  bool notchOnShoulder = false,
  bool dartToSide = false,
  bool pieceName = true,
  bool deepNeck = false,
  bool cbSlanted = false,
  bool waistSlanted = false,
}) {
  final input = handsOnBodiceInput;
  final draft = calculateBodice(input);

  // কোমরের পাশের পয়েন্ট — ভুল সংস্করণে ২" ওপরে উঠে যায়।
  final waistSideY = waistSlanted ? input.backLength - 2 : input.backLength;
  // গলার গভীরতা — পেছনে অগভীর (০.৭৫"), সামনের মতো গভীর হলে ভুল।
  final neckDepth = deepNeck ? draft.frontNeckDepth : draft.backNeckDepth;
  // ডার্টের মাথা (apex) — সঠিক হলে ওপরে বুকের দিকে, ভুল হলে
  // পাশের সেলাইয়ের দিকে।
  final dartApexX = dartToSide ? draft.halfWaist - 2 : draft.halfWaist / 2;
  final dartApexY = dartToSide
      ? input.backLength - 2.5
      : draft.armholeDepth + 0.5;
  // নচ — সঠিক হলে কোমরের রেখায়, ভুল হলে কাঁধের রেখায়।
  final notchX = notchOnShoulder
      ? (draft.neckWidth + draft.neckWidth + input.shoulder) / 2
      : draft.halfWaist * 0.75;
  final notchY = notchOnShoulder
      ? draft.shoulderDropBack / 2
      : input.backLength - (waistSlanted ? (notchX / draft.halfWaist) * 2 : 0);

  final points = <DraftPoint>[
    DraftPoint(id: 'back_neck', name: 'পেছনের গলা', x: 0, y: neckDepth),
    DraftPoint(id: 'neck_side', name: 'গলার পাশ', x: draft.neckWidth, y: 0),
    DraftPoint(
      id: 'shoulder_tip',
      name: 'কাঁধের মাথা',
      x: draft.neckWidth + input.shoulder,
      y: draft.shoulderDropBack,
    ),
    DraftPoint(
      id: 'bust_cb',
      name: 'বুকের রেখার কেন্দ্র',
      x: 0,
      y: draft.armholeDepth,
    ),
    DraftPoint(
      id: 'bust_side',
      name: 'বুকের পাশ',
      x: draft.halfBust,
      y: draft.armholeDepth,
    ),
    DraftPoint(
      id: 'waist_cb',
      name: 'কোমরের কেন্দ্র',
      x: 0,
      y: input.backLength,
    ),
    DraftPoint(
      id: 'waist_side',
      name: 'কোমরের পাশ',
      x: draft.halfWaist,
      y: waistSideY,
    ),
    // কোমরের ডার্টের দুই পা — কোমরের রেখায়।
    DraftPoint(
      id: 'dart_left',
      name: 'ডার্টের বাঁ পা',
      x: draft.halfWaist / 2 - 1,
      y: input.backLength,
    ),
    DraftPoint(
      id: 'dart_right',
      name: 'ডার্টের ডান পা',
      x: draft.halfWaist / 2 + 1,
      y: input.backLength,
    ),
    DraftPoint(id: 'notch_base', name: 'নচ', x: notchX, y: notchY),
    DraftPoint(
      id: 'notch_tip',
      name: 'নচের মাথা',
      x: notchX + (notchOnShoulder ? 0.3 : 0),
      y: notchY + (notchOnShoulder ? 0.85 : -0.8),
    ),
  ];

  if (cbSlanted) {
    // সেন্টার ব্যাকের ওপরের মাথা ডানে সরে গেছে — রেখাটা বাঁকা।
    points.add(
      const DraftPoint(id: 'cb_top', name: 'সেন্টার ব্যাকের মাথা', x: 3, y: 0),
    );
  }

  // গ্রেইনলাইন: সঠিক হলে টুকরোর মাঝখানে খাড়া (সেন্টার ব্যাকের
  // সমান্তরাল), ভুল হলে আড়াআড়ি, আর না থাকলে কোনো পয়েন্টই নয়।
  final centreX = draft.halfBust / 2;
  final centreY = input.backLength / 2;
  switch (grainline) {
    case _Grainline.vertical:
      points.addAll([
        DraftPoint(id: 'grain_top', name: 'গ্রেইনলাইন', x: centreX, y: 2),
        DraftPoint(
          id: 'grain_bottom',
          name: 'গ্রেইনলাইন',
          x: centreX,
          y: input.backLength - 2,
        ),
      ]);
    case _Grainline.horizontal:
      points.addAll([
        DraftPoint(
          id: 'grain_left',
          name: 'গ্রেইনলাইন',
          x: centreX - 6.5,
          y: centreY,
        ),
        DraftPoint(
          id: 'grain_right',
          name: 'গ্রেইনলাইন',
          x: centreX + 3.5,
          y: centreY,
        ),
      ]);
    case _Grainline.missing:
      break;
  }

  final segments = <DraftSegment>[
    // গলার বাঁক।
    DraftSegment(
      fromId: 'back_neck',
      toId: 'neck_side',
      kind: SegmentKind.curve,
      controlX: deepNeck ? draft.neckWidth * 0.5 : draft.neckWidth * 0.4,
      controlY: deepNeck ? draft.frontNeckDepth : 0,
    ),
    // কাঁধের রেখা।
    const DraftSegment(fromId: 'neck_side', toId: 'shoulder_tip'),
    // আর্মহোলের বাঁক (hands_on.dart-এর কন্ট্রোল পয়েন্ট)।
    DraftSegment(
      fromId: 'shoulder_tip',
      toId: 'bust_side',
      kind: SegmentKind.curve,
      controlX: draft.backFrame + 2.5,
      controlY: draft.armholeDepth - 2,
    ),
    // বুকের গাইড রেখা।
    const DraftSegment(
      fromId: 'bust_cb',
      toId: 'bust_side',
      kind: SegmentKind.guide,
    ),
    // পাশের সেলাইয়ের বাঁক।
    DraftSegment(
      fromId: 'bust_side',
      toId: 'waist_side',
      kind: SegmentKind.curve,
      controlX: draft.halfBust - draft.waistSuppression * 0.25,
      controlY: (draft.armholeDepth + waistSideY) / 2,
    ),
    // কোমরের রেখা।
    const DraftSegment(fromId: 'waist_cb', toId: 'waist_side'),
    // সেন্টার ব্যাক — সঠিক হলে খাড়া, ভুল হলে বাঁকা।
    DraftSegment(fromId: 'waist_cb', toId: cbSlanted ? 'cb_top' : 'back_neck'),
    // কোমরের ডার্ট।
    DraftSegment(
      fromId: 'dart_left',
      toId: 'dart_right',
      kind: SegmentKind.dart,
      controlX: dartApexX,
      controlY: dartApexY,
    ),
    // নচ।
    const DraftSegment(
      fromId: 'notch_base',
      toId: 'notch_tip',
      kind: SegmentKind.notch,
    ),
  ];

  switch (grainline) {
    case _Grainline.vertical:
      segments.add(
        const DraftSegment(
          fromId: 'grain_top',
          toId: 'grain_bottom',
          kind: SegmentKind.grainline,
        ),
      );
    case _Grainline.horizontal:
      segments.add(
        const DraftSegment(
          fromId: 'grain_left',
          toId: 'grain_right',
          kind: SegmentKind.grainline,
        ),
      );
    case _Grainline.missing:
      break;
  }

  final labels = <DraftLabel>[
    if (pieceName) const DraftLabel(text: 'পেছন (Back)', x: 3.5, y: 5),
    const DraftLabel(text: 'Pattern শিখি — বডিস', x: 3.5, y: 7.5),
  ];

  return _Piece(points, segments, labels);
}

/// বডিসের ভুল-ধরার অনুশীলন বানায় — ফ্রেম অর্ধ-বুক × পেছনের দৈর্ঘ্য।
MistakeExercise _bodiceMistake({
  required String id,
  required String title,
  required _Piece piece,
  required double errorX,
  required double errorY,
  required String explanation,
  String question = 'এই প্যাটার্নে একটা ভুল আছে — ভুলের জায়গায় ট্যাপ করো।',
}) {
  final draft = calculateBodice(handsOnBodiceInput);
  return MistakeExercise(
    id: id,
    title: title,
    question: question,
    frameWidth: draft.halfBust,
    frameHeight: handsOnBodiceInput.backLength,
    points: piece.points,
    segments: piece.segments,
    labels: piece.labels,
    errorX: errorX,
    errorY: errorY,
    explanation: explanation,
  );
}

/// হাতার টুকরো — ক্যাপ নচ ভুল জায়গায় (বাইসেপের পাশে)।
/// ফ্রেম: হাতার প্রস্থ (১০") × মোট দৈর্ঘ্য (২৮.৫")।
MistakeExercise _sleeveCapNotchMistake() {
  const input = SleeveInput(armholeCirc: 18, sleeveLength: 24);
  final draft = calculateSleeve(input);
  final totalHeight = input.sleeveLength + draft.capHeight;
  final cuffInset = (draft.sleeveWidth - draft.cuffWidth) / 2;
  final centreX = draft.sleeveWidth / 2;

  final points = [
    DraftPoint(
      id: 'bicep_left',
      name: 'বাইসেপের বাঁ মাথা',
      x: 0,
      y: draft.capHeight,
    ),
    DraftPoint(
      id: 'bicep_right',
      name: 'বাইসেপের ডান মাথা',
      x: draft.sleeveWidth,
      y: draft.capHeight,
    ),
    DraftPoint(id: 'cap_top', name: 'ক্যাপের মাথা', x: centreX, y: 0),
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
    DraftPoint(
      id: 'grain_top',
      name: 'গ্রেইনলাইন',
      x: centreX,
      y: draft.capHeight + 2,
    ),
    DraftPoint(
      id: 'grain_bottom',
      name: 'গ্রেইনলাইন',
      x: centreX,
      y: totalHeight - 2,
    ),
    // ভুল নচ — বাইসেপের ডান মাথায়, ভেতরের দিকে টানা।
    DraftPoint(
      id: 'notch_base',
      name: 'নচ',
      x: draft.sleeveWidth,
      y: draft.capHeight,
    ),
    DraftPoint(
      id: 'notch_tip',
      name: 'নচের মাথা',
      x: draft.sleeveWidth - 0.8,
      y: draft.capHeight,
    ),
  ];

  final segments = [
    // বাইসেপের গাইড রেখা।
    const DraftSegment(
      fromId: 'bicep_left',
      toId: 'bicep_right',
      kind: SegmentKind.guide,
    ),
    // ক্যাপের বাঁক (hands_on.dart-এর কন্ট্রোল পয়েন্ট)।
    DraftSegment(
      fromId: 'bicep_left',
      toId: 'bicep_right',
      kind: SegmentKind.curve,
      controlX: centreX,
      controlY: -draft.capHeight * 0.4,
    ),
    const DraftSegment(fromId: 'bicep_left', toId: 'cuff_left'),
    const DraftSegment(fromId: 'bicep_right', toId: 'cuff_right'),
    const DraftSegment(fromId: 'cuff_left', toId: 'cuff_right'),
    const DraftSegment(
      fromId: 'grain_top',
      toId: 'grain_bottom',
      kind: SegmentKind.grainline,
    ),
    const DraftSegment(
      fromId: 'notch_base',
      toId: 'notch_tip',
      kind: SegmentKind.notch,
    ),
  ];

  return MistakeExercise(
    id: 'cap_notch_wrong',
    title: 'ভুল ধরো ৯ — হাতার টুকরো',
    question: 'এই প্যাটার্নে একটা ভুল আছে — ভুলের জায়গায় ট্যাপ করো।',
    frameWidth: draft.sleeveWidth,
    frameHeight: totalHeight,
    points: points,
    segments: segments,
    labels: const [
      DraftLabel(text: 'হাতা (Sleeve)', x: 3.2, y: 12),
      DraftLabel(text: 'Pattern শিখি — হাতা', x: 2.2, y: 15),
    ],
    // ভুলের জায়গা — বাইসেপের পাশে বসানো নচটা।
    errorX: draft.sleeveWidth,
    errorY: draft.capHeight,
    explanation:
        'ক্যাপ নচ বসেছে বাইসেপের পাশে, অথচ নচ থাকার কথা ক্যাপের '
        'সবচেয়ে উঁচু জায়গায়, ঠিক মাঝখানে। ফ্যাক্টরিতে অপারেটর এই '
        'নচ কাঁধের সেলাইয়ের সঙ্গে মিলিয়ে হাতা লাগায় — নচ পাশে '
        'থাকলে হাতা ঘুরে যাবে, সামনে-পেছনে ভাঁজ পড়বে আর স্যাম্পল '
        'বাতিল হবে। সঠিকটা: নচ সবসময় ক্যাপের মাথায়।',
  );
}

// ---------------------------------------------------------------------------
// ভুল ধরো — ৯টি অনুশীলন, প্রতিটিতে ঠিক একটা ভুল
// ---------------------------------------------------------------------------

/// "ভুল ধরো" অনুশীলনগুলো। শিরোনামে উত্তর দেওয়া নেই — নিজে খুঁজতে হয়।
List<MistakeExercise> get mistakeExercises {
  final input = handsOnBodiceInput;
  final draft = calculateBodice(input);
  final centreX = draft.halfBust / 2;
  final centreY = input.backLength / 2;

  return [
    // ১. গ্রেইনলাইন আড়াআড়ি।
    _bodiceMistake(
      id: 'grainline_horizontal',
      title: 'ভুল ধরো ১ — বডিসের টুকরো',
      piece: _bodicePiece(grainline: _Grainline.horizontal),
      // আড়াআড়ি গ্রেইনলাইনের মাঝখান।
      errorX: centreX - 1.5,
      errorY: centreY,
      explanation:
          'গ্রেইনলাইন আড়াআড়ি আঁকা হয়েছে, অথচ বডিসে গ্রেইনলাইন '
          'থাকে খাড়া — সেন্টার ব্যাকের সমান্তরালে। কাটিংয়ে এই রেখা '
          'ধরে কাপড়ের সুতো (গ্রেইন) মেলানো হয়; আড়াআড়ি হলে '
          'পোশাকটা পাশের দিকে টানবে, ধোয়ার পর বেঁকে যাবে আর '
          'ফিটিং নষ্ট হবে। সঠিকটা: গ্রেইনলাইন সবসময় খাড়া।',
    ),
    // ২. গ্রেইনলাইনই নেই।
    _bodiceMistake(
      id: 'grainline_missing',
      title: 'ভুল ধরো ২ — বডিসের টুকরো',
      piece: _bodicePiece(grainline: _Grainline.missing),
      question:
          'এই টুকরোতে একটা জরুরি রেখা নেই — যেখানে থাকার কথা, '
          'সেখানে ট্যাপ করো।',
      errorX: centreX,
      errorY: centreY,
      explanation:
          'এই টুকরোতে গ্রেইনলাইনই আঁকা হয়নি — টুকরোর মাঝখানে '
          'খাড়া তির-রেখাটা থাকার কথা। গ্রেইনলাইন না থাকলে '
          'কাটিং মাস্টার বুঝতে পারে না কাপড়ের সুতো কোন দিকে '
          'রাখতে হবে; ভুল দিকে কাটলে পোশাক বেঁকে যায় আর পুরো '
          'বান্ডিল বাতিল হতে পারে। সঠিকটা: প্রতিটি টুকরোতে '
          'গ্রেইনলাইন বাধ্যতামূলক।',
    ),
    // ৩. নচ কাঁধের রেখায়।
    _bodiceMistake(
      id: 'notch_wrong_place',
      title: 'ভুল ধরো ৩ — বডিসের টুকরো',
      piece: _bodicePiece(notchOnShoulder: true),
      // কাঁধের রেখার মাঝখানে বসানো নচটা।
      errorX: draft.neckWidth + input.shoulder / 2,
      errorY: draft.shoulderDropBack / 2,
      explanation:
          'নচ বসেছে কাঁধের রেখায়, অথচ এই টুকরোর নচ থাকার কথা '
          'কোমরের রেখায় — যেখানে সামনের টুকরোর সঙ্গে মিলিয়ে '
          'সেলাই হবে। নচ হলো সেলাইয়ের মিল-চিহ্ন; ভুল জায়গায় '
          'থাকলে অপারেটর ভুল জায়গা মিলিয়ে সেলাই করবে, কোমরের '
          'রেখা সামনে-পেছনে মিলবে না। সঠিকটা: নচ বসে যেখানে '
          'দুই টুকরো মেশে, সেখানে।',
    ),
    // ৪. ডার্টের মাথা পাশের সেলাইয়ের দিকে।
    _bodiceMistake(
      id: 'dart_wrong_direction',
      title: 'ভুল ধরো ৪ — বডিসের টুকরো',
      piece: _bodicePiece(dartToSide: true),
      // পাশের দিকে মুখ করা ডার্টের মাথা।
      errorX: draft.halfWaist - 2,
      errorY: input.backLength - 2.5,
      explanation:
          'কোমরের ডার্টের মাথা (apex) পাশের সেলাইয়ের দিকে '
          'মুখ করে আছে, অথচ ডার্টের মাথা যায় ওপরে, বুকের '
          'দিকে। ডার্ট কোমরের বাড়তি কাপড় গুটিয়ে শরীরের আকার '
          'দেয়; মাথা পাশে গেলে কাপড়টা ভুল জায়গায় গুটবে, '
          'পাশে ভাঁজ পড়বে আর ফিটিং বসবে না। সঠিকটা: কোমরের '
          'ডার্টের মাথা সবসময় বুকের দিকে।',
    ),
    // ৫. টুকরোর নাম নেই।
    _bodiceMistake(
      id: 'piece_name_missing',
      title: 'ভুল ধরো ৫ — বডিসের টুকরো',
      piece: _bodicePiece(pieceName: false),
      question:
          'এই টুকরোতে একটা জরুরি লেখা নেই — টুকরোর মাঝখানে '
          'ট্যাপ করো।',
      errorX: centreX,
      errorY: centreY,
      explanation:
          'টুকরোটায় নাম লেখা নেই — "পেছন (Back)" লেখাটা থাকার '
          'কথা। ফ্যাক্টরিতে শত শত টুকরো একসঙ্গে কাটা হয়; নাম '
          'না থাকলে কাটিং আর সেলাইয়ের লোক বুঝতে পারে না এটা '
          'সামনে না পেছনে, কোন সাইজের — ভুল টুকরো জোড়া লেগে '
          'পুরো লট নষ্ট হতে পারে। সঠিকটা: প্রতিটি টুকরোতে নাম, '
          'সাইজ আর স্টাইল নম্বর লিখতে হয়।',
    ),
    // ৬. নাম "পেছন" কিন্তু গলা সামনের মতো গভীর।
    _bodiceMistake(
      id: 'front_back_swapped',
      title: 'ভুল ধরো ৬ — বডিসের টুকরো',
      piece: _bodicePiece(deepNeck: true),
      // গভীর গলার বাঁকের ওপর।
      errorX: draft.neckWidth / 2,
      errorY: draft.frontNeckDepth * 0.6,
      explanation:
          'লেবেলে লেখা "পেছন (Back)", কিন্তু গলার বাঁক আঁকা '
          'হয়েছে সামনের মতো গভীর (${fmtInch(draft.frontNeckDepth)}) — '
          'পেছনের গলা হয় অগভীর, মাত্র ${fmtInch(draft.backNeckDepth)}। '
          'এভাবে কাটলে পেছনের গলা ঝুলে যাবে, কলার বসবে না, আর '
          'স্যাম্পল দেখেই বায়ার রিজেক্ট করবে। সঠিকটা: পেছনে '
          'অগভীর গলা, সামনে গভীর।',
    ),
    // ৭. সেন্টার ব্যাক বাঁকা।
    _bodiceMistake(
      id: 'cb_slanted',
      title: 'ভুল ধরো ৭ — বডিসের টুকরো',
      piece: _bodicePiece(cbSlanted: true),
      // বাঁকা সেন্টার ব্যাক রেখার মাঝখান।
      errorX: 1.5,
      errorY: centreY,
      explanation:
          'সেন্টার ব্যাকের রেখাটা বাঁকা — ওপরের মাথা ডানে সরে '
          'গেছে, অথচ সেন্টার ব্যাক থাকে একদম খাড়া। এই রেখা '
          'কাপড়ের ভাঁজের ওপর বসিয়ে কাটা হয়; বাঁকা হলে '
          'টুকরোটা দুই পাশে অসমান হবে, পোশাক একদিকে টানবে। '
          'সঠিকটা: সেন্টার ব্যাক সবসময় সোজা খাড়া রেখা।',
    ),
    // ৮. কোমরের রেখা বাঁকা।
    _bodiceMistake(
      id: 'waist_line_slanted',
      title: 'ভুল ধরো ৮ — বডিসের টুকরো',
      piece: _bodicePiece(waistSlanted: true),
      // বাঁকা কোমরের রেখার মাঝখান (পাশের মাথা ২" ওপরে)।
      errorX: draft.halfWaist / 2,
      errorY: input.backLength - 1,
      explanation:
          'কোমরের রেখাটা বাঁকা — পাশের মাথা কেন্দ্রের চেয়ে ২" '
          'ওপরে উঠে গেছে, অথচ কোমরের রেখা থাকে সমান (level)। '
          'এভাবে সেলাই হলে পোশাকের কোমর একদিকে উঁচু দেখাবে, '
          'সামনে-পেছনের কোমর মিলবে না। সঠিকটা: কোমরের রেখা '
          'সেন্টার থেকে পাশ পর্যন্ত একই উচ্চতায়।',
    ),
    // ৯. হাতার ক্যাপ নচ ভুল জায়গায়।
    _sleeveCapNotchMistake(),
  ];
}

// ---------------------------------------------------------------------------
// ধাপ সাজাও — ৪টি সেট, ধাপগুলো সঠিক ক্রমে লেখা
// ---------------------------------------------------------------------------

/// "ধাপ সাজাও" অনুশীলনগুলো — [OrderExercise.steps] সঠিক ক্রমে।
List<OrderExercise> get orderExercises => const [
  OrderExercise(
    id: 'bodice_draft_order',
    title: 'বডিস ড্রাফটের ধাপ সাজাও',
    subtitle: 'বেসিক বডিস ব্লক আঁকার ৯টি ধাপ — সঠিক ক্রমে ট্যাপ করো।',
    steps: [
      'সেন্টার ব্যাকের শুরু বসানো',
      'গলার পাশের পয়েন্ট',
      'কাঁধের মাথা',
      'বুকের রেখা',
      'বুকের পাশের পয়েন্ট',
      'কোমরের কেন্দ্র',
      'কোমরের পাশের পয়েন্ট',
      'পেছনের গলার গভীরতা',
      'সামনের গলার গভীরতা',
    ],
    explanation:
        'ড্রাফট সবসময় একটা নির্দিষ্ট শুরু (সেন্টার ব্যাকের '
        'কোণা) থেকে হয়, তারপর গলা-কাঁধ হয়ে বুক আর কোমরের '
        'কাঠামোটা দাঁড়ায়, সবার শেষে গলার বাঁক। কাঠামোর আগেই '
        'গলার বাঁক আঁকলে বাঁকটা ভুল জায়গায় পড়বে — কারণ গলার '
        'পাশের পয়েন্টটাই তখনো বসেনি। ক্রম মানলেই প্রতিটি '
        'পয়েন্ট আগের পয়েন্ট থেকে মেপে বসানো যায়।',
  ),
  OrderExercise(
    id: 'shirt_sewing_order',
    title: 'শার্ট সেলাইয়ের ধাপ সাজাও',
    subtitle: 'একটা শার্ট সেলাইয়ের ৮টি ধাপ — সঠিক ক্রমে ট্যাপ করো।',
    steps: [
      'কলার বানানো',
      'ইয়োক জোড়া দেওয়া',
      'বুক পকেট লাগানো',
      'কাঁধ সেলাই',
      'হাতা লাগানো',
      'পাশের সেলাই',
      'হেম করা',
      'বোতাম ও বোতামঘর',
    ],
    explanation:
        'ছোট অংশ (কলার) আগে বানিয়ে রাখা হয়, তারপর শরীরের '
        'টুকরোগুলো জোড়া লাগে — ইয়োক, পকেট, কাঁধ। হাতা '
        'লাগানো হয় পাশের সেলাই বন্ধ করার আগে, কারণ পাশ বন্ধ '
        'হয়ে গেলে আর্মহোলে হাত ঢুকিয়ে সেলাই করা কঠিন। '
        'বোতাম সবার শেষে, কারণ বোতামঘর বসে তৈরি পোশাকের '
        'ওপর মেপে।',
  ),
  OrderExercise(
    id: 'cad_workflow_order',
    title: 'CAD কাজের ধাপ সাজাও',
    subtitle: 'বায়ারের অর্ডার থেকে কাপড় কাটা পর্যন্ত ৬টি ধাপ।',
    steps: [
      'বায়ার স্পেক পড়া',
      'ডিজিটাল প্যাটার্ন আঁকা',
      'গ্রেডিং করা',
      'মার্কার বানানো',
      'DXF/প্লট বের করা',
      'কাপড় কাটা',
    ],
    explanation:
        'স্পেক না পড়ে প্যাটার্ন আঁকলে মাপই ভুল হবে। প্যাটার্ন '
        'আঁকার পর গ্রেডিংয়ে সব সাইজ বানানো হয়, তারপর '
        'মার্কারে টুকরোগুলো কাপড়ের ওপর সাজানো হয় যাতে কাপড় '
        'কম নষ্ট হয়। DXF/প্লট বের করার পরেই কাটিং — ক্রম '
        'উল্টে গেলে ভুল সাইজ বা ভুল মাপে কাপড় কেটে পুরো লট '
        'নষ্ট হবে।',
  ),
  OrderExercise(
    id: 'sample_approval_order',
    title: 'স্যাম্পল অনুমোদনের ধাপ সাজাও',
    subtitle: 'প্রোটো থেকে বাল্ক কাটিং পর্যন্ত ৫টি ধাপ।',
    steps: [
      'প্রোটো স্যাম্পল',
      'ফিট স্যাম্পল',
      'সাইজ সেট',
      'PP (প্রি-প্রোডাকশন) স্যাম্পল',
      'বাল্ক কাটিং',
    ],
    explanation:
        'প্রোটোতে বায়ার ডিজাইনটা দেখে, ফিট স্যাম্পলে মাপ ঠিক '
        'করা হয়, সাইজ সেটে সব সাইজ যাচাই হয়। PP স্যাম্পল '
        'হলো বাল্কের হুবহু নমুনা — এটা অনুমোদন না পেলে বাল্ক '
        'কাটিং শুরু হয় না। অনুমোদনের আগেই কেটে ফেললে ভুল '
        'মাপে হাজার হাজার পিস তৈরি হয়ে যাবে, যার দায় '
        'ফ্যাক্টরির।',
  ),
];

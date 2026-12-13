library;

/// CAD চিট শিট (CAD Cheat Sheets) — v1.7.0।
///
/// চারটি সফটওয়্যারের (Gerber AccuMark, Lectra Modaris, Optitex,
/// Tukatech TUKAcad) গুরুত্বপূর্ণ কমান্ড এক পাতায় — কাজ অনুযায়ী
/// সাজানো: ড্রাফট, গ্রেডিং, মার্কার, নচ, সিম অ্যালাউয়েন্স,
/// সেভ/এক্সপোর্ট। প্রতিটি কমান্ডে বাংলায় ব্যাখ্যা — কী করে,
/// কখন লাগে।
///
/// সতর্কতা: এখানে শুধু ভালোভাবে নথিভুক্ত (Documented) কমান্ডের
/// নাম/মেনু দেওয়া হয়েছে — কীবোর্ড শর্টকাট কী উদ্ভাবন করা হয়নি,
/// কারণ সফটওয়্যারের সংস্করণ আর সেটিং অনুযায়ী শর্টকাট বদলাতে
/// পারে। ইন্টারভিউতে কমান্ডের নাম আর কাজ জানাটাই আসল; শর্টকাট
/// কাজে ঢুকে সেই ফ্যাক্টরির সেটিং অনুযায়ী শিখে নেবেন।
///
/// উৎস: Gerber Technology (AccuMark পণ্য বিবরণ), Lectra (Modaris
/// পণ্য বিবরণ), Optitex (PDS/Mark পণ্য বিবরণ), Tukatech (TUKAcad/
/// TUKAmark পণ্য বিবরণ) — লেভেল ১০/১১-এর একই উৎস।

/// একটি কমান্ড — নাম + বাংলায় কাজের ব্যাখ্যা।
class CheatCommand {
  /// কমান্ডের নাম (ইংরেজিতে, সফটওয়্যারে যেমন দেখায়)।
  final String name;

  /// বাংলায় — কমান্ডটা কী করে, কখন লাগে।
  final String meaning;

  const CheatCommand({required this.name, required this.meaning});
}

/// কাজ অনুযায়ী কমান্ডের দল — যেমন 'ড্রাফট (Draft)'।
class CheatGroup {
  /// দলের শিরোনাম — বাংলা + ইংরেজি।
  final String title;

  /// এই কাজের কমান্ডগুলো।
  final List<CheatCommand> commands;

  const CheatGroup({required this.title, required this.commands});
}

/// একটি সফটওয়্যারের চিট শিট।
class CheatSheet {
  /// আইডি, যেমন 'cheat_gerber'।
  final String id;

  /// সফটওয়্যারের নাম।
  final String software;

  /// এক লাইনে পরিচয় — কোথায় বেশি চলে, কীসের জন্য বিখ্যাত।
  final String intro;

  /// কাজ অনুযায়ী কমান্ডের দলগুলো।
  final List<CheatGroup> groups;

  const CheatSheet({
    required this.id,
    required this.software,
    required this.intro,
    required this.groups,
  });
}

const CheatSheet gerberCheatSheet = CheatSheet(
  id: 'cheat_gerber',
  software: 'Gerber AccuMark',
  intro:
      'বাংলাদেশের বড় ফ্যাক্টরিতে সবচেয়ে বেশি চলা CAD। প্যাটার্ন '
      'বানানোর অংশের নাম PDS (Pattern Design System), মার্কারের '
      'অংশ AccuMark-এর ভেতরেই থাকে।',
  groups: [
    CheatGroup(
      title: 'ড্রাফট (Draft)',
      commands: [
        CheatCommand(
          name: 'Create Piece',
          meaning:
              'নতুন প্যাটার্নের টুকরো তৈরি করা — ড্রাফটের প্রথম ধাপ। '
              'টুকরোর নাম ঠিকমতো দিন (যেমন Front, Back, Sleeve)।',
        ),
        CheatCommand(
          name: 'Digitize',
          meaning:
              'কাগজের প্যাটার্ন ডিজিটাইজার টেবিল থেকে কম্পিউটারে তোলা — '
              'হাতে বানানো প্যাটার্নকে ডিজিটাল করা।',
        ),
        CheatCommand(
          name: 'Modify Piece / Edit',
          meaning:
              'টুকরোর আকৃতি বদলানো — পয়েন্ট সরানো, রেখা বাঁকানো, '
              'দৈর্ঘ্য বাড়ানো-কমানো। ফিটিং ঠিক করতে এটাই সবচেয়ে বেশি লাগে।',
        ),
        CheatCommand(
          name: 'Mirror / Flip Piece',
          meaning:
              'টুকরো উল্টে দেওয়া — বাম হাতা থেকে ডান হাতা বানাতে, '
              'বা অর্ধেক টুকরো থেকে পুরোটা করতে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'গ্রেডিং (Grading)',
      commands: [
        CheatCommand(
          name: 'Grade Rule Table',
          meaning:
              'গ্রেড রুলের টেবিল — কোন পয়েন্ট প্রতি সাইজে কত সরবে '
              'তার নিয়ম (লেভেল ১১)। টেবিল ঠিক না হলে সব সাইজ ভুল হবে।',
        ),
        CheatCommand(
          name: 'Apply Grading / Grade Piece',
          meaning:
              'বেস সাইজের টুকরোতে গ্রেড রুল বসিয়ে বাকি সাইজগুলো '
              'তৈরি করা — S, M, L, XL একসঙ্গে বেরিয়ে আসে।',
        ),
        CheatCommand(
          name: 'Grade Points',
          meaning:
              'কোন পয়েন্টে কোন রুল বসবে তা ঠিক করা — বুকের পাশ, '
              'কোমরের পাশ, গলার পাশ প্রতিটির আলাদা রুল।',
        ),
      ],
    ),
    CheatGroup(
      title: 'মার্কার (Marker)',
      commands: [
        CheatCommand(
          name: 'Create Marker / Easy Marking',
          meaning:
              'মার্কার বানানো — টুকরোগুলো কাপড়ের প্রস্থের মধ্যে '
              'সাজানো। সাইজের অনুপাত (Ratio) ঠিক করে দিতে হয়।',
        ),
        CheatCommand(
          name: 'Auto Nesting',
          meaning:
              'কম্পিউটার নিজে টুকরো সাজিয়ে এফিশিয়েন্সি বাড়ায় — '
              'তারপর হাতে একটু গুছিয়ে নিলে আরও ভালো হয়।',
        ),
        CheatCommand(
          name: 'Marker Efficiency',
          meaning:
              'মার্কারের এফিশিয়েন্সি দেখা — টুকরোর ক্ষেত্রফল ÷ '
              'মার্কারের ক্ষেত্রফল × ১০০ (লেভেল ৮/১১-এর হিসাব)।',
        ),
      ],
    ),
    CheatGroup(
      title: 'নচ ও সিম অ্যালাউয়েন্স (Notch & Seam Allowance)',
      commands: [
        CheatCommand(
          name: 'Add Notch',
          meaning:
              'টুকরোর ধারে নচ (ছোট কাটা দাগ) দেওয়া — সেলাইয়ের সময় '
              'কোন টুকরো কোথায় মিলবে তা বোঝাতে।',
        ),
        CheatCommand(
          name: 'Add Seam / Seam Allowance',
          meaning:
              'সেলাইয়ের জন্য ধারে বাড়তি কাপড় যোগ করা — সাধারণত '
              '০.৫"। বায়ারের স্পেক অনুযায়ী মাপ বসান।',
        ),
        CheatCommand(
          name: 'Grainline',
          meaning:
              'টুকরোতে গ্রেইনলাইনের তীর বসানো — কাপড়ের লম্বা দিক '
              'কোনটা, মার্কারে টুকরো সেই অনুযায়ী বসবে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'সেভ ও এক্সপোর্ট (Save & Export)',
      commands: [
        CheatCommand(
          name: 'Save / Storage Area',
          meaning:
              'কাজ সংরক্ষণ করা — স্টাইল নম্বর দিয়ে ফোল্ডারে রাখুন, '
              'যাতে পরে খুঁজে পাওয়া যায়।',
        ),
        CheatCommand(
          name: 'Export DXF (AAMA)',
          meaning:
              'অন্য সফটওয়্যারে পাঠানোর জন্য DXF ফাইল বের করা — '
              'পাঠানোর আগে লেভেল ১১-এর DXF চেকলিস্ট মিলিয়ে নিন।',
        ),
        CheatCommand(
          name: 'Plot',
          meaning:
              'প্লটারে কাগজে প্যাটার্ন ছাপানো — স্যাম্পলের জন্য '
              'আসল মাপের প্যাটার্ন দরকার হলে।',
        ),
      ],
    ),
  ],
);

const CheatSheet lectraCheatSheet = CheatSheet(
  id: 'cheat_lectra',
  software: 'Lectra Modaris',
  intro:
      'ইউরোপীয় বায়ারদের কাজে বেশি চলে। Modaris-এ প্যাটার্ন বানানো '
      'আর গ্রেডিং হয়, মার্কারের জন্য Lectra-র আলাদা সফটওয়্যার '
      '(Diamino) ব্যবহার হয়।',
  groups: [
    CheatGroup(
      title: 'ড্রাফট (Draft)',
      commands: [
        CheatCommand(
          name: 'New Piece / Sheet',
          meaning:
              'নতুন টুকরো শুরু করা — Modaris-এ প্রতিটি টুকরো আলাদা '
              'শিটে থাকে।',
        ),
        CheatCommand(
          name: 'Digitize',
          meaning:
              'কাগজের প্যাটার্ন কম্পিউটারে তোলা — ডিজিটাইজার টেবিল '
              'থেকে পয়েন্ট ধরে ধরে।',
        ),
        CheatCommand(
          name: 'Modify / Reshape',
          meaning:
              'টুকরোর রেখা আর পয়েন্ট বদলানো — ফিটিং ঠিক করা, '
              'দৈর্ঘ্য-প্রস্থ বাড়ানো-কমানো।',
        ),
        CheatCommand(
          name: 'Variant',
          meaning:
              'একই স্টাইলের ভিন্ন রূপ রাখা — যেমন লম্বা হাতা আর ছোট '
              'হাতার একই শার্ট।',
        ),
      ],
    ),
    CheatGroup(
      title: 'গ্রেডিং (Grading)',
      commands: [
        CheatCommand(
          name: 'Grading Table',
          meaning:
              'সাইজের টেবিল — কোন সাইজে কোন মাপ কত হবে। বেস সাইজ '
              'থেকে বাকিগুলো এই টেবিল অনুযায়ী হয়।',
        ),
        CheatCommand(
          name: 'Grade / Evolution',
          meaning:
              'গ্রেড রুল বসিয়ে সব সাইজ তৈরি করা — পয়েন্ট অনুযায়ী '
              'X/Y সরণ (লেভেল ১১)।',
        ),
        CheatCommand(
          name: 'Check Grading',
          meaning:
              'গ্রেড করা সাইজগুলো একসঙ্গে দেখে যাচাই করা — কোনো '
              'সাইজ অসমান বাড়ল কি না চোখে ধরা পড়ে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'মার্কার (Marker)',
      commands: [
        CheatCommand(
          name: 'Diamino (Marker)',
          meaning:
              'Lectra-র মার্কার সফটওয়্যার — Modaris থেকে টুকরো '
              'নিয়ে কাপড়ের প্রস্থে সাজানো হয়।',
        ),
        CheatCommand(
          name: 'Automatic Nesting',
          meaning:
              'কম্পিউটার নিজে সাজিয়ে এফিশিয়েন্সি বাড়ায় — তারপর '
              'হাতে গুছিয়ে নেওয়া যায়।',
        ),
      ],
    ),
    CheatGroup(
      title: 'নচ ও সিম অ্যালাউয়েন্স (Notch & Seam Allowance)',
      commands: [
        CheatCommand(
          name: 'Notch',
          meaning:
              'টুকরোর ধারে মেলানোর দাগ দেওয়া — সেলাইয়ে কোন অংশ '
              'কোথায় মিলবে বোঝাতে।',
        ),
        CheatCommand(
          name: 'Seam Allowance',
          meaning:
              'ধারে সেলাইয়ের বাড়তি যোগ করা — স্পেক অনুযায়ী মাপ। '
              'কোন ধারে কত, আলাদা করে বসানো যায়।',
        ),
        CheatCommand(
          name: 'Grainline',
          meaning:
              'কাপড়ের লম্বা দিকের তীর বসানো — মার্কারে টুকরো '
              'ঘুরবে কি না তাও এখান থেকে ঠিক হয়।',
        ),
      ],
    ),
    CheatGroup(
      title: 'সেভ ও এক্সপোর্ট (Save & Export)',
      commands: [
        CheatCommand(
          name: 'Save Model',
          meaning:
              'স্টাইলের সব টুকরো একসঙ্গে সংরক্ষণ করা — স্টাইল নম্বর '
              'দিয়ে নাম দিন।',
        ),
        CheatCommand(
          name: 'Export DXF (AAMA)',
          meaning:
              'অন্য সফটওয়্যারে পাঠাতে DXF বের করা — ইউনিট (ইঞ্চি/সেমি) '
              'ঠিক আছে কি না আগে দেখুন (লেভেল ১১)।',
        ),
        CheatCommand(
          name: 'Plot',
          meaning:
              'কাগজে আসল মাপের প্যাটার্ন ছাপানো — স্যাম্পল বা '
              'যাচাইয়ের জন্য।',
        ),
      ],
    ),
  ],
);

const CheatSheet optitexCheatSheet = CheatSheet(
  id: 'cheat_optitex',
  software: 'Optitex',
  intro:
      'PDS-এ প্যাটার্ন বানানো, Mark-এ মার্কার, আর 3D ফিটিং দেখার '
      'জন্য বিখ্যাত — স্যাম্পল না বানিয়েই কম্পিউটারে ফিটিং দেখা যায়।',
  groups: [
    CheatGroup(
      title: 'ড্রাফট (Draft)',
      commands: [
        CheatCommand(
          name: 'New Piece / Draft',
          meaning:
              'নতুন টুকরো আঁকা শুরু করা — পয়েন্ট আর রেখা দিয়ে '
              'টুকরোর আকৃতি তৈরি হয়।',
        ),
        CheatCommand(
          name: 'Digitize',
          meaning:
              'কাগজের প্যাটার্ন কম্পিউটারে তোলা — পুরোনো প্যাটার্ন '
              'ডিজিটাল করতে।',
        ),
        CheatCommand(
          name: 'Edit / Move Point',
          meaning:
              'পয়েন্ট সরিয়ে টুকরোর আকৃতি বদলানো — ফিটিং ঠিক '
              'করার মূল কাজ।',
        ),
        CheatCommand(
          name: '3D Fitting',
          meaning:
              'কম্পিউটারের মডেলের গায়ে পোশাক পরিয়ে ফিটিং দেখা — '
              'স্যাম্পল বানানোর আগেই ভুল ধরা পড়ে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'গ্রেডিং (Grading)',
      commands: [
        CheatCommand(
          name: 'Grade Table',
          meaning:
              'গ্রেড রুলের টেবিল — প্রতি সাইজে পয়েন্টের সরণ '
              '(লেভেল ১১)।',
        ),
        CheatCommand(
          name: 'Apply Grade',
          meaning: 'বেস সাইজে রুল বসিয়ে সব সাইজ তৈরি করা।',
        ),
        CheatCommand(
          name: 'Show All Sizes',
          meaning:
              'সব সাইজ একসঙ্গে দেখা — গ্রেডিং সমান হয়েছে কি না '
              'যাচাই করতে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'মার্কার (Marker)',
      commands: [
        CheatCommand(
          name: 'Optitex Mark',
          meaning:
              'মার্কার বানানোর অংশ — টুকরো সাজানো, সাইজের অনুপাত '
              'আর কাপড়ের প্রস্থ ঠিক করা।',
        ),
        CheatCommand(
          name: 'Auto Nesting',
          meaning: 'কম্পিউটার নিজে সাজিয়ে এফিশিয়েন্সি বাড়ায়।',
        ),
        CheatCommand(
          name: 'Efficiency Report',
          meaning:
              'এফিশিয়েন্সি আর কাপড় খরচের হিসাব দেখা — মার্কার '
              'ভালো হলো কি না বোঝা যায়।',
        ),
      ],
    ),
    CheatGroup(
      title: 'নচ ও সিম অ্যালাউয়েন্স (Notch & Seam Allowance)',
      commands: [
        CheatCommand(
          name: 'Add Notch',
          meaning:
              'মেলানোর দাগ দেওয়া — হাতা-আর্মহোল, পাশের সিমে '
              'অবশ্যই লাগে।',
        ),
        CheatCommand(
          name: 'Seam Allowance',
          meaning:
              'ধারে সেলাইয়ের বাড়তি যোগ করা — কোন ধারে কত, '
              'আলাদা করে বসানো যায়।',
        ),
        CheatCommand(
          name: 'Grainline',
          meaning: 'কাপড়ের লম্বা দিকের তীর — ভুল হলে পোশাক বেঁকে যাবে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'সেভ ও এক্সপোর্ট (Save & Export)',
      commands: [
        CheatCommand(
          name: 'Save Style',
          meaning:
              'স্টাইলের সব টুকরো সংরক্ষণ করা — নামে স্টাইল নম্বর '
              'রাখুন।',
        ),
        CheatCommand(
          name: 'Export DXF (AAMA)',
          meaning:
              'অন্য সফটওয়্যারে পাঠাতে DXF বের করা — পাঠানোর আগে '
              'চেকলিস্ট মিলিয়ে নিন (লেভেল ১১)।',
        ),
        CheatCommand(
          name: 'Plot',
          meaning: 'কাগজে আসল মাপে ছাপানো — স্যাম্পলের জন্য।',
        ),
      ],
    ),
  ],
);

const CheatSheet tukatechCheatSheet = CheatSheet(
  id: 'cheat_tukatech',
  software: 'Tukatech (TUKAcad)',
  intro:
      'TUKAcad-এ প্যাটার্ন বানানো আর গ্রেডিং, TUKAmark-এ মার্কার। '
      'শেখা তুলনামূলক সহজ বলে অনেক ফ্যাক্টরিতে নতুনদের এটা দিয়ে '
      'শুরু করানো হয়।',
  groups: [
    CheatGroup(
      title: 'ড্রাফট (Draft)',
      commands: [
        CheatCommand(
          name: 'New Pattern / Piece',
          meaning:
              'নতুন টুকরো তৈরি করা — ড্রাফটের শুরু। নাম ঠিকমতো '
              'দিন, পরে খুঁজতে সুবিধা হবে।',
        ),
        CheatCommand(
          name: 'Digitize',
          meaning: 'কাগজের প্যাটার্ন কম্পিউটারে তোলা।',
        ),
        CheatCommand(
          name: 'Edit Piece',
          meaning: 'টুকরোর পয়েন্ট-রেখা বদলানো — ফিটিং ঠিক করা।',
        ),
        CheatCommand(
          name: 'Copy / Mirror Piece',
          meaning:
              'টুকরোর কপি করা বা উল্টে দেওয়া — বাম-ডান জোড়া '
              'বানাতে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'গ্রেডিং (Grading)',
      commands: [
        CheatCommand(
          name: 'Grade Rule',
          meaning:
              'গ্রেড রুল বসানো — কোন পয়েন্ট প্রতি সাইজে কত সরবে '
              '(লেভেল ১১)।',
        ),
        CheatCommand(
          name: 'Grade Sizes',
          meaning: 'বেস সাইজ থেকে সব সাইজ তৈরি করা।',
        ),
        CheatCommand(
          name: 'Nest View',
          meaning:
              'সব সাইজ একটার ওপর আরেকটা বসিয়ে দেখা — গ্রেডিং '
              'সমান কি না চোখে ধরা পড়ে।',
        ),
      ],
    ),
    CheatGroup(
      title: 'মার্কার (Marker)',
      commands: [
        CheatCommand(
          name: 'TUKAmark',
          meaning:
              'মার্কার বানানোর অংশ — টুকরো সাজানো আর এফিশিয়েন্সি '
              'দেখা।',
        ),
        CheatCommand(
          name: 'Auto Marker / Nesting',
          meaning:
              'কম্পিউটার নিজে সাজিয়ে দেয় — তারপর হাতে গুছিয়ে '
              'এফিশিয়েন্সি আরও বাড়ানো যায়।',
        ),
      ],
    ),
    CheatGroup(
      title: 'নচ ও সিম অ্যালাউয়েন্স (Notch & Seam Allowance)',
      commands: [
        CheatCommand(
          name: 'Add Notch',
          meaning: 'মেলানোর দাগ দেওয়া — সেলাইয়ে ভুল এড়াতে।',
        ),
        CheatCommand(
          name: 'Seam Allowance',
          meaning: 'ধারে সেলাইয়ের বাড়তি যোগ করা — স্পেকের মাপ অনুযায়ী।',
        ),
        CheatCommand(
          name: 'Grainline',
          meaning: 'কাপড়ের লম্বা দিকের তীর বসানো।',
        ),
      ],
    ),
    CheatGroup(
      title: 'সেভ ও এক্সপোর্ট (Save & Export)',
      commands: [
        CheatCommand(
          name: 'Save Style',
          meaning: 'স্টাইলের টুকরোগুলো সংরক্ষণ করা।',
        ),
        CheatCommand(
          name: 'Export DXF (AAMA)',
          meaning:
              'অন্য সফটওয়্যারে পাঠাতে DXF বের করা — ইউনিট আর '
              'সিম অ্যালাউয়েন্স যাচাই করে পাঠান (লেভেল ১১)।',
        ),
        CheatCommand(name: 'Plot', meaning: 'কাগজে আসল মাপে প্যাটার্ন ছাপানো।'),
      ],
    ),
  ],
);

/// সব চিট শিট।
const List<CheatSheet> cheatSheets = [
  gerberCheatSheet,
  lectraCheatSheet,
  optitexCheatSheet,
  tukatechCheatSheet,
];

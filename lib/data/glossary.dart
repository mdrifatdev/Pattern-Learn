library;
/// পূর্ণ শব্দকোষ (Glossary / Dictionary) — প্যাটার্নের সব শব্দের অর্থ।
///
/// প্রতিটি শব্দে: বাংলা নাম, ইংরেজি নাম, ১–২ লাইনের সহজ বাংলা ব্যাখ্যা,
/// কোথায় ব্যবহার হয়, আর কোন বিভাগের। লেসনের ভেতর থেকে শব্দের অর্থ
/// দেখা যায় — শব্দকোষ ট্যাব থেকে খুঁজলেই হয় (বাংলা বা ইংরেজি লিখে)।

/// শব্দকোষের একটি শব্দ।
class GlossaryEntry {
  /// বাংলায় নাম।
  final String bn;

  /// ইংরেজি নাম।
  final String en;

  /// সহজ বাংলায় অর্থ — ১–২ লাইন।
  final String meaning;

  /// কোথায় ব্যবহার হয়।
  final String usedIn;

  /// বিভাগ: 'টুলস', 'মাপ', 'প্যাটার্নের অংশ', 'সেলাই ও ফিনিশিং',
  /// 'সাধারণ' বা 'CAD'।
  final String category;

  const GlossaryEntry({
    required this.bn,
    required this.en,
    required this.meaning,
    required this.usedIn,
    required this.category,
  });
}

/// বিভাগগুলো — শব্দকোষে চিপ হিসেবে দেখানো হয়।
const List<String> glossaryCategories = [
  'সাধারণ',
  'টুলস',
  'মাপ',
  'প্যাটার্নের অংশ',
  'সেলাই ও ফিনিশিং',
  'CAD',
];

/// সব শব্দ — বাংলা বা ইংরেজি নামে খোঁজা যায়।
const List<GlossaryEntry> glossaryEntries = [
  // --- সাধারণ ---
  GlossaryEntry(
    bn: 'প্যাটার্ন',
    en: 'Pattern',
    meaning: 'কাপড় কাটার কাগজের নকশা — পোশাকের প্রতিটি অংশ আলাদা কাগজে আঁকা থাকে।',
    usedIn: 'সব পোশাকের প্যাটার্ন বানাতে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'ব্লক / স্লোপার',
    en: 'Block / Sloper',
    meaning: 'ডিজাইন ছাড়া, শরীরের মাপে বানানো সাধারণ প্যাটার্ন — সব ডিজাইনের ভিত্তি।',
    usedIn: 'শার্ট, কুর্তা, ব্লাউজ — সব বানাতে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'ড্রাফট',
    en: 'Draft',
    meaning: 'কাগজে মাপ বসিয়ে প্যাটার্নের প্রথম আঁকা — এটাই ড্রাফটিং।',
    usedIn: 'প্রতিটি প্যাটার্নের প্রথম ধাপে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'স্যাম্পল',
    en: 'Sample',
    meaning: 'প্যাটার্ন ঠিক আছে কি না দেখতে প্রথমে বানানো একটা পরীক্ষামূলক পোশাক।',
    usedIn: 'ফিটিং যাচাই করতে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'ফিটিং',
    en: 'Fitting',
    meaning: 'পোশাক শরীরে ঠিকমতো বসছে কি না — ঢিলে, টাইট, নাকি ঠিক আছে।',
    usedIn: 'স্যাম্পল পরে যাচাই করতে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'মাসলিন / টয়ল',
    en: 'Muslin / Toile',
    meaning: 'আসল কাপড়ের বদলে সস্তা কাপড়ে বানানো পরীক্ষামূলক পোশাক।',
    usedIn: 'ফিটিং পরীক্ষা করতে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'স্পেসিফিকেশন / স্পেক শিট',
    en: 'Spec Sheet',
    meaning: 'বায়ারের দেওয়া মাপ ও নিয়মের কাগজ — প্যাটার্ন এই অনুযায়ী বানাতে হয়।',
    usedIn: 'ফ্যাক্টরিতে বায়ারের অর্ডারে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'সাইজ',
    en: 'Size',
    meaning: 'পোশাকের মাপের ধাপ — S, M, L, XL বা বয়স অনুযায়ী।',
    usedIn: 'গ্রেডিং ও বিক্রিতে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'গ্রেডিং',
    en: 'Grading',
    meaning: 'এক সাইজ থেকে আরেক সাইজের প্যাটার্ন বানানো — মাপ বাড়িয়ে বা কমিয়ে।',
    usedIn: 'S থেকে M, L, XL বানাতে।',
    category: 'সাধারণ',
  ),
  GlossaryEntry(
    bn: 'সঙ্কোচন',
    en: 'Shrinkage',
    meaning: 'ধোয়ার পর কাপড় ছোট হয়ে যাওয়া — প্যাটার্নে আগে থেকে বাড়তি রাখতে হয়।',
    usedIn: 'কটন কাপড়ের প্যাটার্নে।',
    category: 'সাধারণ',
  ),
  // --- টুলস ---
  GlossaryEntry(
    bn: 'এল-স্কয়ার',
    en: 'L-square',
    meaning: 'সোজা কোণ (৯০°) আঁকতে আর লম্বা সরলরেখা টানতে ব্যবহার হয়।',
    usedIn: 'প্যাটার্ন ড্রাফট আঁকতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'ফ্রেঞ্চ কার্ভ',
    en: 'French curve',
    meaning: 'গলা, আর্মহোল আর কোমরের মতো বাঁকা রেখা আঁকার টুল।',
    usedIn: 'বাঁকা রেখা আঁকতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'মেজারিং টেপ',
    en: 'Measuring tape',
    meaning: 'শরীরের মাপ নেওয়ার ফিতা — প্যাটার্নের সবচেয়ে জরুরি টুল।',
    usedIn: 'মাপ নিতে আর কাগজে মাপ বসাতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'প্যাটার্ন পেপার',
    en: 'Pattern paper',
    meaning: 'পাতলা, শক্ত কাগজ — এর ওপর ড্রাফট আঁকা হয়।',
    usedIn: 'ড্রাফট আঁকতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'পেনসিল',
    en: 'Pencil',
    meaning: 'ড্রাফট আঁকার পেনসিল — প্রথমে হালকা করে আঁকা হয়।',
    usedIn: 'ড্রাফট আঁকতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'নচ কাটার / কাঁচি',
    en: 'Notch cutter / Scissors',
    meaning: 'প্যাটার্নের ধারে ছোট নচ কাটতে আর কাগজ কাটতে লাগে।',
    usedIn: 'নচ কাটতে ও কাগজ কাটতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'রুলার',
    en: 'Ruler',
    meaning: 'সোজা রেখা মাপতে আর আঁকতে ব্যবহার হয়।',
    usedIn: 'ড্রাফট আঁকতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'ট্রেসিং হুইল',
    en: 'Tracing wheel',
    meaning: 'কাগজের ওপর দাগ তুলতে ব্যবহৃত চাকতি — এক প্যাটার্ন থেকে আরেকটায় নকশা তুলতে লাগে।',
    usedIn: 'প্যাটার্ন কপি করতে।',
    category: 'টুলস',
  ),
  GlossaryEntry(
    bn: 'পিন',
    en: 'Pin',
    meaning: 'কাপড় বা কাগজ আটকে রাখার ছোট সুচ — সেলাইয়ের আগে অংশগুলো মেলাতে লাগে।',
    usedIn: 'সেলাইয়ের আগে আটকাতে।',
    category: 'টুলস',
  ),
  // --- মাপ ---
  GlossaryEntry(
    bn: 'বুক',
    en: 'Chest',
    meaning: 'বুকের সবচেয়ে চওড়া জায়গার পরিধি।',
    usedIn: 'বডিস ব্লক, শার্ট, কুর্তা, জ্যাকেটে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'কোমর',
    en: 'Waist',
    meaning: 'কোমরের সবচেয়ে সরু জায়গার পরিধি।',
    usedIn: 'শার্ট, প্যান্ট, স্কার্টে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'নিতম্ব',
    en: 'Hip',
    meaning: 'নিতম্বের সবচেয়ে চওড়া জায়গার পরিধি।',
    usedIn: 'প্যান্ট, স্কার্ট, কুর্তায়।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'কাঁধ',
    en: 'Shoulder',
    meaning: 'এক কাঁধের প্রান্ত থেকে অন্য কাঁধের প্রান্ত পর্যন্ত দৈর্ঘ্য।',
    usedIn: 'বডিস ব্লক, শার্ট, জ্যাকেটে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'হাতার দৈর্ঘ্য',
    en: 'Sleeve Length',
    meaning: 'কাঁধের প্রান্ত থেকে কব্জি পর্যন্ত দৈর্ঘ্য।',
    usedIn: 'হাতার প্যাটার্নে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'শরীরের দৈর্ঘ্য',
    en: 'Body Length',
    meaning: 'কাঁধের সবচেয়ে উঁচু জায়গা থেকে পোশাকের নিচ পর্যন্ত দৈর্ঘ্য।',
    usedIn: 'শার্ট, কুর্তার দৈর্ঘ্য ঠিক করতে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'গলা',
    en: 'Neck',
    meaning: 'গলার গোড়ার পরিধি — কলার বানাতে লাগে।',
    usedIn: 'কলার ও গলার প্যাটার্নে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'আর্মহোলের গভীরতা',
    en: 'Armhole Depth',
    meaning: 'কাঁধের উঁচু জায়গা থেকে বগলের নিচ পর্যন্ত সোজা দূরত্ব।',
    usedIn: 'বডিস ব্লকে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'আর্মহোলের পরিধি',
    en: 'Armhole Circ',
    meaning: 'কাঁধ ঘিরে বগলের নিচ দিয়ে পরিধি — হাতা বানাতে লাগে।',
    usedIn: 'হাতার প্যাটার্নে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'পেছনের দৈর্ঘ্য',
    en: 'Back Length',
    meaning: 'ঘাড়ের গোড়া থেকে কোমর পর্যন্ত পিঠের মাঝখানের দৈর্ঘ্য।',
    usedIn: 'বডিস ব্লকে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'সামনের দৈর্ঘ্য',
    en: 'Front Length',
    meaning: 'কাঁধের উঁচু জায়গা থেকে কোমর পর্যন্ত সামনের দিকের দৈর্ঘ্য।',
    usedIn: 'বডিস ব্লকে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'কব্জি',
    en: 'Wrist',
    meaning: 'কব্জির হাড়ের ওপর দিয়ে পরিধি — কাফের মাপে লাগে।',
    usedIn: 'কাফের প্যাটার্নে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'ইনসিম',
    en: 'Inseam',
    meaning: 'কুঁচকি থেকে পায়ের তলা পর্যন্ত, পায়ের ভেতরের দিকের দৈর্ঘ্য।',
    usedIn: 'প্যান্টের প্যাটার্নে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'আউটসিম',
    en: 'Outseam',
    meaning: 'কোমর থেকে পায়ের তলা পর্যন্ত, পায়ের বাইরের দিকের দৈর্ঘ্য।',
    usedIn: 'প্যান্টের প্যাটার্নে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'রাইজ',
    en: 'Rise',
    meaning: 'কোমর থেকে কুঁচকি পর্যন্ত দূরত্ব — প্যান্ট কতটা উঁচুতে বসবে।',
    usedIn: 'প্যান্টের প্যাটার্নে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'থাই',
    en: 'Thigh',
    meaning: 'উরুর সবচেয়ে চওড়া জায়গার পরিধি।',
    usedIn: 'প্যান্টের ফিটিং যাচাই করতে।',
    category: 'মাপ',
  ),
  GlossaryEntry(
    bn: 'হাঁটু',
    en: 'Knee',
    meaning: 'হাঁটুর চারপাশের পরিধি — প্যান্টের হাঁটুর প্রস্থ ঠিক করতে লাগে।',
    usedIn: 'প্যান্টের প্যাটার্নে।',
    category: 'মাপ',
  ),
  // --- প্যাটার্নের অংশ ---
  GlossaryEntry(
    bn: 'গ্রেইনলাইন',
    en: 'Grainline',
    meaning: 'কাপড়ের সুতোর সোজা দিক — প্যাটার্ন এই দিক মেনে কাপড়ে বসাতে হয়।',
    usedIn: 'সব প্যাটার্ন কাটতে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'সিম অ্যালাউয়েন্স',
    en: 'Seam Allowance',
    meaning: 'সেলাইয়ের জন্য প্যাটার্নের ধারে রাখা বাড়তি কাপড় (শার্টে ০.৫")।',
    usedIn: 'সব পোশাকের প্যাটার্নে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'নচ',
    en: 'Notch',
    meaning: 'প্যাটার্নের ধারে ছোট কাটা দাগ — দুই অংশ মেলানোর চিহ্ন।',
    usedIn: 'হাতা, আর্মহোল, কোমরে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'ইজ়',
    en: 'Ease',
    meaning: 'শরীরের মাপের ওপরে আরাম ও নড়াচড়ার জন্য বাড়তি জায়গা।',
    usedIn: 'বডিস, শার্ট, কুর্তা, জ্যাকেটে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'ডার্ট',
    en: 'Dart',
    meaning: 'কাপড়ে ভাঁজ করে সেলাই করা ত্রিভুজ অংশ — শরীরের আকৃতি দেয়।',
    usedIn: 'বডিস, স্কার্ট, ড্রেসে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'সেন্টার ফ্রন্ট / ব্যাক',
    en: 'Centre Front / Back',
    meaning: 'পোশাকের সামনের ও পেছনের ঠিক মাঝখানের রেখা।',
    usedIn: 'সব প্যাটার্নের ভিত্তি রেখা হিসেবে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'আর্মহোল',
    en: 'Armhole',
    meaning: 'হাতা লাগানোর বাঁকা খোলা জায়গা — কাঁধের নিচে দুই পাশে।',
    usedIn: 'বডিস, শার্ট, জ্যাকেটে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'ক্যাপের উচ্চতা',
    en: 'Cap Height',
    meaning: 'হাতার ক্যাপের (ওপরের বাঁকা অংশের) উচ্চতা = আর্মহোলের পরিধি ÷ ৪।',
    usedIn: 'হাতার প্যাটার্নে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'বাইসেপ',
    en: 'Bicep',
    meaning: 'হাতার সবচেয়ে চওড়া জায়গা — বাহুর ওপরের অংশের প্রস্থ।',
    usedIn: 'হাতার প্যাটার্নে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'কাফ',
    en: 'Cuff',
    meaning: 'হাতার মুখের পট্টি — কব্জির চারপাশে বসে।',
    usedIn: 'শার্ট, কুর্তার হাতায়।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'কলার',
    en: 'Collar',
    meaning: 'গলার চারপাশে ভাঁজ হওয়া কাপড়ের অংশ।',
    usedIn: 'শার্ট, কুর্তা, জ্যাকেটে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'প্ল্যাকেট',
    en: 'Placket',
    meaning: 'সামনের বোতামের পট্টি — বোতাম বসার মজবুত ভাঁজ করা অংশ।',
    usedIn: 'শার্ট, কুর্তা, প্যান্টের জিপে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'ল্যাপেল',
    en: 'Lapel',
    meaning: 'জ্যাকেটের সামনে ভাঁজ হওয়া অংশ — কলারের নিচের দিকে থাকে।',
    usedIn: 'জ্যাকেটে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'ইয়োক',
    en: 'Yoke',
    meaning: 'কাঁধের ওপরের পট্টি — পেছনের অংশের ওপরের দিকে দুই স্তরে বসে।',
    usedIn: 'শার্ট, কুর্তায়।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'প্রিন্সেস সিম',
    en: 'Princess Seam',
    meaning: 'কাঁধ বা আর্মহোল থেকে কোমর পর্যন্ত লম্বা বাঁকা সিম — শরীরের আকৃতি দেয়।',
    usedIn: 'ড্রেস, ব্লাউজ, জ্যাকেটে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'পাশের চেরা',
    en: 'Side Slit',
    meaning: 'কুর্তা বা স্কার্টের পাশে নিচ থেকে ওপরে কাটা চেরা — হাঁটতে সুবিধা হয়।',
    usedIn: 'কুর্তা, স্কার্টে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'ফর্ক',
    en: 'Fork',
    meaning: 'প্যান্টের কুঁচকির বাঁকা অংশ — সামনের ফর্ক ছোট, পেছনের ফর্ক বড়।',
    usedIn: 'প্যান্টের প্যাটার্নে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'ওয়েস্টব্যান্ড',
    en: 'Waistband',
    meaning: 'কোমরে বসানো পট্টি — প্যান্ট বা স্কার্ট কোমরে আটকে রাখে।',
    usedIn: 'প্যান্ট, স্কার্টে।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'পকেট',
    en: 'Pocket',
    meaning: 'ছোট জিনিস রাখার থলি — বুকের ওপরে বা প্যান্টের পাশে বসে।',
    usedIn: 'শার্ট, প্যান্ট, কুর্তায়।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'হেম',
    en: 'Hem',
    meaning: 'পোশাকের নিচের ভাঁজ — ধার যাতে না খোলে, সেজন্য ভাঁজ করে সেলাই করা হয়।',
    usedIn: 'শার্ট, প্যান্ট, স্কার্ট, কুর্তায়।',
    category: 'প্যাটার্নের অংশ',
  ),
  GlossaryEntry(
    bn: 'লাইনিং',
    en: 'Lining',
    meaning: 'পোশাকের ভেতরে লাগানো পাতলা কাপড় — জ্যাকেটে ব্যবহার হয়।',
    usedIn: 'জ্যাকেট, কোটে।',
    category: 'প্যাটার্নের অংশ',
  ),
  // --- সেলাই ও ফিনিশিং ---
  GlossaryEntry(
    bn: 'সিম',
    en: 'Seam',
    meaning: 'দুই টুকরো কাপড় সেলাই দিয়ে জোড়া দেওয়ার জায়গা — সিম ছাড়া প্যাটার্নের টুকরো জামা হবে না।',
    usedIn: 'সব পোশাকে — পাশের সিম, কাঁধের সিম, হাতার সিম।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'স্টিচ',
    en: 'Stitch',
    meaning: 'সেলাইয়ের একেকটা ফোঁড় — অনেকগুলো স্টিচ মিলে সিম তৈরি হয়।',
    usedIn: 'সব সেলাইয়ে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'টপস্টিচ',
    en: 'Topstitch',
    meaning: 'কাপড়ের ওপরের দিকে দেখা যায় এমন সেলাই — সাজানো ও মজবুত করার জন্য করা হয়।',
    usedIn: 'কলার, প্ল্যাকেট, জিন্সে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'এজ স্টিচ',
    en: 'Edge Stitch',
    meaning: 'কাপড়ের ধারের খুব কাছে করা সেলাই — ধার যাতে না ওঠে, সেজন্য করা হয়।',
    usedIn: 'কলার, কাফ, হেমে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'প্লেইন সিম',
    en: 'Plain Seam',
    meaning: 'সবচেয়ে সাধারণ সিম — দুই কাপড় মুখোমুখি রেখে এক লাইনে সেলাই।',
    usedIn: 'শার্ট, প্যান্ট, কুর্তায় — প্রায় সব জায়গায়।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'ফ্রেঞ্চ সিম',
    en: 'French Seam',
    meaning: 'পাতলা কাপড়ের সিম — ভেতরের ধার একদম ঢাকা থাকে, ভেতর থেকে পরিষ্কার দেখায়।',
    usedIn: 'পাতলা কুর্তা, ব্লাউজ, সিল্কের জামায়।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'ফ্ল্যাট-ফেল্ড সিম',
    en: 'Flat-Felled Seam',
    meaning: 'দুইবার ভাঁজ করে সেলাই করা সবচেয়ে মজবুত সিম।',
    usedIn: 'জিন্স, ডেনিম প্যান্ট, শার্টের কাঁধে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'ওভারলকড সিম',
    en: 'Overlocked / Serger Seam',
    meaning: 'সার্জার মেশিনে কাপড়ের ধার মুড়ে সেলাই — ধার খোলে না।',
    usedIn: 'টি-শার্ট, নিট কাপড়, প্যান্টের ভেতরের সিমে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'ল্যাপড সিম',
    en: 'Lapped Seam',
    meaning: 'এক কাপড়ের ধার আরেক কাপড়ের ওপর রেখে সেলাই — ভারী কাপড়ে ব্যবহার হয়।',
    usedIn: 'জ্যাকেট, ভারী কাপড়ের জামায়।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'প্লিট',
    en: 'Pleat',
    meaning: 'কাপড়ে ভাঁজ করে সেলাই করা ফাঁপা ভাঁজ — কাপড়ে ঢেউ ও জায়গা দেয়।',
    usedIn: 'স্কার্ট, প্যান্ট, শার্টে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'গ্যাদার',
    en: 'Gather',
    meaning: 'কাপড় কুঁচিয়ে ছোট জায়গায় জড়ো করা — হাতা বা কোমরে ঢেউ তোলে।',
    usedIn: 'পাফ হাতা, স্কার্টের কোমরে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'সার্জার',
    en: 'Serger / Overlock',
    meaning: 'কাপড়ের ধার মুড়ে সেলাই করার মেশিন — ধার যাতে না খোলে।',
    usedIn: 'নিট কাপড়, টি-শার্টে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'সেলভেজ',
    en: 'Selvedge',
    meaning: 'কাপড়ের লম্বা ধারের শক্ত কিনারা — গ্রেইনলাইন মাপতে কাজে লাগে।',
    usedIn: 'কাপড় কাটতে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'মার্কার',
    en: 'Marker',
    meaning: 'কাপড়ের ওপর প্যাটার্নের টুকরোগুলো সাজানোর নকশা — কম কাপড়ে বেশি টুকরো বসানোই লক্ষ্য।',
    usedIn: 'ফ্যাক্টরিতে কাটার আগে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  GlossaryEntry(
    bn: 'মার্কার এফিশিয়েন্সি',
    en: 'Marker Efficiency',
    meaning: 'কাপড়ের কত শতাংশ ব্যবহার হলো — বেশি হলে কাপড় কম নষ্ট হয়।',
    usedIn: 'ফ্যাক্টরিতে খরচ বাঁচাতে।',
    category: 'সেলাই ও ফিনিশিং',
  ),
  // --- CAD ---
  GlossaryEntry(
    bn: 'ক্যাড',
    en: 'CAD',
    meaning: 'কম্পিউটার দিয়ে প্যাটার্ন আঁকা, গ্রেডিং আর মার্কার বানানো — হাতে আঁকার ডিজিটাল রূপ।',
    usedIn: 'গার্মেন্টস CAD-এর কাজে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'ডিএক্সএফ',
    en: 'DXF',
    meaning: 'প্যাটার্নের ডিজিটাল ফাইল ফরম্যাট — এক CAD সফটওয়্যার থেকে আরেকটায় প্যাটার্ন পাঠাতে ব্যবহার হয়।',
    usedIn: 'CAD-এ প্যাটার্ন শেয়ার করতে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'এএএমএ',
    en: 'AAMA',
    meaning: 'প্যাটার্ন ডেটা আদান-প্রদানের স্ট্যান্ডার্ড ফরম্যাট — বায়ার ও ফ্যাক্টরির মধ্যে ব্যবহার হয়।',
    usedIn: 'বায়ারের প্যাটার্ন পেতে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'গারবার অ্যাকুমার্ক',
    en: 'Gerber AccuMark',
    meaning: 'প্যাটার্ন, গ্রেডিং ও মার্কার বানানোর সবচেয়ে ব্যবহৃত CAD সফটওয়্যার।',
    usedIn: 'ফ্যাক্টরির CAD রুমে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'লেকট্রা মোদারিস',
    en: 'Lectra Modaris',
    meaning: 'প্যাটার্ন ড্রাফটিং ও গ্রেডিংয়ের CAD সফটওয়্যার — ইউরোপের ব্র্যান্ডগুলোতে বেশি ব্যবহৃত হয়।',
    usedIn: 'ফ্যাক্টরির CAD রুমে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'অপটিটেক্স',
    en: 'Optitex',
    meaning: 'প্যাটার্ন ও থ্রি-ডি ফিটিংয়ের CAD সফটওয়্যার — কম্পিউটারে পোশাক পরে দেখা যায়।',
    usedIn: 'থ্রি-ডি ফিটিং ও প্যাটার্নে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'টুকাটেক',
    en: 'Tukatech',
    meaning: 'প্যাটার্ন, গ্রেডিং ও মার্কারের CAD সফটওয়্যার — ছোট ফ্যাক্টরিতে বেশি ব্যবহৃত হয়।',
    usedIn: 'ফ্যাক্টরির CAD রুমে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'ডিজিটাইজিং',
    en: 'Digitizing',
    meaning: 'হাতে আঁকা কাগজের প্যাটার্ন কম্পিউটারে তোলা — ডিজিটাইজার মেশিন বা স্ক্যানারে।',
    usedIn: 'কাগজের প্যাটার্ন CAD-এ নিতে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'প্লটিং',
    en: 'Plotting',
    meaning: 'CAD-এর প্যাটার্ন বড় প্লটার মেশিনে কাগজে ছাপানো।',
    usedIn: 'প্যাটার্ন কাগজে ছাপাতে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'নেস্টিং',
    en: 'Nesting',
    meaning: 'মার্কারে প্যাটার্নের টুকরোগুলো কাছাকাছি সাজানো — কাপড় কম নষ্ট হয়।',
    usedIn: 'মার্কার বানাতে।',
    category: 'CAD',
  ),
  GlossaryEntry(
    bn: 'থ্রি-ডি ফিটিং',
    en: '3D Fitting',
    meaning: 'কম্পিউটারে ভার্চুয়াল শরীরে পোশাক পরে ফিটিং দেখা — কাপড় কাটার আগেই ভুল ধরা যায়।',
    usedIn: 'Optitex-এর মতো সফটওয়্যারে।',
    category: 'CAD',
  ),
];

/// বাংলা বা ইংরেজি শব্দ দিয়ে খোঁজে — নাম, অর্থ বা ব্যবহারের জায়গায়
/// মিললেই ফেরত দেয়। খালি লেখা দিলে সব শব্দ ফেরত দেয়।
List<GlossaryEntry> searchGlossary(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return glossaryEntries;
  return glossaryEntries.where((entry) {
    return entry.bn.toLowerCase().contains(q) ||
        entry.en.toLowerCase().contains(q) ||
        entry.meaning.toLowerCase().contains(q) ||
        entry.usedIn.toLowerCase().contains(q);
  }).toList();
}

library;

/// ফ্যাক্টরি ইংরেজি (Factory English) — v1.7.0।
///
/// CAD/প্যাটার্নের কাজে প্রতিদিন লাগে এমন ইংরেজি: বায়ার,
/// মার্চেন্ডাইজার আর স্যাম্পল সেকশনের সঙ্গে বলার লাইন (ইংরেজি
/// লাইন + বাংলা মানে + কখন বলবেন), আর ইমেইল লেখার ফরম্যাট
/// (প্যাটার্ন/DXF পাঠানো, স্পেক সংশোধন জানতে চাওয়া, স্যাম্পল
/// কমেন্টের উত্তর) — ফাঁকা জায়গা পূরণ করে ব্যবহারের টেমপ্লেটসহ।
///
/// মনে রাখুন: ফ্যাক্টরির ইংরেজি সহজ আর ছোট বাক্যের হয়। কঠিন
/// শব্দের দরকার নেই — পরিষ্কার করে বলাটাই আসল।

import 'lessons.dart';

/// একটি বলার লাইন — ইংরেজি + বাংলা মানে + কখন বলবেন।
class SpokenLine {
  /// ইংরেজি লাইন — যেমনটা বলবেন।
  final String english;

  /// বাংলায় মানে।
  final String bangla;

  /// কখন/কাকে বলবেন।
  final String when;

  const SpokenLine({
    required this.english,
    required this.bangla,
    required this.when,
  });
}

/// পরিস্থিতি অনুযায়ী লাইনের দল।
class SpokenGroup {
  /// দলের শিরোনাম — বাংলা + ইংরেজি।
  final String title;

  /// এই পরিস্থিতির লাইনগুলো।
  final List<SpokenLine> lines;

  const SpokenGroup({required this.title, required this.lines});
}

/// একটি ইমেইল টেমপ্লেট — বিষয় + মূল লেখা + বাংলা ব্যাখ্যা।
class EmailTemplate {
  /// টেমপ্লেটের নাম — বাংলায়, যেমন 'প্যাটার্ন / DXF পাঠানো'।
  final String title;

  /// কখন এই ইমেইল লিখবেন — বাংলায়।
  final String when;

  /// বিষয় (Subject) — [স্টাইল নম্বর]-এর মতো ফাঁকা জায়গা পূরণ করুন।
  final String subject;

  /// ইমেইলের মূল লেখা — ফাঁকা জায়গাগুলো [...] দিয়ে দেখানো।
  final String body;

  /// বাংলা ব্যাখ্যা — কোন ফাঁকা জায়গায় কী বসাবেন।
  final String note;

  const EmailTemplate({
    required this.title,
    required this.when,
    required this.subject,
    required this.body,
    required this.note,
  });
}

const List<SpokenGroup> spokenGroups = [
  SpokenGroup(
    title: 'পরিচয় ও সাধারণ কথা (Introduction)',
    lines: [
      SpokenLine(
        english: 'Good morning. I am Rifat, from the CAD section.',
        bangla: 'শুভ সকাল। আমি রিফাত, CAD সেকশন থেকে।',
        when: 'নতুন কারো সঙ্গে প্রথম পরিচয়ে — নিজের নাম বসিয়ে বলুন।',
      ),
      SpokenLine(
        english: 'I work on pattern making and grading.',
        bangla: 'আমি প্যাটার্ন বানানো আর গ্রেডিংয়ের কাজ করি।',
        when: 'ইন্টারভিউতে বা কেউ কাজ জানতে চাইলে।',
      ),
      SpokenLine(
        english: 'Please give me five minutes. I am checking it now.',
        bangla: 'দয়া করে পাঁচ মিনিট দিন। আমি এখনই যাচাই করছি।',
        when: 'কেউ তাড়া দিলে — শান্তভাবে সময় চাইতে।',
      ),
      SpokenLine(
        english: 'Sorry, I did not understand. Please say it again slowly.',
        bangla: 'দুঃখিত, আমি বুঝতে পারিনি। দয়া করে আস্তে আবার বলুন।',
        when: 'কথা না বুঝলে — অনুমান করে "হ্যাঁ" বলার চেয়ে এটা বলা ভালো।',
      ),
    ],
  ),
  SpokenGroup(
    title: 'স্পেক ও মাপ নিয়ে (Spec & Measurement)',
    lines: [
      SpokenLine(
        english: 'Please check the spec sheet for this style.',
        bangla: 'দয়া করে এই স্টাইলের স্পেক শিটটা দেখুন।',
        when: 'মাপ নিয়ে সন্দেহ হলে মার্চেন্ডাইজারকে বলতে।',
      ),
      SpokenLine(
        english: 'The chest measurement is 38 inches for size M.',
        bangla: 'M সাইজের বুকের মাপ ৩৮ ইঞ্চি।',
        when: 'মাপ জানাতে — সংখ্যা আর সাইজ বদলে বলুন।',
      ),
      SpokenLine(
        english: 'This measurement is outside the tolerance.',
        bangla: 'এই মাপটা টলারেন্সের বাইরে।',
        when: 'মাপা মাপ স্পেকের সীমা ছাড়ালে (লেভেল ১১)।',
      ),
      SpokenLine(
        english: 'Should I follow the old spec or the revised one?',
        bangla: 'আমি পুরোনো স্পেক অনুসরণ করব, নাকি সংশোধিতটা?',
        when: 'দুটি স্পেক থাকলে — ভুল স্পেকে কাজ করলে পুরো স্যাম্পল বাতিল হয়।',
      ),
    ],
  ),
  SpokenGroup(
    title: 'প্যাটার্ন ও CAD নিয়ে (Pattern & CAD)',
    lines: [
      SpokenLine(
        english: 'The pattern is ready. I will send the DXF file now.',
        bangla: 'প্যাটার্ন তৈরি। আমি এখন DXF ফাইলটা পাঠাচ্ছি।',
        when: 'কাজ শেষ হলে মার্চেন্ডাইজার/বায়ারকে জানাতে।',
      ),
      SpokenLine(
        english: 'Grading is complete for all sizes, S to XXL.',
        bangla: 'সব সাইজের গ্রেডিং শেষ, S থেকে XXL পর্যন্ত।',
        when: 'গ্রেডিং শেষ হলে জানাতে।',
      ),
      SpokenLine(
        english: 'Marker efficiency is 82 percent for this style.',
        bangla: 'এই স্টাইলের মার্কার এফিশিয়েন্সি ৮২ শতাংশ।',
        when: 'মার্কার শেষে এফিশিয়েন্সি জানাতে — সংখ্যা বদলে বলুন।',
      ),
      SpokenLine(
        english: 'Please confirm the seam allowance for this style.',
        bangla: 'দয়া করে এই স্টাইলের সিম অ্যালাউয়েন্স নিশ্চিত করুন।',
        when: 'স্পেকে সিম অ্যালাউয়েন্স পরিষ্কার না থাকলে।',
      ),
    ],
  ),
  SpokenGroup(
    title: 'স্যাম্পল নিয়ে (Sample)',
    lines: [
      SpokenLine(
        english: 'The fit sample is ready for checking.',
        bangla: 'ফিট স্যাম্পল যাচাইয়ের জন্য তৈরি।',
        when: 'স্যাম্পল তৈরি হলে স্যাম্পল সেকশন/মার্চেন্ডাইজারকে।',
      ),
      SpokenLine(
        english: 'We received the buyer comments. We will correct the pattern.',
        bangla: 'আমরা বায়ারের কমেন্ট পেয়েছি। আমরা প্যাটার্ন ঠিক করব।',
        when: 'বায়ারের কমেন্ট এলে উত্তর দিতে।',
      ),
      SpokenLine(
        english:
            'The sleeve is a little tight. I will increase it by half an inch.',
        bangla: 'হাতাটা একটু টাইট। আমি আধা ইঞ্চি বাড়িয়ে দেব।',
        when: 'ফিটিং সমস্যা আর সমাধান জানাতে — অংশ আর মাপ বদলে বলুন।',
      ),
      SpokenLine(
        english: 'When do you need the size set sample?',
        bangla: 'সাইজ সেট স্যাম্পল কবে লাগবে?',
        when: 'ডেডলাইন জানতে — তারিখ না জেনে কাজ শুরু করবেন না।',
      ),
    ],
  ),
];

const List<EmailTemplate> emailTemplates = [
  EmailTemplate(
    title: 'প্যাটার্ন / DXF পাঠানো',
    when:
        'প্যাটার্ন তৈরি হলে বায়ার বা মার্চেন্ডাইজারকে DXF ফাইল '
        'ইমেইলে পাঠানোর সময়।',
    subject: 'Pattern DXF — Style [স্টাইল নম্বর], Size [সাইজ]',
    body:
        'Dear Sir/Madam,\n\n'
        'Please find attached the pattern DXF file for style '
        '[স্টাইল নম্বর], size [সাইজ].\n\n'
        'Seam allowance is included in the pattern. '
        'Please let me know if you need any correction.\n\n'
        'Best regards,\n'
        '[আপনার নাম]\n'
        'CAD Section',
    note:
        '[স্টাইল নম্বর]-এ স্টাইলের নম্বর, [সাইজ]-এ সাইজ (যেমন M), '
        '[আপনার নাম]-এ নিজের নাম বসান। সিম অ্যালাউয়েন্স দেওয়া আছে '
        'কি না অবশ্যই লিখুন — না লিখলে ওপাশে ভুল মাপে কাটতে পারে। '
        'পাঠানোর আগে DXF চেকলিস্ট (লেভেল ১১) মিলিয়ে নিন।',
  ),
  EmailTemplate(
    title: 'স্পেক সংশোধন জানতে চাওয়া',
    when:
        'স্পেকে কোনো মাপ অস্পষ্ট বা দুই জায়গায় দুই রকম থাকলে — '
        'কাজ শুরুর আগেই জেনে নিতে।',
    subject: 'Spec clarification needed — Style [স্টাইল নম্বর]',
    body:
        'Dear Sir/Madam,\n\n'
        'I have a question about the spec of style [স্টাইল নম্বর].\n\n'
        'The [মাপের নাম] is written as [একটি মাপ] in the spec sheet, '
        'but [আরেকটি মাপ] in the tech pack. '
        'Please confirm which one I should follow.\n\n'
        'Thank you.\n\n'
        'Best regards,\n'
        '[আপনার নাম]\n'
        'CAD Section',
    note:
        '[মাপের নাম]-এ মাপের নাম (যেমন chest measurement), '
        'দুটি মাপের জায়গায় দুই জায়গার সংখ্যা বসান। অনুমান করে কাজ '
        'শুরু করলে পুরো স্যাম্পল বাতিল হতে পারে — জিজ্ঞেস করাটাই '
        'পেশাদার কাজ।',
  ),
  EmailTemplate(
    title: 'স্যাম্পল কমেন্টের উত্তর',
    when:
        'বায়ার স্যাম্পলে কমেন্ট (সংশোধন) পাঠালে — প্যাটার্ন ঠিক '
        'করে উত্তর দেওয়ার সময়।',
    subject: 'Revised pattern as per comments — Style [স্টাইল নম্বর]',
    body:
        'Dear Sir/Madam,\n\n'
        'Thank you for your comments on style [স্টাইল নম্বর].\n\n'
        'We have corrected the pattern as follows:\n'
        '1. [প্রথম সংশোধন]\n'
        '2. [দ্বিতীয় সংশোধন]\n\n'
        'Please find attached the revised DXF file. '
        'The new sample will be ready by [তারিখ].\n\n'
        'Best regards,\n'
        '[আপনার নাম]\n'
        'CAD Section',
    note:
        'সংশোধনগুলো একটা একটা করে লিখুন (যেমন "Sleeve length '
        'increased by 0.5 inch") — বায়ার বুঝতে পারে সব কমেন্ট '
        'কাজ করা হয়েছে। [তারিখ]-এ নতুন স্যাম্পলের তারিখ বসান; '
        'যে তারিখ রাখতে পারবেন না, সেটা লিখবেন না।',
  ),
];

/// ফ্যাক্টরি ইংরেজির কুইজ।
const List<QuizQuestion> factoryEnglishQuiz = [
  QuizQuestion(
    question: '"The pattern is ready" মানে কী?',
    options: [
      'প্যাটার্ন তৈরি',
      'প্যাটার্ন হারিয়ে গেছে',
      'প্যাটার্ন কাটা হচ্ছে',
      'প্যাটার্ন লাগবে',
    ],
    correctIndex: 0,
  ),
  QuizQuestion(
    question: 'স্পেকে দুই রকম মাপ থাকলে কী করা উচিত?',
    options: [
      'একটা অনুমান করে কাজ শুরু করা',
      'ইমেইলে জিজ্ঞেস করে নিশ্চিত হওয়া',
      'বড় মাপটা নেওয়া',
      'কাজ বন্ধ রাখা',
    ],
    correctIndex: 1,
  ),
  QuizQuestion(
    question: 'DXF পাঠানোর ইমেইলে কোন তথ্যটা অবশ্যই লিখতে হয়?',
    options: [
      'কাপড়ের রঙ',
      'সিম অ্যালাউয়েন্স দেওয়া আছে কি না',
      'ফ্যাক্টরির ঠিকানা',
      'নিজের বয়স',
    ],
    correctIndex: 1,
  ),
  QuizQuestion(
    question: '"This measurement is outside the tolerance" কখন বলবেন?',
    options: [
      'মাপ ঠিক থাকলে',
      'মাপা মাপ স্পেকের সীমা ছাড়ালে',
      'স্যাম্পল তৈরি হলে',
      'মার্কার শেষ হলে',
    ],
    correctIndex: 1,
  ),
];

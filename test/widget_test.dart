import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/main.dart';
import 'package:patternlearn/ui/measurement_form.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ListView টেনে নামিয়ে [target] না পাওয়া পর্যন্ত স্ক্রল করে।
Future<void> _scrollDownTo(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 20 && target.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('অ্যাপ চালু হয় — "Pattern শিখি" ও ১০টি লেভেল কার্ড দেখায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    expect(find.text('Pattern শিখি'), findsWidgets);
    expect(find.text('লেভেল ১ — বেসিক (Basics)'), findsOneWidget);
    expect(find.text('লেভেল ২ — শরীরের মাপ (Body Measurement)'),
        findsOneWidget);
    // অগ্রগতি: এখনো কোনো লেভেল শেষ হয়নি — নিচে স্ক্রল করার আগেই দেখি,
    // কারণ ListView অনেক নিচে গেলে ওপরের হেডার ট্রি থেকে সরে যায়।
    expect(find.text('0/12 লেভেল সম্পন্ন'), findsOneWidget);
    // v1.8.0-এ লেভেল কার্ডের আগে "হাতে-কলমে শেখো" কার্ড যোগ হয়েছে,
    // তাই ৩ নম্বর কার্ডটি প্রথমে ভিউপোর্টের নিচে থাকে — স্ক্রল করে দেখি।
    await tester.scrollUntilVisible(
      find.text('লেভেল ৩ — বেসিক বডিস ব্লক (Basic Bodice Block)'),
      200,
    );
    expect(find.text('লেভেল ৩ — বেসিক বডিস ব্লক (Basic Bodice Block)'),
        findsOneWidget);
    // ৪ নম্বর কার্ডটি প্রথমে ভিউপোর্টের নিচে থাকে — স্ক্রল করে দেখি।
    await tester.scrollUntilVisible(
      find.text('লেভেল ৪ — হাতা ও শার্ট (Sleeve & Shirt)'),
      200,
    );
    expect(find.text('লেভেল ৪ — হাতা ও শার্ট (Sleeve & Shirt)'),
        findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('লেভেল ৫ — প্যান্ট / ট্রাউজার (Trouser)'),
      200,
    );
    expect(find.text('লেভেল ৫ — প্যান্ট / ট্রাউজার (Trouser)'),
        findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('লেভেল ৬ — কুর্তা ও জ্যাকেট (Kurta & Jacket)'),
      200,
    );
    expect(find.text('লেভেল ৬ — কুর্তা ও জ্যাকেট (Kurta & Jacket)'),
        findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('লেভেল ৭ — ফিটিং ও সাধারণ ভুল (Fitting)'),
      200,
    );
    expect(find.text('লেভেল ৭ — ফিটিং ও সাধারণ ভুল (Fitting)'),
        findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং (Advanced Drafting)'),
      200,
    );
    expect(find.text('লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং (Advanced Drafting)'),
        findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(
        'লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক (Skirt & Dress)',
      ),
      200,
    );
    expect(
      find.text(
        'লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক (Skirt & Dress)',
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('লেভেল ১০ — গার্মেন্টস CAD (CAD)'),
      200,
    );
    expect(find.text('লেভেল ১০ — গার্মেন্টস CAD (CAD)'), findsOneWidget);

    // নিচের নেভিগেশন: "শিখি", "ক্যালকুলেটর" ও "শব্দকোষ"।
    expect(find.text('শিখি'), findsOneWidget);
    expect(find.text('ক্যালকুলেটর'), findsOneWidget);
    expect(find.text('শব্দকোষ'), findsOneWidget);
  });

  testWidgets('লেভেল কার্ডে ট্যাপ করলে আসল লেসন পাতা খোলে',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('লেভেল ১ — বেসিক (Basics)'));
    await tester.pumpAndSettle();

    expect(find.text('লেভেল ১ — প্যাটার্ন কী?'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('যেসব টুল লাগবে'), 200);
    expect(find.text('যেসব টুল লাগবে'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('শব্দকোষ — মনে রাখার শব্দগুলো'),
      200,
    );
    expect(find.text('শব্দকোষ — মনে রাখার শব্দগুলো'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('কুইজ — নিজেকে যাচাই করি'), 200);
    expect(find.text('কুইজ — নিজেকে যাচাই করি'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('সম্পন্ন করেছি'), 200);
    expect(find.text('সম্পন্ন করেছি'), findsOneWidget);
  });

  testWidgets('লেভেল ৩-এ ডিফল্ট মাপে বডিস ড্রাফটের ধাপগুলো দেখায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    // v1.8.0-এ হাতে-কলমে কার্ডের কারণে লেভেল ৩-এর কার্ড নিচে নেমেছে।
    await tester.scrollUntilVisible(
      find.text('লেভেল ৩ — বেসিক বডিস ব্লক (Basic Bodice Block)'),
      200,
    );
    await tester.tap(find.text('লেভেল ৩ — বেসিক বডিস ব্লক (Basic Bodice Block)'));
    await tester.pumpAndSettle();

    // v1.3.0-এ লেভেল পাতার শুরুতে বিগিনার-ব্যাখ্যার টাইল যোগ হয়েছে বলে
    // ড্রাফটের ধাপগুলো একটু নিচে নেমেছে — টেনে নামিয়ে দেখি।
    await _scrollDownTo(tester, find.text('অর্ধ-বুক বের করি'));
    // বুক ৩৮" → অর্ধ-বুক ৩৮ ÷ ২ + ২ = ২১"।
    expect(find.text('অর্ধ-বুক বের করি'), findsOneWidget);
    expect(find.text('21"'), findsOneWidget);
    expect(find.text('Ease কী?'), findsOneWidget);
    expect(find.text('ড্রাফট শেয়ার করি'), findsOneWidget);
  });

  testWidgets('কুইজে সঠিক উত্তর দিলে "সঠিক উত্তর" দেখায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('লেভেল ১ — বেসিক (Basics)'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('কাপড় কাটার কাগজের নকশা'),
      200,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('কাপড় কাটার কাগজের নকশা'));
    await tester.pumpAndSettle();

    expect(find.text('সঠিক উত্তর! খুব ভালো।'), findsOneWidget);
    expect(find.text('পরের প্রশ্ন'), findsOneWidget);
  });

  testWidgets('ক্যালকুলেটর ট্যাবে তিনটি সেকশন দেখায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('ক্যালকুলেটর'));
    await tester.pumpAndSettle();

    expect(find.text('বডিস ব্লক ক্যালকুলেটর'), findsOneWidget);
    // এই পাতায় TextField-গুলোর নিজস্ব Scrollable আছে বলে
    // scrollUntilVisible এখানে চলে না — ListView টেনে নামিয়ে খুঁজি।
    await _scrollDownTo(tester, find.text('হাতার ক্যালকুলেটর'));
    expect(find.text('হাতার ক্যালকুলেটর'), findsOneWidget);
    await _scrollDownTo(tester, find.text('সাইজ গ্রেডিং (Size Grading)'));
    expect(find.text('সাইজ গ্রেডিং (Size Grading)'), findsOneWidget);
    // বেস M বুক ৩৮" → XXL বুক ৪৪"।
    await _scrollDownTo(tester, find.text('XXL'));
    expect(find.text('XXL'), findsOneWidget);
    // ৪৪" দুইবার আসে — XXL-এর বুক আর XL-এর নিতম্ব, দুটোই ৪৪"।
    expect(find.text('44"'), findsNWidgets(2));
  });

  testWidgets('মাপের ফর্মে খালি ঘরে সংরক্ষণ করলে বাংলা ত্রুটি দেখায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MeasurementForm(keys: ['chest']),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();

    expect(find.text('বুক-এর মাপ দিন।'), findsOneWidget);
  });

  testWidgets('লেভেল ৮ কার্ডে ট্যাপ করলে অ্যাডভান্সড ড্রাফটিং পাতা খোলে',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং (Advanced Drafting)'),
      200,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং (Advanced Drafting)'),
    );
    await tester.pumpAndSettle();

    expect(find.text('লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং'), findsOneWidget);
    // এই পাতায় TextField-গুলোর নিজস্ব Scrollable আছে বলে
    // scrollUntilVisible এখানে চলে না — ListView টেনে নামিয়ে খুঁজি।
    await _scrollDownTo(
      tester,
      find.text('ডার্ট ম্যানিপুলেশন (Dart Manipulation) কী?'),
    );
    expect(find.text('ডার্ট ম্যানিপুলেশন (Dart Manipulation) কী?'),
        findsOneWidget);
    await _scrollDownTo(tester, find.text('কুইজ — নিজেকে যাচাই করি'));
    expect(find.text('কুইজ — নিজেকে যাচাই করি'), findsOneWidget);
  });

  testWidgets('লেভেল ৯-এ ডিফল্ট মাপে স্কার্ট ড্রাফটের মান দেখায়',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(
        'লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক (Skirt & Dress)',
      ),
      200,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(
        'লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক (Skirt & Dress)',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক'),
        findsOneWidget);
    // কোমর ৩০, নিতম্ব ৪০ → কোয়ার্টার কোমর ৮", কোয়ার্টার নিতম্ব ১১"।
    // এই পাতায় TextField আছে বলে scrollUntilVisible চলে না।
    await _scrollDownTo(
      tester,
      find.text('কোয়ার্টার কোমর — কোমর ÷ ৪ + ০.৫'),
    );
    expect(find.text('কোয়ার্টার কোমর — কোমর ÷ ৪ + ০.৫'), findsOneWidget);
    expect(find.text('8"'), findsWidgets);
  });

  testWidgets('লেভেল ১০ কার্ডে ট্যাপ করলে CAD পাতা খোলে',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('লেভেল ১০ — গার্মেন্টস CAD (CAD)'),
      200,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('লেভেল ১০ — গার্মেন্টস CAD (CAD)'));
    await tester.pumpAndSettle();

    expect(find.text('লেভেল ১০ — গার্মেন্টস CAD'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Gerber AccuMark'), 200);
    expect(find.text('Gerber AccuMark'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('কুইজ — নিজেকে যাচাই করি'), 200);
    expect(find.text('কুইজ — নিজেকে যাচাই করি'), findsOneWidget);
  });
}

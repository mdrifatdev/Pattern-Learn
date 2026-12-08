import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/main.dart';
import 'package:patternlearn/ui/certificate_page.dart';
import 'package:patternlearn/ui/level12_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('হোমে লেভেল ১২-এর কার্ড দেখায়, প্রগ্রেস ০/১২', (tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();
    expect(find.text('0/12 লেভেল সম্পন্ন'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('লেভেল ১২ — চাকরির প্রস্তুতি (Job Ready)'),
      200,
    );
    expect(
      find.text('লেভেল ১২ — চাকরির প্রস্তুতি (Job Ready)'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('আমার সার্টিফিকেট'), 200);
    expect(find.text('আমার সার্টিফিকেট'), findsOneWidget);
  });

  testWidgets('লেভেল ১২ পাতা খোলে — বিগিনার টাইল, সেকশন আর কুইজ', (
    tester,
  ) async {
    // পাতাটা লম্বা আর ListView লেজিভাবে বানায় — ভিউপোর্ট বড় করে
    // পুরো পাতা একবারে বানানো হয়, স্ক্রল ছাড়াই সব শিরোনাম মেলে।
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Level12Page()),
    );
    await tester.pumpAndSettle();
    expect(find.text('লেভেল ১২ — চাকরির প্রস্তুতি (Job Ready)'), findsOneWidget);
    expect(
      find.text('একদম নতুনদের জন্য — ধাপে ধাপে ব্যাখ্যা'),
      findsOneWidget,
    );
    expect(find.text('পোর্টফোলিও বানানো'), findsOneWidget);
    expect(find.text('আমার পোর্টফোলিও — এখনকার অবস্থা'), findsOneWidget);
    expect(find.text('ইন্টারভিউ প্রশ্নোত্তর'), findsOneWidget);
    expect(find.textContaining('বুক ৩৮"-এর বডিসের বুকের পাশের পয়েন্ট'), findsWidgets);
    expect(
      find.text('ফ্যাক্টরি ওয়ার্কফ্লো — বায়ার স্পেক থেকে শিপমেন্ট'),
      findsOneWidget,
    );
    expect(find.text('সময়সূচি — ৫০০০ পিস শার্টের অর্ডার'), findsOneWidget);
    expect(find.text('ক্যাপস্টোন প্রজেক্ট — পুরো একটা শার্ট'), findsOneWidget);
    expect(find.text('ক্যাপস্টোন প্রজেক্ট খুলি'), findsOneWidget);
    expect(find.text('সমাপনী সার্টিফিকেট'), findsWidgets);
    expect(find.text('আমার সার্টিফিকেট দেখি'), findsOneWidget);
    expect(find.text('চাকরির প্রস্তুতিতে সাধারণ ভুল'), findsOneWidget);
    // ৬টি কুইজের শিরোনাম।
    expect(find.text('কুইজ — পোর্টফোলিও'), findsOneWidget);
    expect(find.text('কুইজ — মক ইন্টারভিউ'), findsOneWidget);
    expect(find.text('কুইজ — ফ্যাক্টরি ওয়ার্কফ্লো'), findsOneWidget);
    expect(find.text('কুইজ — ক্যাপস্টোন'), findsOneWidget);
    expect(find.text('কুইজ — সার্টিফিকেট'), findsOneWidget);
    expect(find.text('কুইজ — চাকরির প্রস্তুতি (রিভিশন)'), findsOneWidget);
  });

  testWidgets('লেভেল ১২-এর বিগিনার টাইল খুললে ৪টি বাক্সের উপমা দেখায়', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Level12Page()),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('একদম নতুনদের জন্য — ধাপে ধাপে ব্যাখ্যা'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('পোর্টফোলিও — কাজের নমুনার ঝুলি'),
      findsOneWidget,
    );
    expect(
      find.text('ফ্যাক্টরি ওয়ার্কফ্লো — রিলে দৌড়ের ব্যাটন'),
      findsOneWidget,
    );
    expect(find.textContaining('উপমা:'), findsWidgets);
    expect(find.textContaining('সাধারণ ভুল:'), findsWidgets);
  });

  testWidgets('সার্টিফিকেট পাতা — কিছুই শেষ না হলে বাকি দেখায়', (
    tester,
  ) async {
    // পাতাটা লম্বা আর ListView লেজিভাবে বানায় — ভিউপোর্ট বড় করে
    // পুরো পাতা একবারে বানানো হয়।
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: CertificatePage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('সমাপনী সার্টিফিকেট'), findsWidgets);
    expect(find.text('লেভেল সম্পন্ন'), findsOneWidget);
    expect(find.text('0/12'), findsOneWidget);
    expect(find.text('সার্টিফিকেট এখনো বাকি'), findsOneWidget);
    expect(find.text('সার্টিফিকেট পেতে এখনো বাকি'), findsOneWidget);
    expect(find.text('সার্টিফিকেট শেয়ার করি'), findsOneWidget);
  });

  testWidgets('সার্টিফিকেট পাতা — সব শর্ত পূরণ হলে প্রাপ্ত দেখায়', (
    tester,
  ) async {
    final values = <String, Object>{};
    for (var i = 1; i <= 12; i++) {
      values['pl_lesson_complete_level_$i'] = true;
    }
    values['pl_quiz_best_final_exam'] = 15;
    for (final id in ['shirt', 'pant', 'kurta']) {
      for (var i = 0; i < 6; i++) {
        values['pl_project_${id}_stage_$i'] = true;
      }
    }
    for (var i = 0; i < 8; i++) {
      values['pl_project_capstone_stage_$i'] = true;
    }
    values['pl_quiz_best_level_12_portfolio'] = 4;
    SharedPreferences.setMockInitialValues(values);
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: CertificatePage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('12/12'), findsOneWidget);
    expect(find.text('15/20'), findsOneWidget);
    expect(find.text('4/4 (ক্যাপস্টোনসহ)'), findsOneWidget);
    expect(find.text('✓ সার্টিফিকেট প্রাপ্ত'), findsOneWidget);
  });
}

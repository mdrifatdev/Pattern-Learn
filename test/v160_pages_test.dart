import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/data/diy.dart';
import 'package:patternlearn/main.dart';
import 'package:patternlearn/ui/diy_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('হোমে "নিজে বানাও" কার্ড দেখায়, প্রগ্রেস ০/২', (tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('নিজে বানাও (Nije Banao)'),
      200,
    );
    expect(find.text('নিজে বানাও (Nije Banao)'), findsOneWidget);
    expect(find.text('0/2 গাইড সম্পন্ন'), findsOneWidget);
  });

  testWidgets('নিজে বানাও পাতায় দুটি গাইডের কার্ড দেখায়', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DiyPage()));
    await tester.pumpAndSettle();
    expect(find.text('নিজে বানাও (Nije Banao)'), findsOneWidget);
    expect(find.text('টি-শার্ট বানাও'), findsOneWidget);
    expect(find.text('প্যান্ট বানাও'), findsOneWidget);
  });

  testWidgets('টি-শার্ট গাইডের পাতা খোলে — মাপ, ধাপ, ভিডিও, কুইজ', (
    tester,
  ) async {
    // পাতাটা লম্বা আর ListView লেজিভাবে বানায় — ভিউপোর্ট বড় করে
    // পুরো পাতা একবারে বানানো হয়, স্ক্রল ছাড়াই সব শিরোনাম মেলে।
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: DiyGuidePage(guide: teeGuide)),
    );
    await tester.pumpAndSettle();
    expect(find.text('টি-শার্ট বানাও'), findsWidgets);
    expect(find.text('উদাহরণের মাপ (M সাইজ)'), findsOneWidget);
    expect(find.text('ধাপে ধাপে — টিক দিয়ে এগোন'), findsOneWidget);
    expect(find.text('১. টুকরো কাটুন'), findsOneWidget);
    expect(find.text('২. কাঁধের সেলাই দিন'), findsOneWidget);
    expect(find.text('৩. নেকব্যান্ড লাগান'), findsOneWidget);
    expect(find.text('৪. হাতা লাগান (ফ্ল্যাট)'), findsOneWidget);
    expect(find.text('৫. বগল আর পাশের সেলাই — একসঙ্গে'), findsOneWidget);
    expect(find.text('৬. হেম দিন — হাতা আর নিচ'), findsOneWidget);
    expect(find.text('ভিডিও দেখুন — ধাপে ধাপে'), findsOneWidget);
    expect(
      find.text('Melly Sews — How to Sew a T-shirt (ভিডিওসহ)'),
      findsOneWidget,
    );
    expect(
      find.text('Made Everyday — 5 Steps to the Basic Tee'),
      findsOneWidget,
    );
    expect(find.text('কুইজ — টি-শার্ট বানাও'), findsOneWidget);
    // ধাপের বিগিনার-সারিগুলো আছে।
    expect(find.textContaining('উপমা:'), findsWidgets);
    expect(find.textContaining('কেন?'), findsWidgets);
    expect(find.textContaining('সাধারণ ভুল'), findsWidgets);
  });

  testWidgets('প্যান্ট গাইডের পাতা খোলে — ৬ ধাপ, ভিডিও, কুইজ', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: DiyGuidePage(guide: pantGuide)),
    );
    await tester.pumpAndSettle();
    expect(find.text('প্যান্ট বানাও'), findsWidgets);
    expect(find.text('১. টুকরো কাটুন'), findsOneWidget);
    expect(find.text('২. ক্রোচের সেলাই দিন'), findsOneWidget);
    expect(find.text('৩. পাশের সেলাই দিন'), findsOneWidget);
    expect(find.text('৪. ইনসিম সেলাই করুন — একটানা'), findsOneWidget);
    expect(find.text('৫. কোমরের ব্যান্ড আর ইলাস্টিক লাগান'), findsOneWidget);
    expect(find.text('৬. হেম দিন — পায়ের তলা'), findsOneWidget);
    expect(
      find.text('Melly Sews — Sew Pajama Pants (ভিডিওসহ)'),
      findsOneWidget,
    );
    expect(
      find.text('Sewing Therapy — Pyjama Pants (ভিডিওসহ)'),
      findsOneWidget,
    );
    expect(find.text('কুইজ — প্যান্ট বানাও'), findsOneWidget);
  });

  testWidgets('ধাপে টিক দিলে সংরক্ষিত হয়, সব ধাপে টিক দিলে সম্পন্ন দেখায়', (
    tester,
  ) async {
    // ভিউপোর্ট বড় করে পুরো পাতা একবারে বানানো হয়, যাতে সব চেকবক্স
    // স্ক্রল ছাড়াই পাওয়া যায়।
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: DiyGuidePage(guide: teeGuide)),
    );
    await tester.pumpAndSettle();
    // প্রথম ধাপের চেকবক্সে টিক দিন।
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('pl_diy_diy_tee_step_0'), isTrue);
    // বাকি ৫ ধাপেও টিক দিন — সম্পন্ন বার্তা আসবে।
    for (var i = 1; i < 6; i++) {
      await tester.tap(find.byType(Checkbox).at(i));
      await tester.pumpAndSettle();
    }
    expect(find.text('অভিনন্দন! গাইডটি সম্পন্ন হয়েছে'), findsOneWidget);
  });
}

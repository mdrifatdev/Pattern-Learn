import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/main.dart';
import 'package:patternlearn/ui/level11_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('হোমে লেভেল ১১-এর কার্ড দেখায়, প্রগ্রেস ০/১১', (tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();
    expect(find.text('0/11 লেভেল সম্পন্ন'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('লেভেল ১১ — CAD প্র্যাকটিকাল (CAD Practical)'),
      200,
    );
    expect(
      find.text('লেভেল ১১ — CAD প্র্যাকটিকাল (CAD Practical)'),
      findsOneWidget,
    );
  });

  testWidgets('লেভেল ১১ পাতা খোলে — বিগিনার টাইল, সেকশন আর কুইজ', (
    tester,
  ) async {
    // পাতাটা লম্বা (~১০৭০০px) আর ListView লেজিভাবে বানায় — স্ক্রলের
    // জানালার বাইরের শিরোনাম গাছ থেকে সরে যায়। তাই ভিউপোর্ট বড় করে
    // পুরো পাতা একবারে বানানো হয়, স্ক্রল ছাড়াই সব শিরোনাম মেলে।
    tester.view.physicalSize = const Size(800, 12000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Level11Page()),
    );
    await tester.pumpAndSettle();
    expect(find.text('লেভেল ১১ — CAD প্র্যাকটিকাল'), findsOneWidget);
    expect(
      find.text('একদম নতুনদের জন্য — ধাপে ধাপে ব্যাখ্যা'),
      findsOneWidget,
    );
    expect(
      find.text('সফটওয়্যার হাঁটা-চলা — Gerber, Lectra, Optitex, Tukatech'),
      findsOneWidget,
    );
    expect(find.text('CAD-এ বডিস ব্লক আঁকা'), findsOneWidget);
    expect(find.text('গ্রেড রুল টেবিল'), findsWidgets);
    expect(find.text('মার্কার এফিশিয়েন্সি'), findsWidgets);
    expect(find.text('বায়ার স্পেক পড়া'), findsOneWidget);
    expect(find.text('স্যাম্পল অ্যাপ্রুভাল'), findsOneWidget);
    expect(find.text('DXF চেকলিস্ট'), findsOneWidget);
    expect(find.text('সাধারণ CAD ভুল আর সমাধান'), findsOneWidget);
    // ৬টি কুইজের শিরোনাম।
    expect(find.text('কুইজ — সফটওয়্যার'), findsOneWidget);
    expect(find.text('কুইজ — CAD বডিস'), findsOneWidget);
    expect(find.text('কুইজ — গ্রেডিং'), findsOneWidget);
    expect(find.text('কুইজ — মার্কার'), findsOneWidget);
    expect(find.text('কুইজ — স্পেক ও স্যাম্পল'), findsOneWidget);
    expect(find.text('কুইজ — DXF ও স্যাম্পল অ্যাপ্রুভাল'), findsOneWidget);
  });

  testWidgets('লেভেল ১১-এর বিগিনার টাইল খুললে ৪টি বাক্সের উপমা দেখায়', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Level11Page()),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('একদম নতুনদের জন্য — ধাপে ধাপে ব্যাখ্যা'),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('CAD বডিস — একই মাপ, শুধু মাধ্যম বদলেছে'),
      findsOneWidget,
    );
    expect(
      find.text('গ্রেড রুল টেবিল — একবার লিখলেই সব সাইজ'),
      findsOneWidget,
    );
    expect(find.textContaining('উপমা:'), findsWidgets);
    expect(find.textContaining('সাধারণ ভুল:'), findsWidgets);
  });
}

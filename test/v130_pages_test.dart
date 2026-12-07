import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/main.dart';
import 'package:patternlearn/ui/final_exam_page.dart';
import 'package:patternlearn/ui/library_page.dart';
import 'package:patternlearn/ui/projects_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('প্রজেক্ট ট্যাবে ৩টি প্রজেক্ট দেখায়', (tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('প্রজেক্ট'));
    await tester.pumpAndSettle();
    expect(find.text('প্র্যাকটিস প্রজেক্ট'), findsOneWidget);
    expect(find.textContaining('শার্ট প্রজেক্ট'), findsOneWidget);
    expect(find.textContaining('প্যান্ট প্রজেক্ট'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('কুর্তা প্রজেক্ট'), 200);
    expect(find.textContaining('কুর্তা প্রজেক্ট'), findsOneWidget);
  });

  testWidgets('লাইব্রেরি ট্যাবে বিল্ট-ইন টেমপ্লেট দেখায়', (tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('লাইব্রেরি'));
    await tester.pumpAndSettle();
    expect(find.text('প্যাটার্ন লাইব্রেরি'), findsOneWidget);
    expect(find.text('M সাইজের শার্ট (বুক ৩৮")'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('আমার সংরক্ষিত প্যাটার্ন'), 200);
    expect(find.text('আমার সংরক্ষিত প্যাটার্ন'), findsOneWidget);
  });

  testWidgets('শার্ট প্রজেক্টে ৬টি ধাপ আর সেলফ-চেক দেখায়', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProjectsPage()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('শার্ট প্রজেক্ট'));
    await tester.pumpAndSettle();
    expect(find.text('১. মাপ নিন (লেভেল ২)'), findsOneWidget);
    expect(find.textContaining('নিজেকে যাচাই করুন'), findsWidgets);
    await tester.scrollUntilVisible(find.text('প্রজেক্টটি শেয়ার করি'), 200);
    expect(find.text('প্রজেক্টটি শেয়ার করি'), findsOneWidget);
    expect(find.text('A4 প্রিন্ট-সারাংশ শেয়ার করি'), findsOneWidget);
  });

  testWidgets('ফাইনাল পরীক্ষার পাতা খোলে — ২০টি প্রশ্ন', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FinalExamPage()));
    await tester.pumpAndSettle();
    expect(find.text('ফাইনাল রিভিশন পরীক্ষা — সব ১০টি লেভেল'), findsOneWidget);
    expect(find.textContaining('কুইজ — প্রশ্ন 1/20'), findsOneWidget);
  });

  testWidgets('লেভেল পাতায় বিগিনার-ব্যাখ্যার টাইল থাকে', (tester) async {
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('লেভেল ১ — বেসিক (Basics)'));
    await tester.pumpAndSettle();
    expect(
      find.text('একদম নতুনদের জন্য — ধাপে ধাপে ব্যাখ্যা'),
      findsOneWidget,
    );
    // ট্যাপ করে খুললে উপমা আর সাধারণ ভুল দেখা যায়।
    await tester.tap(
      find.text('একদম নতুনদের জন্য — ধাপে ধাপে ব্যাখ্যা'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('উপমা:'), findsWidgets);
    expect(find.textContaining('সাধারণ ভুল:'), findsWidgets);
  });

  testWidgets('লাইব্রেরি পাতা একা খোলে', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LibraryPage()));
    await tester.pumpAndSettle();
    expect(find.text('বিল্ট-ইন টেমপ্লেট'), findsOneWidget);
  });
}

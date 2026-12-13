import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/data/cheat_sheets.dart';
import 'package:patternlearn/data/factory_english.dart';
import 'package:patternlearn/data/garments.dart';
import 'package:patternlearn/main.dart';
import 'package:patternlearn/ui/cheat_sheets_page.dart';
import 'package:patternlearn/ui/drills_page.dart';
import 'package:patternlearn/ui/factory_english_page.dart';
import 'package:patternlearn/ui/flashcards_page.dart';
import 'package:patternlearn/ui/garments_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('চিট শিটের ডেটা', () {
    test('৪টি সফটওয়্যার, প্রতিটিতে ৫টি কাজের দল', () {
      expect(cheatSheets.length, 4);
      for (final sheet in cheatSheets) {
        expect(sheet.groups.length, 5);
        for (final group in sheet.groups) {
          expect(group.commands, isNotEmpty);
          for (final command in group.commands) {
            expect(command.name, isNotEmpty);
            expect(command.meaning, isNotEmpty);
          }
        }
      }
    });
  });

  group('ফ্যাক্টরি ইংরেজির ডেটা', () {
    test('বলার লাইন, ইমেইল টেমপ্লেট আর কুইজ আছে', () {
      expect(spokenGroups.length, 4);
      for (final group in spokenGroups) {
        expect(group.lines.length, greaterThanOrEqualTo(4));
        for (final line in group.lines) {
          expect(line.english, isNotEmpty);
          expect(line.bangla, isNotEmpty);
          expect(line.when, isNotEmpty);
        }
      }
      expect(emailTemplates.length, 3);
      for (final template in emailTemplates) {
        expect(template.subject, contains('['));
        expect(template.body, contains('['));
        expect(template.note, isNotEmpty);
      }
      expect(factoryEnglishQuiz.length, 4);
    });
  });

  testWidgets('হোমে v1.7.0-এর পাঁচটি কার্ড দেখায়', (tester) async {
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();
    expect(find.text('প্র্যাকটিস ড্রিল (Practice Drills)'), findsOneWidget);
    expect(find.text('নতুন পোশাকের ড্রাফট'), findsOneWidget);
    expect(find.text('CAD চিট শিট (Cheat Sheets)'), findsOneWidget);
    expect(find.text('ফ্ল্যাশকার্ড (Flashcards)'), findsOneWidget);
    expect(find.text('ফ্যাক্টরি ইংরেজি (Factory English)'), findsOneWidget);
    // পুরোনো অংশগুলোও আছে — প্রগ্রেস x/12 অপরিবর্তিত।
    expect(find.text('0/12 লেভেল সম্পন্ন'), findsOneWidget);
    expect(find.text('নিজে বানাও (Nije Banao)'), findsOneWidget);
  });

  testWidgets('ড্রিল পাতায় তিনটি বিভাগ দেখায়', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DrillsPage()));
    await tester.pumpAndSettle();
    expect(find.text('মাপের হিসাব'), findsOneWidget);
    expect(find.text('গ্রেডিংয়ের হিসাব'), findsOneWidget);
    expect(find.text('মার্কার এফিশিয়েন্সি'), findsOneWidget);
  });

  testWidgets('গার্মেন্ট পাতায় চারটি পোশাক, লেসন পাতা খোলে', (tester) async {
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: GarmentsPage()));
    await tester.pumpAndSettle();
    expect(find.text('টি-শার্টের ড্রাফট (T-shirt)'), findsOneWidget);
    expect(find.text('পোলো শার্টের ড্রাফট (Polo Shirt)'), findsOneWidget);
    expect(find.text('হুডির ড্রাফট (Hoodie)'), findsOneWidget);
    expect(find.text('জিন্স প্যান্টের ড্রাফট (Jeans)'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: GarmentLessonPage(lesson: jeansLesson)),
    );
    await tester.pumpAndSettle();
    expect(find.text('উদাহরণের মাপ (M সাইজ)'), findsOneWidget);
    expect(find.text('প্যাটার্নের টুকরোগুলো'), findsOneWidget);
    expect(find.text('ধাপে ধাপে ড্রাফট'), findsOneWidget);
    expect(find.text('১. ট্রাউজার ব্লক দিয়ে শুরু করুন'), findsOneWidget);
  });

  testWidgets('চিট শিট পাতায় চারটি সফটওয়্যার দেখায়', (tester) async {
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CheatSheetsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Gerber AccuMark'), findsOneWidget);
    expect(find.text('Lectra Modaris'), findsOneWidget);
    expect(find.text('Optitex'), findsOneWidget);
    expect(find.text('Tukatech (TUKAcad)'), findsOneWidget);
  });

  testWidgets('ফ্ল্যাশকার্ড: ট্যাপে অর্থ, জানি চিহ্নে অগ্রগতি বাড়ে', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: FlashcardsPage()));
    await tester.pumpAndSettle();
    expect(find.text('জানা শব্দ: 0/146'), findsOneWidget);
    expect(find.text('অর্থ দেখতে কার্ডে ট্যাপ করুন'), findsOneWidget);

    // কার্ডে ট্যাপ করলে অর্থ খোলে।
    await tester.tap(find.text('অর্থ দেখতে কার্ডে ট্যাপ করুন'));
    await tester.pumpAndSettle();
    expect(find.text('অর্থ দেখতে কার্ডে ট্যাপ করুন'), findsNothing);

    // "জানি" চাপলে অগ্রগতি ১ হয়, পরের কার্ড আসে।
    await tester.tap(find.text('জানি'));
    await tester.pumpAndSettle();
    expect(find.text('জানা শব্দ: 1/146'), findsOneWidget);
    expect(find.text('কার্ড 2/146'), findsOneWidget);
  });

  testWidgets('ফ্যাক্টরি ইংরেজি পাতা খোলে — লাইন, টেমপ্লেট, কুইজ', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: FactoryEnglishPage()));
    await tester.pumpAndSettle();
    expect(find.text('পরিচয় ও সাধারণ কথা (Introduction)'), findsOneWidget);
    expect(
      find.text('The pattern is ready. I will send the DXF file now.'),
      findsOneWidget,
    );
    expect(find.text('ইমেইল লেখার টেমপ্লেট (Email Templates)'), findsOneWidget);
    expect(find.text('প্যাটার্ন / DXF পাঠানো'), findsOneWidget);
    expect(find.text('কুইজ — নিজেকে যাচাই করুন'), findsOneWidget);
  });
}

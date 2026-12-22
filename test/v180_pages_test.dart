import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/data/hands_on.dart';
import 'package:patternlearn/main.dart';
import 'package:patternlearn/ui/draw_yourself_page.dart';
import 'package:patternlearn/ui/hands_on_canvas.dart';
import 'package:patternlearn/ui/hands_on_page.dart';
import 'package:patternlearn/ui/mistake_page.dart';
import 'package:patternlearn/ui/order_page.dart';
import 'package:patternlearn/ui/playground_page.dart';
import 'package:patternlearn/ui/watch_draft_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 16000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// ক্যানভাসে ইঞ্চির হিসাবে ট্যাপ করে।
  Future<void> tapInch(
    WidgetTester tester,
    double frameWidth,
    double frameHeight,
    double xInch,
    double yInch,
  ) async {
    final canvasFinder = find.byType(HandsOnCanvas);
    final box = tester.renderObject<RenderBox>(canvasFinder);
    final topLeft = box.localToGlobal(Offset.zero);
    final transform = computeCanvasTransform(
      box.size,
      frameWidth,
      frameHeight,
    );
    await tester.tapAt(topLeft + transform.inchToPixel(xInch, yInch));
    await tester.pump();
  }

  test('ক্যানভাসের রূপান্তর উল্টোদিকেও ঠিক থাকে', () {
    final transform = computeCanvasTransform(const Size(400, 400), 21, 16);
    final pixel = transform.inchToPixel(21, 11.5);
    final (x, y) = transform.pixelToInch(pixel);
    expect(x, closeTo(21, 0.001));
    expect(y, closeTo(11.5, 0.001));
    // মূলবিন্দু বাঁ-ওপরের প্যাডিংয়ের ভেতরে থাকে।
    final origin = transform.inchToPixel(0, 0);
    expect(origin.dx, greaterThanOrEqualTo(30));
    expect(origin.dy, greaterThanOrEqualTo(30));
  });

  testWidgets('হোমে হাতে-কলমে কার্ড, ট্যাপে পাঁচটি মোড', (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(const PatternLearnApp());
    await tester.pumpAndSettle();

    expect(find.text('হাতে-কলমে শেখো'), findsOneWidget);
    await tester.tap(find.text('হাতে-কলমে শেখো'));
    await tester.pumpAndSettle();

    expect(find.byType(HandsOnPage), findsOneWidget);
    expect(find.textContaining('নিজে আঁকো'), findsWidgets);
    expect(find.textContaining('দেখে শেখো'), findsWidgets);
    expect(find.textContaining('ভুল ধরো'), findsWidgets);
    expect(find.textContaining('ধাপ সাজাও'), findsWidgets);
    expect(find.textContaining('মাপ বদলে দেখো'), findsWidgets);
  });

  testWidgets('নিজে আঁকো: ঠিক জায়গায় ট্যাপে পরের ধাপ, ভুলে দিক নির্দেশ',
      (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(
      const MaterialApp(home: DrawYourselfPage()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('বেসিক বডিস ব্লক').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('ধাপ 1/9'), findsOneWidget);

    // ভুল ট্যাপ: একদম ডান-নিচে — দিক নির্দেশ আসবে, ধাপ এগোবে না।
    await tapInch(tester, 21, 16, 20, 15);
    expect(find.textContaining('আরেকটু'), findsOneWidget);
    expect(find.textContaining('ধাপ 1/9'), findsOneWidget);

    // ঠিক ট্যাপ: মূলবিন্দু (0, 0) — পরের ধাপে যাবে।
    await tapInch(tester, 21, 16, 0, 0);
    expect(find.textContaining('ঠিক হয়েছে'), findsOneWidget);
    expect(find.textContaining('ধাপ 2/9'), findsOneWidget);

    // গলার পাশ (2.5, 0)।
    await tapInch(tester, 21, 16, 2.5, 0);
    expect(find.textContaining('ধাপ 3/9'), findsOneWidget);
  });

  testWidgets('দেখে শেখো: পরের ধাপে আঁকা এগোয়', (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: WatchDraftPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('বেসিক বডিস ব্লক').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('চালু করো'), findsWidgets);

    await tester.tap(find.textContaining('পরের ধাপ'));
    await tester.pump();
    expect(find.textContaining('ধাপ 1/9'), findsOneWidget);

    await tester.tap(find.textContaining('আগের ধাপ'));
    await tester.pump();
    expect(find.textContaining('ধাপ 1/9'), findsNothing);
  });

  testWidgets('ভুল ধরো: ভুলের জায়গায় ট্যাপে ব্যাখ্যা, তারপর পরের ভুল',
      (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: MistakePage()));
    await tester.pumpAndSettle();

    final first = mistakeExercises.first;
    expect(find.textContaining('ভুল 1/'), findsOneWidget);

    await tapInch(
      tester,
      first.frameWidth,
      first.frameHeight,
      first.errorX,
      first.errorY,
    );
    expect(find.textContaining('ঠিক ধরেছো'), findsOneWidget);

    await tester.tap(find.textContaining('পরের ভুল'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ভুল 2/'), findsOneWidget);
  });

  testWidgets('ধাপ সাজাও: ভুল ধাপে বাধা, ঠিক ধাপে এগোয়', (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: OrderPage()));
    await tester.pumpAndSettle();

    final cadSet = orderExercises.firstWhere(
      (e) => e.id == 'cad_workflow_order',
    );
    await tester.tap(find.textContaining(cadSet.title).first);
    await tester.pumpAndSettle();

    // শেষ ধাপটা আগে ট্যাপ — ভুল।
    await tester.tap(find.text(cadSet.steps.last).first);
    await tester.pump();
    expect(find.textContaining('এটা এখন না'), findsOneWidget);

    // প্রথম ধাপটা ট্যাপ — ঠিক, তালিকায় বসবে।
    await tester.tap(find.text(cadSet.steps.first).first);
    await tester.pump();
    expect(find.textContaining('ঠিক!'), findsOneWidget);
  });

  testWidgets('মাপ বদলে দেখো: বুকের স্লাইডার বদলালে সংখ্যা বদলায়',
      (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(const MaterialApp(home: PlaygroundPage()));
    await tester.pumpAndSettle();

    // ডিফল্ট: অর্ধ-বুক 21"।
    expect(find.textContaining('21"'), findsWidgets);

    // প্রথম স্লাইডার (বুক) 38 → 42।
    final chestSlider = tester.widget<Slider>(find.byType(Slider).first);
    chestSlider.onChanged!(42);
    await tester.pump();

    // অর্ধ-বুক 42/2 + 2 = 23", আর বদলের নোট আসবে।
    expect(find.textContaining('23"'), findsWidgets);
    expect(find.textContaining('কী বদলালো'), findsOneWidget);
  });
}

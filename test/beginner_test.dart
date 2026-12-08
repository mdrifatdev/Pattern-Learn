import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/data/beginner.dart';

void main() {
  test('প্রতিটি লেভেলের বিগিনার-পরিচয় আছে', () {
    for (var i = 1; i <= 12; i++) {
      final intro = beginnerIntros['level_$i'];
      expect(intro, isNotNull, reason: 'level_$i-এর পরিচয় নেই');
      expect(intro!.whatYouWillLearn, isNotEmpty);
      expect(intro.prerequisites, isNotEmpty);
      expect(
        ['bodice', 'trouser', 'skirt', 'sleeve', 'general'],
        contains(intro.diagramKind),
      );
    }
  });

  test('প্রতিটি লেভেলে ৪টি বিগিনার-বাক্স আছে, সব ক্ষেত্র ভরা', () {
    for (var i = 1; i <= 12; i++) {
      final boxes = beginnerBoxes['level_$i'];
      expect(boxes, isNotNull, reason: 'level_$i-এর বাক্স নেই');
      expect(boxes!.length, 4, reason: 'level_$i-এ ৪টি বাক্স থাকতে হবে');
      for (final box in boxes) {
        expect(box.heading, isNotEmpty);
        expect(box.analogy, isNotEmpty);
        expect(box.why, isNotEmpty);
        expect(box.workedExample, isNotEmpty);
        expect(box.mistake, isNotEmpty);
        expect(box.glossaryTerms, isNotEmpty);
      }
    }
    // মোট ৪৮টি বাক্স।
    final total = beginnerBoxes.values.fold<int>(
      0,
      (sum, boxes) => sum + boxes.length,
    );
    expect(total, 48);
  });

  test('বিগিনার-বাক্সের উদাহরণে সংখ্যা আছে', () {
    // প্রতিটি উদাহরণে অন্তত একটি সংখ্যা থাকতে হবে (হাতে-কলমে হিসাব)।
    final digit = RegExp(r'[০-৯0-9]');
    for (final boxes in beginnerBoxes.values) {
      for (final box in boxes) {
        expect(
          digit.hasMatch(box.workedExample),
          isTrue,
          reason: '${box.heading}-এর উদাহরণে সংখ্যা নেই',
        );
      }
    }
  });
}

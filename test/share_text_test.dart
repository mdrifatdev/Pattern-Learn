import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/bodice.dart';
import 'package:patternlearn/core/share_text.dart';

void main() {
  group('buildDraftShareText', () {
    test('ইনপুট মাপ, ড্রাফটের সব পয়েন্ট ও "— PatternLearn" থাকে', () {
      const input = BodiceInput(
        chest: 38,
        waist: 30,
        hip: 40,
        backLength: 16,
        shoulder: 5,
        neck: 15,
      );
      final draft = calculateBodice(input);
      final text = buildDraftShareText(draft, input);

      // ইনপুট মাপ (ইঞ্চির সংখ্যা লাতিন অঙ্কে, যেমন 38")।
      expect(text, contains('38')); // বুক
      expect(text, contains('বুক'));
      expect(text, contains('কোমর'));
      expect(text, contains('নিতম্ব'));
      // ড্রাফটের পয়েন্টগুলো।
      expect(text, contains('অর্ধ-বুক'));
      expect(text, contains('আর্মহোলের গভীরতা'));
      expect(text, contains('পেছনের ফ্রেম'));
      expect(text, contains('সামনের ফ্রেম'));
      expect(text, contains('গলার প্রস্থ'));
      expect(text, contains('কোমরের চাপ'));
      // শেষে PatternLearn।
      expect(text.trimRight().endsWith('— PatternLearn'), isTrue);
    });
  });
}

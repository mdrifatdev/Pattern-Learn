import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/trouser.dart';

void main() {
  group('calculateTrouser', () {
    test('উদাহরণ: কোমর ৩২, নিতম্ব ৩৮, ইনসিম ৩০, আউটসিম ৪০', () {
      final draft = calculateTrouser(
        const TrouserInput(waist: 32, hip: 38, inseam: 30, outseam: 40),
      );
      expect(draft.frontHipWidth, 10.0);
      expect(draft.backHipWidth, 10.5);
      expect(draft.frontWaistWidth, 8.5);
      expect(draft.backWaistWidth, 9.0);
      expect(draft.frontRise, 10.5);
      expect(draft.backRise, 12.5);
      expect(draft.frontFork, closeTo(3.17, 0.01));
      expect(draft.backFork, closeTo(6.33, 0.01));
      expect(draft.frontKneeWidth, 4.75);
      expect(draft.backKneeWidth, 5.25);
      expect(draft.frontBottomWidth, 4.5);
      expect(draft.backBottomWidth, 5.0);
      expect(draft.kneeFromWaist, 25.5);
    });

    test('উদাহরণ ২: কোমর ৩০, নিতম্ব ৩৬, ইনসিম ২৮, আউটসিম ৩৮', () {
      final draft = calculateTrouser(
        const TrouserInput(waist: 30, hip: 36, inseam: 28, outseam: 38),
      );
      expect(draft.frontHipWidth, 9.5);
      expect(draft.backHipWidth, 10.0);
      expect(draft.frontWaistWidth, 8.0);
      expect(draft.backWaistWidth, 8.5);
      expect(draft.frontRise, 10.0);
      expect(draft.backRise, 12.0);
      expect(draft.frontFork, 3.0);
      expect(draft.backFork, 6.0);
      expect(draft.kneeFromWaist, 24.0);
    });

    test('শূন্য বা ঋণাত্মক মাপে ArgumentError', () {
      expect(
        () => calculateTrouser(
          const TrouserInput(waist: 0, hip: 38, inseam: 30, outseam: 40),
        ),
        throwsArgumentError,
      );
    });

    test('আউটসিম ইনসিমের চেয়ে ছোট হলে ArgumentError', () {
      expect(
        () => calculateTrouser(
          const TrouserInput(waist: 32, hip: 38, inseam: 40, outseam: 30),
        ),
        throwsArgumentError,
      );
    });
  });
}

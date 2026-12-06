import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/bodice.dart';

void main() {
  group('calculateBodice', () {
    test('উদাহরণ ১: বুক ৩৮, কোমর ৩০, নিতম্ব ৪০', () {
      final draft = calculateBodice(
        const BodiceInput(
          chest: 38,
          waist: 30,
          hip: 40,
          backLength: 16,
          shoulder: 5,
          neck: 15,
        ),
      );
      expect(draft.halfBust, 21.0);
      expect(draft.halfWaist, 16.0);
      expect(draft.halfHip, 22.0);
      expect(draft.armholeDepth, 11.5);
      expect(draft.backFrame, 10.0);
      expect(draft.frontFrame, 11.0);
      expect(draft.neckWidth, 2.5);
      expect(draft.backNeckDepth, 0.75);
      expect(draft.frontNeckDepth, 3.5);
      expect(draft.waistSuppression, 5.0);
      expect(draft.shoulderDropBack, 1.5);
      expect(draft.shoulderDropFront, 1.75);
    });

    test('উদাহরণ ২: বুক ৩৬, কোমর ২৮, নিতম্ব ৩৮', () {
      final draft = calculateBodice(
        const BodiceInput(
          chest: 36,
          waist: 28,
          hip: 38,
          backLength: 15.5,
          shoulder: 4.75,
          neck: 14.5,
        ),
      );
      expect(draft.halfBust, 20.0);
      expect(draft.halfWaist, 15.0);
      expect(draft.halfHip, 21.0);
      expect(draft.armholeDepth, 11.0);
      expect(draft.backFrame, 9.5);
      expect(draft.frontFrame, 10.5);
      expect(draft.neckWidth, closeTo(2.42, 0.01));
      expect(draft.frontNeckDepth, closeTo(3.42, 0.01));
      expect(draft.waistSuppression, 5.0);
    });

    test('শূন্য বা ঋণাত্মক মাপে ArgumentError', () {
      expect(
        () => calculateBodice(
          const BodiceInput(
            chest: 0,
            waist: 30,
            hip: 40,
            backLength: 16,
            shoulder: 5,
            neck: 15,
          ),
        ),
        throwsArgumentError,
      );
      expect(
        () => calculateBodice(
          const BodiceInput(
            chest: 38,
            waist: -1,
            hip: 40,
            backLength: 16,
            shoulder: 5,
            neck: 15,
          ),
        ),
        throwsArgumentError,
      );
    });
  });
}

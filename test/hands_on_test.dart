// হাতে-কলমে শেখা (v1.8.0) — core হিসাব আর অনুশীলন ডেটার টেস্ট।
//
// সংখ্যাগুলো হাতে যাচাই করা: বডিস বুক ৩৮/কোমর ৩০/গলা ১৫ →
// অর্ধ-বুক ২১, অর্ধ-কোমর ১৬, আর্মহোল গভীরতা ১১.৫, গলার প্রস্থ
// ২.৫, সামনের গলা ৩.৫; হাতা আর্মহোল ১৮/দৈর্ঘ্য ২৪ → ক্যাপ ৪.৫,
// প্রস্থ ১০, কাফ ৬; প্যান্ট কোমর ৩২/নিতম্ব ৩৮ → সামনের কোমর
// ৮.৫, নিতম্ব ১০, রাইজ ১০.৫, ফর্ক ৩.১৭, হাঁটু ৪.৭৫, তলা ৪.৫।

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/bodice.dart';
import 'package:patternlearn/core/hands_on.dart';
import 'package:patternlearn/data/hands_on.dart';

void main() {
  group('fmtInch', () {
    test('পূর্ণ সংখ্যায় দশমিক থাকে না: 21 → 21"', () {
      expect(fmtInch(21), '21"');
    });

    test('অর্ধেক মাপ: 11.5 → 11.5"', () {
      expect(fmtInch(11.5), '11.5"');
    });

    test('লম্বা দশমিক দুই ঘরে গোল হয়: 3.1667 → 3.17"', () {
      expect(fmtInch(3.1667), '3.17"');
    });
  });

  group('bodiceDraftExercise — বুক 38, কোমর 30, গলা 15', () {
    final exercise = bodiceDraftExercise();

    test('৯টি পয়েন্ট, ৯টি ধাপ, ফ্রেম 21×16', () {
      expect(exercise.points.length, 9);
      expect(exercise.steps.length, 9);
      expect(exercise.frameWidth, 21);
      expect(exercise.frameHeight, 16);
    });

    test('হাতে যাচাই করা পয়েন্টের স্থানাঙ্ক', () {
      final neckSide = exercise.pointById('neck_side');
      expect(neckSide.x, 2.5); // গলা 15 ÷ 6
      expect(neckSide.y, 0);

      final shoulderTip = exercise.pointById('shoulder_tip');
      expect(shoulderTip.x, 7.5); // 2.5 + কাঁধ 5
      expect(shoulderTip.y, 1.5); // কাঁধের ঢাল

      final bustSide = exercise.pointById('bust_side');
      expect(bustSide.x, 21); // 38 ÷ 2 + ইজ় 2
      expect(bustSide.y, 11.5); // 38 ÷ 4 + 2

      final waistSide = exercise.pointById('waist_side');
      expect(waistSide.x, 16); // 30 ÷ 2 + ইজ় 1
      expect(waistSide.y, 16); // পেছনের দৈর্ঘ্য

      final frontNeck = exercise.pointById('front_neck');
      expect(frontNeck.x, 0);
      expect(frontNeck.y, 3.5); // 15 ÷ 6 + 1
    });

    test('প্রতিটি ধাপের পয়েন্ট আছে, reveal সূচক বৈধ', () {
      final ids = exercise.points.map((p) => p.id).toSet();
      for (final step in exercise.steps) {
        expect(ids, contains(step.pointId), reason: step.pointId);
        for (final index in step.revealSegments) {
          expect(index, inInclusiveRange(0, exercise.segments.length - 1));
        }
      }
    });

    test('প্রতিটি রেখার দুই মাথার পয়েন্ট আছে', () {
      final ids = exercise.points.map((p) => p.id).toSet();
      for (final segment in exercise.segments) {
        expect(ids, contains(segment.fromId));
        expect(ids, contains(segment.toId));
      }
    });
  });

  group('sleeveDraftExercise — আর্মহোল 18, দৈর্ঘ্য 24', () {
    final exercise = sleeveDraftExercise();

    test('৫টি পয়েন্ট, ৫টি ধাপ, ফ্রেম 10×28.5', () {
      expect(exercise.points.length, 5);
      expect(exercise.steps.length, 5);
      expect(exercise.frameWidth, 10); // 18 ÷ 2 + 1
      expect(exercise.frameHeight, 28.5); // দৈর্ঘ্য 24 + ক্যাপ 4.5
    });

    test('হাতে যাচাই করা পয়েন্টের স্থানাঙ্ক', () {
      final capTop = exercise.pointById('cap_top');
      expect(capTop.x, 5); // প্রস্থের মাঝখান
      expect(capTop.y, 0);

      final bicepRight = exercise.pointById('bicep_right');
      expect(bicepRight.x, 10);
      expect(bicepRight.y, 4.5); // ক্যাপ = 18 ÷ 4

      final cuffLeft = exercise.pointById('cuff_left');
      expect(cuffLeft.x, 2); // (10 − কাফ 6) ÷ 2
      expect(cuffLeft.y, 28.5);

      final cuffRight = exercise.pointById('cuff_right');
      expect(cuffRight.x, 8); // 2 + কাফ 6
      expect(cuffRight.y, 28.5);
    });
  });

  group('trouserDraftExercise — কোমর 32, নিতম্ব 38, আউটসিম 40', () {
    final exercise = trouserDraftExercise();

    test('৯টি পয়েন্ট, ৯টি ধাপ, ফ্রেম 10×40', () {
      expect(exercise.points.length, 9);
      expect(exercise.steps.length, 9);
      expect(exercise.frameWidth, 10); // 38 ÷ 4 + 0.5
      expect(exercise.frameHeight, 40);
    });

    test('হাতে যাচাই করা পয়েন্টের স্থানাঙ্ক', () {
      final waistSide = exercise.pointById('waist_side');
      expect(waistSide.x, 8.5); // 32 ÷ 4 + 0.5
      expect(waistSide.y, 0);

      final hipSide = exercise.pointById('hip_side');
      expect(hipSide.x, 10);
      expect(hipSide.y, 10.5); // রাইজ = 38 ÷ 4 + 1

      final forkTip = exercise.pointById('fork_tip');
      expect(forkTip.x, closeTo(3.1667, 0.001)); // 38 ÷ 12
      expect(forkTip.y, 10.5);

      final kneeSide = exercise.pointById('knee_side');
      expect(kneeSide.x, 4.75); // 38 ÷ 8
      expect(kneeSide.y, 25.5); // রাইজ 10.5 + ইনসিম 30 ÷ 2

      final bottomSide = exercise.pointById('bottom_side');
      expect(bottomSide.x, 4.5); // 38 ÷ 8 − 0.25
      expect(bottomSide.y, 40);
    });
  });

  group('checkTap — সহনশীলতা 0.75"', () {
    const target = DraftPoint(id: 't', name: 'লক্ষ্য', x: 10, y: 10);

    test('ঠিক লক্ষ্যে ট্যাপ → correct', () {
      final check = checkTap(tapX: 10, tapY: 10, target: target);
      expect(check.verdict, TapVerdict.correct);
      expect(check.isCorrect, isTrue);
      expect(check.distance, 0);
    });

    test('0.5" দূরে ট্যাপ → তবু correct (সহনশীলতার মধ্যে)', () {
      final check = checkTap(tapX: 10.5, tapY: 10, target: target);
      expect(check.verdict, TapVerdict.correct);
    });

    test('2" বাঁয়ে → tooLeft, বার্তা "আরেকটু ডানে যাও"', () {
      final check = checkTap(tapX: 8, tapY: 10, target: target);
      expect(check.verdict, TapVerdict.tooLeft);
      expect(tapFeedbackBangla(check), 'আরেকটু ডানে যাও');
    });

    test('2" ডানে → tooRight', () {
      final check = checkTap(tapX: 12, tapY: 10, target: target);
      expect(check.verdict, TapVerdict.tooRight);
    });

    test('2" ওপরে → tooUp', () {
      final check = checkTap(tapX: 10, tapY: 8, target: target);
      expect(check.verdict, TapVerdict.tooUp);
    });

    test('2" নিচে → tooDown', () {
      final check = checkTap(tapX: 10, tapY: 12, target: target);
      expect(check.verdict, TapVerdict.tooDown);
    });

    test('কোণাকুণি ট্যাপে বড় অক্ষটাই জেতে', () {
      // ডানে 3", নিচে 1" → ডানদিকের ভুলটাই বড়।
      expect(
        checkTap(tapX: 13, tapY: 11, target: target).verdict,
        TapVerdict.tooRight,
      );
      // ডানে 1", নিচে 3" → নিচের ভুলটাই বড়।
      expect(
        checkTap(tapX: 11, tapY: 13, target: target).verdict,
        TapVerdict.tooDown,
      );
    });
  });

  group('mistakeExercises — ভুল ধরো', () {
    final exercises = mistakeExercises;

    test('কমপক্ষে ৮টি অনুশীলন, আইডি অনন্য', () {
      expect(exercises.length, greaterThanOrEqualTo(8));
      final ids = exercises.map((e) => e.id).toSet();
      expect(ids.length, exercises.length);
    });

    test('প্রতিটি রেখার দুই মাথার পয়েন্ট আছে', () {
      for (final exercise in exercises) {
        final ids = exercise.points.map((p) => p.id).toSet();
        for (final segment in exercise.segments) {
          expect(ids, contains(segment.fromId), reason: exercise.id);
          expect(ids, contains(segment.toId), reason: exercise.id);
        }
      }
    });

    test('ভুলের জায়গা ফ্রেমের ভেতরে, প্রশ্ন-ব্যাখ্যা খালি নয়', () {
      for (final exercise in exercises) {
        expect(
          exercise.errorX,
          inInclusiveRange(0, exercise.frameWidth),
          reason: exercise.id,
        );
        expect(
          exercise.errorY,
          inInclusiveRange(0, exercise.frameHeight),
          reason: exercise.id,
        );
        expect(exercise.question, isNotEmpty, reason: exercise.id);
        expect(exercise.explanation, isNotEmpty, reason: exercise.id);
      }
    });

    test('ভুলের জায়গায় ট্যাপ ঠিক, দূরের কোণায় ট্যাপ ভুল', () {
      for (final exercise in exercises) {
        expect(
          isMistakeTapCorrect(exercise, exercise.errorX, exercise.errorY),
          isTrue,
          reason: exercise.id,
        );
        // ফ্রেমের চার কোণার মধ্যে ভুলের জায়গা থেকে সবচেয়ে দূরেরটা।
        final corners = [
          (0.0, 0.0),
          (exercise.frameWidth, 0.0),
          (0.0, exercise.frameHeight),
          (exercise.frameWidth, exercise.frameHeight),
        ];
        var farthest = corners.first;
        var farthestDistance = -1.0;
        for (final corner in corners) {
          final dx = corner.$1 - exercise.errorX;
          final dy = corner.$2 - exercise.errorY;
          final distance = math.sqrt(dx * dx + dy * dy);
          if (distance > farthestDistance) {
            farthestDistance = distance;
            farthest = corner;
          }
        }
        expect(
          farthestDistance,
          greaterThan(exercise.errorRadius + 2),
          reason: '${exercise.id}: দূরের কোণা যথেষ্ট দূরে নয়',
        );
        expect(
          isMistakeTapCorrect(exercise, farthest.$1, farthest.$2),
          isFalse,
          reason: exercise.id,
        );
      }
    });
  });

  group('orderExercises — ধাপ সাজাও', () {
    test('৪টি সেট, আইডি অনন্য, প্রতিটিতে কমপক্ষে ৫টি ধাপ', () {
      expect(orderExercises.length, 4);
      final ids = orderExercises.map((e) => e.id).toSet();
      expect(ids.length, orderExercises.length);
      for (final exercise in orderExercises) {
        expect(
          exercise.steps.length,
          greaterThanOrEqualTo(5),
          reason: exercise.id,
        );
        expect(exercise.explanation, isNotEmpty, reason: exercise.id);
      }
    });

    test('shuffledStepOrder একটি permutation, কখনোই সঠিক ক্রম নয়', () {
      for (final exercise in orderExercises) {
        final identity = List<int>.generate(exercise.steps.length, (i) => i);
        for (var seed = 1; seed <= 20; seed++) {
          final shuffled = shuffledStepOrder(exercise, seed);
          expect(
            [...shuffled]..sort(),
            identity,
            reason: '${exercise.id} seed $seed',
          );
          expect(
            shuffled,
            isNot(equals(identity)),
            reason: '${exercise.id} seed $seed',
          );
        }
      }
    });

    test('একই seed-এ একই এলোমেলো ক্রম (deterministic)', () {
      for (final exercise in orderExercises) {
        expect(
          shuffledStepOrder(exercise, 7),
          shuffledStepOrder(exercise, 7),
          reason: exercise.id,
        );
      }
    });

    test('isOrderTapCorrect — পরের ধাপটাই একমাত্র ঠিক উত্তর', () {
      final exercise = orderExercises.first;
      expect(isOrderTapCorrect(exercise, 0, 0), isTrue);
      expect(isOrderTapCorrect(exercise, 0, 1), isFalse);
      expect(isOrderTapCorrect(exercise, 1, 1), isTrue);
      expect(isOrderTapCorrect(exercise, 1, 0), isFalse);
      // সব ধাপ বসানো হয়ে গেলে আর কোনো ট্যাপই ঠিক নয়।
      expect(
        isOrderTapCorrect(
          exercise,
          exercise.steps.length,
          exercise.steps.length,
        ),
        isFalse,
      );
    });
  });

  group('playgroundReadout — বুক 38, কোমর 30', () {
    final readout = playgroundReadout(handsOnBodiceInput);

    test('বডিসের সংখ্যা', () {
      expect(readout.draft.halfBust, 21); // 38 ÷ 2 + 2
      expect(readout.draft.armholeDepth, 11.5); // 38 ÷ 4 + 2
      expect(readout.draft.waistSuppression, 5); // 21 − 16
    });

    test('আর্মহোলের আনুমানিক হিসাব ও হাতা', () {
      // (38 ÷ 4 + 2) × 1.6 = 18.4
      expect(readout.armholeCircEstimate, closeTo(18.4, 0.001));
      expect(readout.sleeve.capHeight, closeTo(4.6, 0.001)); // 18.4 ÷ 4
      expect(readout.sleeve.sleeveWidth, closeTo(10.2, 0.001)); // 18.4÷2+1
      expect(readout.sleeve.cuffWidth, closeTo(6.2, 0.001)); // 10.2 − 4
    });
  });

  group('playgroundChangeNotes', () {
    BodiceInput variant({
      double chest = 38,
      double waist = 30,
      double hip = 40,
      double backLength = 16,
    }) {
      return BodiceInput(
        chest: chest,
        waist: waist,
        hip: hip,
        backLength: backLength,
        shoulder: 5,
        neck: 15,
      );
    }

    test('মাপ না বদলালে কোনো নোট নেই', () {
      expect(playgroundChangeNotes(variant(), variant()), isEmpty);
    });

    test('বুক 38 → 42: একটা নোট, অর্ধ-বুক 21" → 23"', () {
      final notes = playgroundChangeNotes(variant(), variant(chest: 42));
      expect(notes.length, 1);
      expect(notes.single, contains('21"'));
      expect(notes.single, contains('23"'));
    });

    test('কোমর 30 → 34: নোটে Suppression/চাপের কথা', () {
      final notes = playgroundChangeNotes(variant(), variant(waist: 34));
      expect(notes.length, 1);
      expect(
        notes.single.contains('Suppression') || notes.single.contains('চাপ'),
        isTrue,
      );
    });

    test('চারটি মাপই বদলালে চারটি নোট', () {
      final notes = playgroundChangeNotes(
        variant(),
        variant(chest: 42, waist: 34, hip: 44, backLength: 17),
      );
      expect(notes.length, 4);
    });
  });
}

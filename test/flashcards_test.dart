import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/flashcards.dart';
import 'package:patternlearn/data/glossary.dart';
import 'package:patternlearn/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ফ্ল্যাশকার্ড ডেক', () {
    test('সব শব্দের ডেক — ১৪৬টি কার্ড', () {
      final deck = buildFlashcardDeck();
      expect(deck.length, 146);
      expect(deck.length, glossaryEntries.length);
    });

    test('বিভাগ অনুযায়ী ছাঁকলে শুধু সেই বিভাগের কার্ড আসে', () {
      for (final category in glossaryCategories) {
        final deck = buildFlashcardDeck(category: category);
        expect(deck, isNotEmpty);
        expect(deck.every((c) => c.category == category), isTrue);
      }
      // সব বিভাগ মিলিয়ে মোট শব্দের সমান।
      final total = glossaryCategories
          .map((c) => buildFlashcardDeck(category: c).length)
          .fold<int>(0, (a, b) => a + b);
      expect(total, glossaryEntries.length);
    });

    test('এলোমেলো ডেকে একই seed-এ একই ক্রম, কার্ড হারায় না', () {
      final a = buildFlashcardDeck(shuffle: true, seed: 3);
      final b = buildFlashcardDeck(shuffle: true, seed: 3);
      expect(a.map(flashcardKey), b.map(flashcardKey));
      expect(a.map(flashcardKey).toSet().length, a.length);
    });

    test('কার্ডের পরিচয় অনন্য — কোনো দুটি কার্ডের কী এক নয়', () {
      final keys = glossaryEntries.map(flashcardKey).toList();
      expect(keys.toSet().length, keys.length);
    });

    test('জানা/অজানা গণনা', () {
      final deck = buildFlashcardDeck();
      final known = {flashcardKey(deck[0]), flashcardKey(deck[1])};
      expect(knownCount(deck, known), 2);
      expect(unknownCount(deck, known), deck.length - 2);
      expect(knownCount(deck, const {}), 0);
    });
  });

  group('অগ্রগতি সংরক্ষণ (ProgressStore)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('ফ্ল্যাশকার্ড জানি/জানি না সংরক্ষিত থাকে', () async {
      final store = ProgressStore();
      expect(await store.flashcardKnownKeys(), isEmpty);
      await store.setFlashcardKnown('হুড|Hood', true);
      await store.setFlashcardKnown('জিন্স|Jeans', true);
      expect(await store.flashcardKnownKeys(), {'হুড|Hood', 'জিন্স|Jeans'});
      await store.setFlashcardKnown('হুড|Hood', false);
      expect(await store.flashcardKnownKeys(), {'জিন্স|Jeans'});
    });

    test('ড্রিলের সেরা স্কোর আর ধারাবাহিকতা শুধু বাড়লেই আপডেট হয়', () async {
      final store = ProgressStore();
      expect(await store.drillBestScore('measurement'), 0);
      await store.saveDrillResult('measurement', 7, 4);
      expect(await store.drillBestScore('measurement'), 7);
      expect(await store.drillBestStreak('measurement'), 4);
      // খারাপ ফল সেরাটা মুছবে না।
      await store.saveDrillResult('measurement', 5, 2);
      expect(await store.drillBestScore('measurement'), 7);
      expect(await store.drillBestStreak('measurement'), 4);
      // ভালো ফল আপডেট হবে।
      await store.saveDrillResult('measurement', 9, 6);
      expect(await store.drillBestScore('measurement'), 9);
      expect(await store.drillBestStreak('measurement'), 6);
    });
  });
}

library;

/// ফ্ল্যাশকার্ড রিভিশন (Flashcard Revision) — v1.7.0।
///
/// শব্দকোষের সব শব্দ (১৪৬টি) ফ্ল্যাশকার্ড হিসেবে: কার্ডে প্রথমে
/// শব্দটা দেখায়, ট্যাপ করলে উল্টে অর্থ দেখায়। "জানি" / "জানি না"
/// চিহ্ন দেওয়া যায়, বিভাগ অনুযায়ী ছাঁকা যায়, এলোমেলো (Shuffle)
/// করা যায়। শব্দের তালিকা নতুন করে বানানো হয়নি — lib/data/
/// glossary.dart-এর একই তালিকা ব্যবহার হয়।

import 'dart:math';

import '../data/glossary.dart';

/// একটি ফ্ল্যাশকার্ড — শব্দকোষের একটি শব্দই।
typedef Flashcard = GlossaryEntry;

/// ফ্ল্যাশকার্ডের ডেক তৈরি করে।
///
/// [category] দিলে শুধু সেই বিভাগের শব্দ আসে; না দিলে সব শব্দ।
/// [shuffle] সত্য হলে কার্ডগুলো এলোমেলো ক্রমে আসে — [seed] দিলে
/// একই seed-এ একই ক্রম (টেস্টের জন্য)।
List<Flashcard> buildFlashcardDeck({
  String? category,
  bool shuffle = false,
  int? seed,
}) {
  final deck = [
    for (final entry in glossaryEntries)
      if (category == null || entry.category == category) entry,
  ];
  if (shuffle) {
    deck.shuffle(Random(seed));
  }
  return deck;
}

/// কার্ডের পরিচয় — বাংলা + ইংরেজি নাম। অগ্রগতি সংরক্ষণে এটাই কী,
/// যাতে একই বাংলা নামের দুটি শব্দ গুলিয়ে না যায়।
String flashcardKey(Flashcard card) => '${card.bn}|${card.en}';

/// ডেকে কয়টি কার্ড "জানি" চিহ্নিত — [knownKeys] হলো জানা
/// কার্ডগুলোর [flashcardKey]-এর সেট।
int knownCount(List<Flashcard> deck, Set<String> knownKeys) {
  return deck.where((card) => knownKeys.contains(flashcardKey(card))).length;
}

/// ডেকে কয়টি কার্ড এখনো "জানি না" / চিহ্ন দেওয়া হয়নি।
int unknownCount(List<Flashcard> deck, Set<String> knownKeys) {
  return deck.length - knownCount(deck, knownKeys);
}

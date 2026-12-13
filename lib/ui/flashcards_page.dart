import 'package:flutter/material.dart';

import '../core/flashcards.dart';
import '../data/glossary.dart';
import '../services/progress_store.dart';
import '../theme.dart';

/// ফ্ল্যাশকার্ড রিভিশন (Flashcard Revision) — v1.7.0।
///
/// শব্দকোষের সব শব্দ কার্ড হিসেবে: প্রথমে শব্দ, ট্যাপ করলে অর্থ।
/// "জানি" / "জানি না" চিহ্ন দেওয়া যায় — অগ্রগতি সংরক্ষিত থাকে।
/// বিভাগ অনুযায়ী ছাঁকা আর এলোমেলো (Shuffle) করা যায়।
class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key});

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  final ProgressStore _store = ProgressStore();
  String _category = 'সব';
  bool _shuffle = false;
  List<Flashcard> _deck = buildFlashcardDeck();
  Set<String> _knownKeys = {};
  int _index = 0;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _loadKnown();
  }

  Future<void> _loadKnown() async {
    final known = await _store.flashcardKnownKeys();
    if (!mounted) return;
    setState(() => _knownKeys = known);
  }

  void _rebuildDeck() {
    setState(() {
      _deck = buildFlashcardDeck(
        category: _category == 'সব' ? null : _category,
        shuffle: _shuffle,
      );
      _index = 0;
      _flipped = false;
    });
  }

  Future<void> _mark(bool known) async {
    if (_deck.isEmpty) return;
    final card = _deck[_index];
    await _store.setFlashcardKnown(flashcardKey(card), known);
    if (!mounted) return;
    setState(() {
      if (known) {
        _knownKeys = {..._knownKeys, flashcardKey(card)};
      } else {
        _knownKeys = {..._knownKeys}..remove(flashcardKey(card));
      }
      if (_index + 1 < _deck.length) {
        _index++;
      }
      _flipped = false;
    });
  }

  void _move(int delta) {
    setState(() {
      _index = (_index + delta).clamp(0, _deck.length - 1);
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final known = knownCount(_deck, _knownKeys);
    return Scaffold(
      appBar: AppBar(title: const Text('ফ্ল্যাশকার্ড (Flashcards)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'শব্দটা দেখে আগে নিজে মানে মনে করুন, তারপর কার্ডে ট্যাপ '
            'করে অর্থ দেখুন। জানলে "জানি", না জানলে "জানি না" — '
            'অগ্রগতি সংরক্ষিত থাকে।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in ['সব', ...glossaryCategories])
                ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) {
                    _category = category;
                    _rebuildDeck();
                  },
                ),
              FilterChip(
                label: const Text('এলোমেলো (Shuffle)'),
                selected: _shuffle,
                onSelected: (value) {
                  _shuffle = value;
                  _rebuildDeck();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'জানা শব্দ: $known/${_deck.length}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _deck.isEmpty ? 0 : known / _deck.length,
            minHeight: 8,
            backgroundColor: Theme.of(context).dividerColor,
          ),
          const SizedBox(height: 16),
          if (_deck.isEmpty)
            const Text('এই বিভাগে কোনো শব্দ নেই।')
          else ...[
            _buildCard(_deck[_index]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _index > 0 ? () => _move(-1) : null,
                  icon: const Icon(Icons.arrow_back_outlined),
                  tooltip: 'আগের কার্ড',
                ),
                Text('কার্ড ${_index + 1}/${_deck.length}'),
                IconButton(
                  onPressed: _index + 1 < _deck.length ? () => _move(1) : null,
                  icon: const Icon(Icons.arrow_forward_outlined),
                  tooltip: 'পরের কার্ড',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => _mark(false),
                    child: const Text('জানি না'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _mark(true),
                    child: const Text('জানি'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCard(Flashcard card) {
    final isKnown = _knownKeys.contains(flashcardKey(card));
    return Card(
      child: InkWell(
        onTap: () => setState(() => _flipped = !_flipped),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                card.category,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.cobalt,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${card.bn} (${card.en})',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (_flipped) ...[
                Text(
                  card.meaning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.6),
                ),
                const SizedBox(height: 8),
                Text(
                  'ব্যবহার: ${card.usedIn}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ] else
                const Text(
                  'অর্থ দেখতে কার্ডে ট্যাপ করুন',
                  style: TextStyle(fontSize: 14),
                ),
              if (isKnown) ...[
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 18),
                    SizedBox(width: 6),
                    Text('জানা শব্দ'),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

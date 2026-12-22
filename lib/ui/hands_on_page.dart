import 'package:flutter/material.dart';

import '../data/hands_on.dart';
import '../services/progress_store.dart';
import 'draw_yourself_page.dart';
import 'mistake_page.dart';
import 'order_page.dart';
import 'playground_page.dart';
import 'watch_draft_page.dart';

/// হাতে-কলমে শেখো (Hands-On) — v1.8.0-এর হাব পেজ।
///
/// পড়ে আর MCQ দিয়ে প্যাটার্ন শেখা যায় না — নিজে করে শিখতে
/// হয়। পাঁচটা মোড: নিজে আঁকো, দেখে শেখো, ভুল ধরো, ধাপ
/// সাজাও, মাপ বদলে দেখো।
class HandsOnPage extends StatefulWidget {
  const HandsOnPage({super.key});

  @override
  State<HandsOnPage> createState() => _HandsOnPageState();
}

class _HandsOnPageState extends State<HandsOnPage> {
  final ProgressStore _store = ProgressStore();
  int _drawBodiceBest = 0;
  int _mistakeBest = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final drawBodice = await _store.handsOnBestScore('draw_bodice');
    final mistake = await _store.handsOnBestScore('mistake');
    if (!mounted) return;
    setState(() {
      _drawBodiceBest = drawBodice;
      _mistakeBest = mistake;
    });
  }

  void _open(Widget page) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page))
        .then((_) => _loadBest());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('হাতে-কলমে শেখো')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'পড়ে প্যাটার্ন শেখা যায় না — নিজে করে শিখতে হয়। '
                'নিচের পাঁচটা মোডে হাতে-কলমে অনুশীলন করো।',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _modeCard(
            icon: Icons.draw_outlined,
            title: 'নিজে আঁকো (Draw Yourself)',
            subtitle:
                'গ্রিডে ট্যাপ করে নিজে পয়েন্ট বসিয়ে বডিস, হাতা, প্যান্ট আঁকো।',
            bestText: _drawBodiceBest > 0
                ? 'বডিস সেরা: $_drawBodiceBest/9'
                : null,
            onTap: () => _open(const DrawYourselfPage()),
          ),
          _modeCard(
            icon: Icons.play_circle_outline,
            title: 'দেখে শেখো (Watch & Learn)',
            subtitle:
                'ধাপে ধাপে আঁকা হতে দেখো — প্রতিটা রেখা কেন টানা হয় শোনো।',
            onTap: () => _open(const WatchDraftPage()),
          ),
          _modeCard(
            icon: Icons.search,
            title: 'ভুল ধরো (Spot the Mistake)',
            subtitle: 'প্যাটার্নের ছবিতে লুকানো ভুলটা ট্যাপ করে ধরো।',
            bestText: _mistakeBest > 0
                ? 'সেরা: $_mistakeBest/${mistakeExercises.length}'
                : null,
            onTap: () => _open(const MistakePage()),
          ),
          _modeCard(
            icon: Icons.format_list_numbered,
            title: 'ধাপ সাজাও (Order the Steps)',
            subtitle: 'এলোমেলো ধাপগুলো সঠিক ক্রমে সাজাও।',
            onTap: () => _open(const OrderPage()),
          ),
          _modeCard(
            icon: Icons.tune,
            title: 'মাপ বদলে দেখো (Measurement Playground)',
            subtitle: 'স্লাইডারে মাপ বদলাও, প্যাটার্নটা চোখের সামনে বদলে যাবে।',
            onTap: () => _open(const PlaygroundPage()),
          ),
        ],
      ),
    );
  }

  Widget _modeCard({
    required IconData icon,
    required String title,
    required String subtitle,
    String? bestText,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle),
                      if (bestText != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          bestText,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

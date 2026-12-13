import 'package:flutter/material.dart';

import '../core/drills.dart';
import '../services/progress_store.dart';
import '../theme.dart';

/// প্র্যাকটিস ড্রিল (Practice Drills) — v1.7.0।
///
/// হাতে-কলমে হিসাবের অনুশীলন: মাপ, গ্রেডিং আর মার্কার
/// এফিশিয়েন্সি। উত্তর দিলেই সঙ্গে সঙ্গে ঠিক/ভুল আর ধাপে ধাপে
/// ব্যাখ্যা — ইন্টারভিউতে এই হিসাবগুলোই জিজ্ঞেস করা হয়।
class DrillsPage extends StatefulWidget {
  const DrillsPage({super.key});

  @override
  State<DrillsPage> createState() => _DrillsPageState();
}

class _DrillsPageState extends State<DrillsPage> {
  final ProgressStore _store = ProgressStore();
  final Map<DrillCategory, (int, int)> _best = {};

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    for (final category in DrillCategory.values) {
      final score = await _store.drillBestScore(category.name);
      final streak = await _store.drillBestStreak(category.name);
      _best[category] = (score, streak);
    }
    if (!mounted) return;
    setState(() {});
  }

  String _subtitle(DrillCategory category) => switch (category) {
    DrillCategory.measurement =>
      'অর্ধ-বুক, অর্ধ-কোমর, আর্মহোল গভীরতা, গলার প্রস্থ — লেভেল ৩-এর হিসাব।',
    DrillCategory.grading =>
      'সাইজ অনুযায়ী মাপ আর CAD পয়েন্ট — লেভেল ৮/১১-এর হিসাব।',
    DrillCategory.marker =>
      'এফিশিয়েন্সি %, অপচয় %, কাপড় বাঁচানো — লেভেল ৮/১১-এর হিসাব।',
  };

  IconData _icon(DrillCategory category) => switch (category) {
    DrillCategory.measurement => Icons.straighten_outlined,
    DrillCategory.grading => Icons.trending_up_outlined,
    DrillCategory.marker => Icons.grid_view_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('প্র্যাকটিস ড্রিল (Practice Drills)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'পড়া হয়েছে — এবার হিসাবের অনুশীলন। প্রতিটি ড্রিলে ১০টি '
            'প্রশ্ন; উত্তর দিলেই সঙ্গে সঙ্গে ঠিক/ভুল আর ধাপে ধাপে '
            'ব্যাখ্যা দেখবেন। প্রতিবার নতুন সংখ্যা আসে, তাই মুখস্থ '
            'করে লাভ নেই — হিসাবটা শিখতে হবে।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          for (final category in DrillCategory.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                DrillSessionPage(category: category),
                          ),
                        )
                        .then((_) => _loadBest());
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(_icon(category)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                drillCategoryName(category),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(_subtitle(category)),
                              const SizedBox(height: 4),
                              Text(
                                'সেরা স্কোর: ${_best[category]?.$1 ?? 0}/10 · '
                                'সেরা ধারাবাহিক সঠিক: ${_best[category]?.$2 ?? 0}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// একটি ড্রিল সেশন — ১০টি প্রশ্ন, সঙ্গে সঙ্গে ফল আর ব্যাখ্যা।
class DrillSessionPage extends StatefulWidget {
  final DrillCategory category;

  const DrillSessionPage({super.key, required this.category});

  @override
  State<DrillSessionPage> createState() => _DrillSessionPageState();
}

class _DrillSessionPageState extends State<DrillSessionPage> {
  final ProgressStore _store = ProgressStore();
  late List<DrillQuestion> _questions;
  int _index = 0;
  int _selected = -1;
  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _questions = generateDrills(widget.category);
  }

  void _select(int optionIndex) {
    if (_selected != -1) return;
    final correct = _questions[_index].correctIndex == optionIndex;
    setState(() {
      _selected = optionIndex;
      if (correct) {
        _score++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });
  }

  Future<void> _next() async {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selected = -1;
      });
    } else {
      await _store.saveDrillResult(widget.category.name, _score, _bestStreak);
      if (!mounted) return;
      setState(() => _finished = true);
    }
  }

  void _retry() {
    setState(() {
      _questions = generateDrills(widget.category);
      _index = 0;
      _selected = -1;
      _score = 0;
      _streak = 0;
      _bestStreak = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ড্রিল — ${drillCategoryName(widget.category)}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [_finished ? _buildResult() : _buildQuestion()],
      ),
    );
  }

  Widget _buildQuestion() {
    final question = _questions[_index];
    final answered = _selected != -1;
    final wasCorrect = answered && _selected == question.correctIndex;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'প্রশ্ন ${_index + 1}/${_questions.length} · '
              'স্কোর $_score · ধারাবাহিক সঠিক $_streak',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.cobalt,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              question.question,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...List.generate(question.options.length, (i) {
              final isCorrect = i == question.correctIndex;
              final isSelected = i == _selected;
              Color? tileColor;
              if (answered && isCorrect) {
                tileColor = Colors.green.withValues(alpha: 0.15);
              } else if (answered && isSelected) {
                tileColor = Colors.red.withValues(alpha: 0.15);
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  tileColor: tileColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                  title: Text(question.options[i]),
                  trailing: answered && isCorrect
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : answered && isSelected
                      ? const Icon(Icons.cancel, color: Colors.red)
                      : null,
                  onTap: answered ? null : () => _select(i),
                ),
              );
            }),
            if (answered) ...[
              const SizedBox(height: 8),
              Text(
                wasCorrect
                    ? 'ঠিক হয়েছে! 🎉'
                    : 'ভুল হয়েছে — ব্যাখ্যাটা দেখুন।',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: wasCorrect ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                question.explanation,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _next,
                child: Text(
                  _index + 1 < _questions.length ? 'পরের প্রশ্ন' : 'ফল দেখুন',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ড্রিল শেষ!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'স্কোর: $_score/${_questions.length}\n'
              'সেরা ধারাবাহিক সঠিক: $_bestStreak',
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              _score >= 8
                  ? 'খুব ভালো — এই হিসাবটা আপনার হাতে এসে গেছে।'
                  : _score >= 5
                  ? 'ভালো হচ্ছে — আরেকবার অনুশীলন করলেই পাকা হবে।'
                  : 'সমস্যা নেই — ব্যাখ্যাগুলো আবার পড়ে আরেকবার চেষ্টা করুন। '
                        'ভুল থেকেই শেখা হয়।',
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _retry,
              child: const Text('আবার অনুশীলন করুন'),
            ),
          ],
        ),
      ),
    );
  }
}

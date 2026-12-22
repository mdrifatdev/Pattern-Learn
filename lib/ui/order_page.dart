import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/hands_on.dart';
import '../data/hands_on.dart';
import '../services/progress_store.dart';
import '../theme.dart';

/// ধাপ সাজাও (Order the Steps) — v1.8.0 হাতে-কলমে মোড।
///
/// এলোমেলো ধাপগুলো সঠিক ক্রমে ট্যাপ করে সাজাতে হয়। ড্রাফট,
/// সেলাই, CAD ওয়ার্কফ্লো, স্যাম্পল অনুমোদন — ক্রম জানাটাই
/// কাজের অর্ধেক; ক্রম উল্টালে পুরো কাজটাই আবার করতে হয়।
class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final ProgressStore _store = ProgressStore();
  late final List<OrderExercise> _exercises;
  final Map<String, int> _best = {};

  @override
  void initState() {
    super.initState();
    _exercises = orderExercises;
    _loadBest();
  }

  Future<void> _loadBest() async {
    for (final exercise in _exercises) {
      _best[exercise.id] = await _store.handsOnBestScore(
        'order_${exercise.id}',
      );
    }
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ধাপ সাজাও')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'কোন কাজের ধাপ সাজাবে বেছে নাও। ধাপগুলো এলোমেলো '
            'থাকবে — সঠিক ক্রমে একটা একটা করে ট্যাপ করো।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          for (final exercise in _exercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                _OrderSessionPage(exercise: exercise),
                          ),
                        )
                        .then((_) => _loadBest());
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.format_list_numbered),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exercise.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(exercise.subtitle),
                              const SizedBox(height: 4),
                              Text(
                                'সেরা: ${_best[exercise.id] ?? 0}/'
                                '${exercise.steps.length}',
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

/// একটি ধাপ-সাজানোর সেশন।
class _OrderSessionPage extends StatefulWidget {
  final OrderExercise exercise;

  const _OrderSessionPage({required this.exercise});

  @override
  State<_OrderSessionPage> createState() => _OrderSessionPageState();
}

class _OrderSessionPageState extends State<_OrderSessionPage> {
  final ProgressStore _store = ProgressStore();
  late List<int> _displayOrder;
  int _placedCount = 0;
  int _mistakes = 0;
  String? _feedback;
  bool _finished = false;

  OrderExercise get _exercise => widget.exercise;

  @override
  void initState() {
    super.initState();
    _shuffle();
  }

  void _shuffle() {
    _displayOrder = shuffledStepOrder(
      _exercise,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> _tapStep(int stepIndex) async {
    if (_finished) return;
    if (isOrderTapCorrect(_exercise, _placedCount, stepIndex)) {
      setState(() {
        _placedCount++;
        _feedback = _placedCount < _exercise.steps.length
            ? 'ঠিক! পরের ধাপটা কোনটা?'
            : null;
      });
      if (_placedCount >= _exercise.steps.length) {
        final score = math.max(0, _exercise.steps.length - _mistakes);
        await _store.saveHandsOnScore('order_${_exercise.id}', score);
        if (!mounted) return;
        setState(() => _finished = true);
      }
    } else {
      setState(() {
        _mistakes++;
        _feedback = 'না, এটা এখন না — আরেকবার ভাবো।';
      });
    }
  }

  void _reset() {
    setState(() {
      _shuffle();
      _placedCount = 0;
      _mistakes = 0;
      _feedback = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_exercise.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [_finished ? _buildResult() : _buildSession()],
      ),
    );
  }

  Widget _buildSession() {
    final remaining = _displayOrder
        .where((stepIndex) => stepIndex >= _placedCount)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ধাপগুলো সঠিক ক্রমে ট্যাপ করো — প্রথম ধাপটা কোনটা?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'বসানো হয়েছে: $_placedCount/${_exercise.steps.length} · '
          'ভুল ট্যাপ: $_mistakes',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.cobalt,
          ),
        ),
        if (_placedCount > 0) ...[
          const SizedBox(height: 16),
          for (var i = 0; i < _placedCount; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                tileColor: Colors.green.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.green.shade700,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(_exercise.steps[i]),
                trailing: const Icon(Icons.check_circle, color: Colors.green),
              ),
            ),
        ],
        const SizedBox(height: 16),
        const Text(
          'বাকি ধাপগুলো:',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final stepIndex in remaining)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: InkWell(
                onTap: () => _tapStep(stepIndex),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.touch_app_outlined),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_exercise.steps[stepIndex])),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_feedback != null) ...[
          const SizedBox(height: 8),
          Text(
            _feedback!,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _feedback!.startsWith('ঠিক')
                  ? Colors.green.shade700
                  : Colors.red.shade700,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResult() {
    final score = math.max(0, _exercise.steps.length - _mistakes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _exercise.steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              tileColor: Colors.green.withValues(alpha: 0.15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: Colors.green.shade700,
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(_exercise.steps[i]),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
          ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'সব ধাপ সাজানো শেষ!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'স্কোর: $score/${_exercise.steps.length} '
                  '(ভুল ট্যাপ: $_mistakes)',
                  style: const TextStyle(fontSize: 16, height: 1.6),
                ),
                const SizedBox(height: 8),
                Text(
                  _exercise.explanation,
                  style: const TextStyle(fontSize: 15, height: 1.6),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    FilledButton(
                      onPressed: _reset,
                      child: const Text('আবার করো'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('অন্য সেট'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

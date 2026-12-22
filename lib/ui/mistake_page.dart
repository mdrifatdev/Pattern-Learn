import 'package:flutter/material.dart';

import '../core/hands_on.dart';
import '../data/hands_on.dart';
import '../services/progress_store.dart';
import '../theme.dart';
import 'hands_on_canvas.dart';

/// ভুল ধরো (Spot the Mistake) — v1.8.0 হাতে-কলমে মোড।
///
/// প্রতিটা ছবিতে একটাই ভুল লুকানো আছে — ট্যাপ করে ধরতে হবে।
/// ফ্যাক্টরিতে স্যাম্পল চেক করার সময় ঠিক এই চোখটাই লাগে:
/// গলা উল্টো, নচ ভুল জায়গায়, গ্রেইনলাইন বাঁকা — দেখেই ধরা।
class MistakePage extends StatefulWidget {
  const MistakePage({super.key});

  @override
  State<MistakePage> createState() => _MistakePageState();
}

class _MistakePageState extends State<MistakePage> {
  final ProgressStore _store = ProgressStore();
  late final List<MistakeExercise> _exercises;

  int _index = 0;
  int _triesThis = 0;
  int _firstTryCorrect = 0;
  bool _solved = false;
  bool _showErrorZone = false;
  bool _finished = false;
  String? _feedback;
  Offset? _lastWrongTap;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _exercises = mistakeExercises;
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await _store.handsOnBestScore('mistake');
    if (!mounted) return;
    setState(() => _best = best);
  }

  MistakeExercise get _exercise => _exercises[_index];

  void _onTap(double xInch, double yInch) {
    if (_solved || _finished) return;
    if (isMistakeTapCorrect(_exercise, xInch, yInch)) {
      setState(() {
        if (_triesThis == 0) _firstTryCorrect++;
        _solved = true;
        _lastWrongTap = null;
        _feedback = 'ঠিক ধরেছো! ${_exercise.explanation}';
      });
    } else {
      setState(() {
        _triesThis++;
        _lastWrongTap = Offset(xInch, yInch);
        if (_triesThis >= 3) {
          _showErrorZone = true;
          _feedback =
              'ওখানে না — আরেকবার ভালো করে দেখো। '
              'লাল বৃত্তের ভেতরে ভুলটা আছে — ওখানে ট্যাপ করো।';
        } else {
          _feedback = 'ওখানে না — আরেকবার ভালো করে দেখো।';
        }
      });
    }
  }

  Future<void> _next() async {
    if (_index + 1 < _exercises.length) {
      setState(() {
        _index++;
        _triesThis = 0;
        _solved = false;
        _showErrorZone = false;
        _feedback = null;
        _lastWrongTap = null;
      });
    } else {
      await _store.saveHandsOnScore('mistake', _firstTryCorrect);
      if (!mounted) return;
      setState(() => _finished = true);
      _loadBest();
    }
  }

  void _reset() {
    setState(() {
      _index = 0;
      _triesThis = 0;
      _firstTryCorrect = 0;
      _solved = false;
      _showErrorZone = false;
      _finished = false;
      _feedback = null;
      _lastWrongTap = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ভুল ধরো')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [_finished ? _buildResult() : _buildExercise()],
      ),
    );
  }

  Widget _buildExercise() {
    final exercise = _exercise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ভুল ${_index + 1}/${_exercises.length} · '
          'সেরা: $_best/${_exercises.length}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.cobalt,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          exercise.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          exercise.question,
          style: const TextStyle(fontSize: 16, height: 1.6),
        ),
        const SizedBox(height: 12),
        HandsOnCanvas(
          frameWidth: exercise.frameWidth,
          frameHeight: exercise.frameHeight,
          points: exercise.points,
          allPoints: exercise.points,
          segments: exercise.segments,
          labels: exercise.labels,
          errorZoneCenterInch: (_showErrorZone || _solved)
              ? Offset(exercise.errorX, exercise.errorY)
              : null,
          errorZoneRadiusInch: exercise.errorRadius,
          lastWrongTapInch: _lastWrongTap,
          onTapInch: _onTap,
        ),
        if (_feedback != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _feedback!,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  fontWeight: _solved ? FontWeight.w600 : FontWeight.normal,
                  color: _solved ? Colors.green.shade700 : null,
                ),
              ),
            ),
          ),
        ],
        if (_solved) ...[
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _next,
            child: Text(
              _index + 1 < _exercises.length ? 'পরের ভুল' : 'ফল দেখুন',
            ),
          ),
        ],
      ],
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
              'সব ভুল ধরা শেষ!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'প্রথম চেষ্টায় ঠিক: $_firstTryCorrect/${_exercises.length}\n'
              'সেরা: $_best/${_exercises.length}',
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              _firstTryCorrect >= _exercises.length - 1
                  ? 'দারুণ চোখ — স্যাম্পল চেক করার মতো চোখ তৈরি হচ্ছে।'
                  : _firstTryCorrect >= _exercises.length ~/ 2
                  ? 'ভালো হচ্ছে — আরেকবার করলে ভুলগুলো চোখে পড়তে শুরু করবে।'
                  : 'সমস্যা নেই — ব্যাখ্যাগুলো মনে রেখে আবার করো। '
                        'ভুল ধরার চোখ অনুশীলনেই তৈরি হয়।',
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton(onPressed: _reset, child: const Text('আবার করো')),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('ফিরে যাও'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

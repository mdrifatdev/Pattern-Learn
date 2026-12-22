import 'dart:async';

import 'package:flutter/material.dart';

import '../core/hands_on.dart';
import 'hands_on_canvas.dart';

/// দেখে শেখো (Watch It Drawn) — v1.8.0 হাতে-কলমে মোড।
///
/// ড্রাফটটা ধাপে ধাপে চোখের সামনে আঁকা হয় — প্রতিটা ধাপে কোন
/// পয়েন্ট বসে, কোন রেখা আসে আর কেন, সেটা দেখে শেখা যায়।
/// দেখা শেষ হলে নিজে আঁকোতে গিয়ে নিজে চেষ্টা করার পালা।
class WatchDraftPage extends StatelessWidget {
  const WatchDraftPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('দেখে শেখো (Watch It Drawn)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'আগে চোখে দেখো ড্রাফটটা কীভাবে গড়ে ওঠে — একটা একটা '
            'করে পয়েন্ট আর রেখা আসবে, সঙ্গে কেন সেটা ওখানে বসে। '
            'একটা পোশাক বেছে নাও।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          for (final exercise in draftExercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _WatchSessionPage(exercise: exercise),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.play_circle_outline),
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

/// একটি পোশাকের ড্রাফট ধাপে ধাপে দেখার সেশন।
class _WatchSessionPage extends StatefulWidget {
  final DraftExercise exercise;

  const _WatchSessionPage({required this.exercise});

  @override
  State<_WatchSessionPage> createState() => _WatchSessionPageState();
}

class _WatchSessionPageState extends State<_WatchSessionPage> {
  /// কতগুলো ধাপ দেখানো হয়েছে (০ = কিছুই না, steps.length = শেষ)।
  int _stepIndex = 0;
  bool _playing = false;
  Timer? _timer;

  DraftExercise get _exercise => widget.exercise;
  bool get _atEnd => _stepIndex >= _exercise.steps.length;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
      if (!mounted) return;
      setState(() {
        if (_stepIndex < _exercise.steps.length) _stepIndex++;
        if (_atEnd) {
          _playing = false;
          _timer?.cancel();
        }
      });
    });
  }

  void _togglePlay() {
    setState(() {
      if (_playing) {
        _playing = false;
        _timer?.cancel();
      } else {
        if (_atEnd) _stepIndex = 0;
        _playing = true;
        _startTimer();
      }
    });
  }

  void _pause() {
    _playing = false;
    _timer?.cancel();
  }

  void _prev() {
    setState(() {
      _pause();
      if (_stepIndex > 0) _stepIndex--;
    });
  }

  void _next() {
    setState(() {
      _pause();
      if (!_atEnd) _stepIndex++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercise = _exercise;
    final shownSteps = exercise.steps.take(_stepIndex).toList();

    // দেখানো রেখাগুলো ধাপের ক্রমে, ডুপ্লিকেট ছাড়া।
    final shownSegmentIndexes = <int>[];
    for (final step in shownSteps) {
      for (final i in step.revealSegments) {
        if (!shownSegmentIndexes.contains(i)) shownSegmentIndexes.add(i);
      }
    }
    final segments = [
      for (final i in shownSegmentIndexes) exercise.segments[i],
    ];

    // বর্তমান ধাপে শেষে আসা রেখাটা হাইলাইট — পাঠানো তালিকার সূচক।
    int? highlightSegmentIndex;
    String? highlightPointId;
    if (_stepIndex > 0) {
      final current = exercise.steps[_stepIndex - 1];
      highlightPointId = current.pointId;
      if (current.revealSegments.isNotEmpty) {
        highlightSegmentIndex = shownSegmentIndexes.indexOf(
          current.revealSegments.last,
        );
      }
    }

    final canvasHeight = exercise.frameHeight / exercise.frameWidth > 2
        ? 560.0
        : 400.0;

    return Scaffold(
      appBar: AppBar(title: Text(exercise.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_stepIndex == 0)
                    const Text(
                      'চালু করো বোতামে ট্যাপ করো — ধাপে ধাপে আঁকা দেখবে।',
                      style: TextStyle(fontSize: 15, height: 1.6),
                    )
                  else ...[
                    Text(
                      'ধাপ $_stepIndex/${exercise.steps.length} — '
                      '${exercise.pointById(exercise.steps[_stepIndex - 1].pointId).name}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      exercise.steps[_stepIndex - 1].instruction,
                      style: const TextStyle(fontSize: 15, height: 1.6),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'কেন: ${exercise.steps[_stepIndex - 1].why}',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                    if (_atEnd) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'শেষ! এবার নিজে আঁকোতে গিয়ে নিজে চেষ্টা করো।',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: _stepIndex / exercise.steps.length,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          HandsOnCanvas(
            frameWidth: exercise.frameWidth,
            frameHeight: exercise.frameHeight,
            points: [
              for (final step in shownSteps) exercise.pointById(step.pointId),
            ],
            allPoints: exercise.points,
            segments: segments,
            labels: exercise.labels,
            highlightPointId: highlightPointId,
            highlightSegmentIndex: highlightSegmentIndex,
            height: canvasHeight,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _stepIndex == 0 ? null : _prev,
                  icon: const Icon(Icons.skip_previous),
                  label: const Text('আগের ধাপ'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _togglePlay,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  label: Text(
                    _playing
                        ? 'থামাও'
                        : (_atEnd ? 'আবার চালু করো' : 'চালু করো'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _atEnd ? null : _next,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('পরের ধাপ'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

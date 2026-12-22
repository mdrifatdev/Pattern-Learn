import 'dart:async';

import 'package:flutter/material.dart';

import '../core/hands_on.dart';
import '../services/progress_store.dart';
import 'hands_on_canvas.dart';

/// নিজে আঁকো (Draw It Yourself) — v1.8.0 হাতে-কলমে মোড।
///
/// পড়ে প্যাটার্ন শেখা যায় না — এখানে নির্দেশনা পড়ে ক্যানভাসে
/// নিজে ট্যাপ করে প্রতিটা পয়েন্ট বসাতে হয়। ভুল হলে কোন দিকে
/// সরতে হবে বলে দেয়; তিনবার ভুল হলে জায়গাটা দেখিয়ে দেয়।
class DrawYourselfPage extends StatefulWidget {
  const DrawYourselfPage({super.key});

  @override
  State<DrawYourselfPage> createState() => _DrawYourselfPageState();
}

class _DrawYourselfPageState extends State<DrawYourselfPage> {
  final ProgressStore _store = ProgressStore();
  final Map<String, int> _best = {};

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    for (final exercise in draftExercises) {
      _best[exercise.id] = await _store.handsOnBestScore('draw_${exercise.id}');
    }
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('নিজে আঁকো (Draw It Yourself)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'পড়ে আর মুখস্থ করে প্যাটার্ন শেখা যায় না — হাতে আঁকলেই '
            'শেখা হয়। একটা পোশাক বেছে নাও, তারপর নির্দেশনা পড়ে '
            'ক্যানভাসে ট্যাপ করে একটা একটা করে পয়েন্ট বসাও। ভুল '
            'হলে কোন দিকে সরতে হবে বলে দেবো।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          for (final exercise in draftExercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                _DrawSessionPage(exercise: exercise),
                          ),
                        )
                        .then((_) => _loadBest());
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.draw_outlined),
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

/// একটি পোশাক নিজে আঁকার সেশন।
class _DrawSessionPage extends StatefulWidget {
  final DraftExercise exercise;

  const _DrawSessionPage({required this.exercise});

  @override
  State<_DrawSessionPage> createState() => _DrawSessionPageState();
}

class _DrawSessionPageState extends State<_DrawSessionPage> {
  final ProgressStore _store = ProgressStore();

  int _stepIndex = 0;
  final Set<String> _placedIds = {};
  final Set<int> _revealedSegments = {};
  int _triesThisStep = 0;
  int _firstTryCorrect = 0;
  String? _feedback;
  bool _feedbackIsCorrect = false;
  Offset? _lastWrongTap;
  bool _showRevealed = false;
  String? _lastPlacedId;

  DraftExercise get _exercise => widget.exercise;
  bool get _finished => _stepIndex >= _exercise.steps.length;

  void _reset() {
    setState(() {
      _stepIndex = 0;
      _placedIds.clear();
      _revealedSegments.clear();
      _triesThisStep = 0;
      _firstTryCorrect = 0;
      _feedback = null;
      _feedbackIsCorrect = false;
      _lastWrongTap = null;
      _showRevealed = false;
      _lastPlacedId = null;
    });
  }

  void _onTapInch(double x, double y) {
    if (_finished) return;
    final step = _exercise.steps[_stepIndex];
    final target = _exercise.pointById(step.pointId);
    final check = checkTap(tapX: x, tapY: y, target: target);
    setState(() {
      if (check.isCorrect) {
        if (_triesThisStep == 0) _firstTryCorrect++;
        _placedIds.add(target.id);
        _revealedSegments.addAll(step.revealSegments);
        _lastPlacedId = target.id;
        _feedback = 'ঠিক হয়েছে! ${target.name} বসেছে।';
        _feedbackIsCorrect = true;
        _stepIndex++;
        _triesThisStep = 0;
        _showRevealed = false;
        _lastWrongTap = null;
        if (_finished) {
          unawaited(
            _store.saveHandsOnScore('draw_${_exercise.id}', _firstTryCorrect),
          );
        }
      } else {
        _triesThisStep++;
        _lastWrongTap = Offset(x, y);
        _feedbackIsCorrect = false;
        if (_triesThisStep >= 3) {
          _showRevealed = true;
          _feedback =
              '${tapFeedbackBangla(check)} — আবার চেষ্টা করো। '
              'লাল বৃত্তের জায়গায় ট্যাপ করো।';
        } else {
          _feedback = '${tapFeedbackBangla(check)} — আবার চেষ্টা করো';
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercise = _exercise;
    final step = _finished ? null : exercise.steps[_stepIndex];
    final target = step == null ? null : exercise.pointById(step.pointId);
    final canvasHeight = exercise.frameHeight / exercise.frameWidth > 2
        ? 560.0
        : 400.0;

    return Scaffold(
      appBar: AppBar(title: Text(exercise.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_finished)
            _completionCard(context)
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ধাপ ${_stepIndex + 1}/${exercise.steps.length} — '
                      '${target!.name}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      step!.instruction,
                      style: const TextStyle(fontSize: 15, height: 1.6),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'কেন: ${step.why}',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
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
            points: _finished
                ? exercise.points
                : exercise.points
                      .where((p) => _placedIds.contains(p.id))
                      .toList(),
            allPoints: exercise.points,
            segments: _finished
                ? exercise.segments
                : [
                    for (final i in _revealedSegments.toList()..sort())
                      exercise.segments[i],
                  ],
            labels: exercise.labels,
            highlightPointId: _lastPlacedId,
            revealedTarget: _showRevealed ? target : null,
            lastWrongTapInch: _lastWrongTap,
            onTapInch: _finished ? null : _onTapInch,
            height: canvasHeight,
          ),
          if (_feedback != null) ...[
            const SizedBox(height: 12),
            _feedbackBanner(context),
          ],
        ],
      ),
    );
  }

  Widget _feedbackBanner(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = _feedbackIsCorrect ? scheme.primary : scheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(
            _feedbackIsCorrect ? Icons.check_circle : Icons.close,
            color: accent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _feedback!,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _completionCard(BuildContext context) {
    final exercise = _exercise;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'হয়ে গেছে! তুমি নিজে ${exercise.title} এঁকেছো',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'প্রথম চেষ্টায় ঠিক: $_firstTryCorrect/${exercise.steps.length}',
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _reset,
                    child: const Text('আবার করো'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('অন্য পোশাক'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/lessons.dart';
import '../services/progress_store.dart';
import '../theme.dart';

/// পুনঃব্যবহারযোগ্য MCQ কুইজ।
///
/// একবারে একটি প্রশ্ন দেখায়; উত্তর দিলে সঠিক/ভুল দেখায়,
/// শেষে মোট স্কোর দেখায় আর সেরা স্কোর সংরক্ষণ করে।
class QuizWidget extends StatefulWidget {
  /// ProgressStore-এর লেভেল আইডি, যেমন 'level_1'।
  final String lessonId;

  /// প্রশ্নগুলো।
  final List<QuizQuestion> questions;

  const QuizWidget({
    super.key,
    required this.lessonId,
    required this.questions,
  });

  @override
  State<QuizWidget> createState() => _QuizWidgetState();
}

class _QuizWidgetState extends State<QuizWidget> {
  final ProgressStore _store = ProgressStore();
  int _index = 0;
  int _selected = -1;
  int _score = 0;
  bool _finished = false;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    final best = await _store.quizBestScore(widget.lessonId);
    if (!mounted) return;
    setState(() => _best = best);
  }

  void _select(int optionIndex) {
    if (_selected != -1) return;
    final correct = widget.questions[_index].correctIndex == optionIndex;
    setState(() {
      _selected = optionIndex;
      if (correct) _score++;
    });
  }

  Future<void> _next() async {
    if (_index + 1 < widget.questions.length) {
      setState(() {
        _index++;
        _selected = -1;
      });
    } else {
      // কুইজ শেষ — সেরা স্কোর সংরক্ষণ করি।
      await _store.saveQuizScore(widget.lessonId, _score);
      final best = await _store.quizBestScore(widget.lessonId);
      if (!mounted) return;
      setState(() {
        _finished = true;
        _best = best;
      });
    }
  }

  void _retry() {
    setState(() {
      _index = 0;
      _selected = -1;
      _score = 0;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return _buildResult();
    }
    final question = widget.questions[_index];
    final answered = _selected != -1;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'কুইজ — প্রশ্ন ${_index + 1}/${widget.questions.length}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.cobalt,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              question.question,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(question.options.length, (i) {
              final isCorrect = i == question.correctIndex;
              final isSelected = i == _selected;
              Color? tileColor;
              if (answered && isCorrect) {
                tileColor = Colors.green.withValues(alpha: 0.15);
              } else if (answered && isSelected) {
                tileColor = AppTheme.vermilion.withValues(alpha: 0.12);
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  tileColor: tileColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: answered && isCorrect
                          ? Colors.green
                          : answered && isSelected
                          ? AppTheme.vermilion
                          : Theme.of(
                              context,
                            ).dividerColor,
                    ),
                  ),
                  title: Text(question.options[i]),
                  trailing: answered && isCorrect
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : answered && isSelected
                      ? const Icon(Icons.cancel, color: AppTheme.vermilion)
                      : null,
                  onTap: () => _select(i),
                ),
              );
            }),
            if (answered) ...[
              Text(
                _selected == question.correctIndex
                    ? 'সঠিক উত্তর! খুব ভালো।'
                    : 'ভুল উত্তর — সঠিক উত্তরটি সবুজ রঙে দেখানো হয়েছে।',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _selected == question.correctIndex
                      ? Colors.green
                      : AppTheme.vermilion,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(
                    _index + 1 < widget.questions.length
                        ? 'পরের প্রশ্ন'
                        : 'ফলাফল দেখি',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    final total = widget.questions.length;
    final passed = _score == total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              passed ? Icons.emoji_events : Icons.school_outlined,
              size: 48,
              color: passed ? Colors.green : AppTheme.cobalt,
            ),
            const SizedBox(height: 8),
            Text(
              'আপনার স্কোর: $_score/$total',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              passed
                  ? 'অসাধারণ! সবগুলো উত্তর সঠিক হয়েছে।'
                  : 'ভালো চেষ্টা! আবার চেষ্টা করে সবগুলো সঠিক করুন।',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              'সেরা স্কোর: $_best/$total',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _retry,
                icon: const Icon(Icons.refresh),
                label: const Text('আবার চেষ্টা করি'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

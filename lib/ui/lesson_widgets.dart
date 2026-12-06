import 'package:flutter/material.dart';

import '../services/progress_store.dart';
import '../theme.dart';

/// সংখ্যাকে পরিষ্কারভাবে দেখায় — পূর্ণসংখ্যা হলে দশমিক ছাড়া,
/// না হলে দশমিকের পর সর্বোচ্চ ২ ঘর পর্যন্ত।
String fmt(double value) {
  if (value == value.truncateToDouble()) {
    return value.truncate().toString();
  }
  return value.toStringAsFixed(2);
}

/// লেসনের সেকশন শিরোনাম।
class SectionHeading extends StatelessWidget {
  final String text;

  const SectionHeading(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// একটি সেকশন: শিরোনাম + বডি লেখা।
class LessonSectionView extends StatelessWidget {
  final String heading;
  final String body;

  const LessonSectionView({
    super.key,
    required this.heading,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(heading),
        Text(body, style: const TextStyle(fontSize: 15, height: 1.6)),
      ],
    );
  }
}

/// তথ্য বাক্স — হালকা কোবাল্ট পটভূমিতে ব্যাখ্যা।
class InfoBox extends StatelessWidget {
  final String title;
  final String body;

  const InfoBox({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.cobaltDark.withValues(alpha: 0.25)
            : const Color(0xFFE3EBFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppTheme.cobalt.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.cobalt,
            ),
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 15, height: 1.6)),
        ],
      ),
    );
  }
}

/// একটি ফলাফলের সারি: লেবেল + মান (ইঞ্চিসহ)।
class ResultRow extends StatelessWidget {
  final String label;
  final String value;

  const ResultRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

/// একটি ধাপের সারি: নম্বর + বাংলা ধাপ + সূত্র + ফলাফল।
class StepRow extends StatelessWidget {
  final int number;
  final String step;
  final String formula;
  final String result;

  const StepRow({
    super.key,
    required this.number,
    required this.step,
    required this.formula,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppTheme.cobalt,
            foregroundColor: Colors.white,
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formula,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurface.withValues(
                      alpha: 0.65,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            result,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.cobalt,
            ),
          ),
        ],
      ),
    );
  }
}

/// "সম্পন্ন করেছি" বোতাম — লেসন শেষ হয়েছে বলে চিহ্নিত করে।
class CompleteButton extends StatefulWidget {
  /// ProgressStore-এর লেভেল আইডি, যেমন 'level_1'।
  final String levelId;

  const CompleteButton({super.key, required this.levelId});

  @override
  State<CompleteButton> createState() => _CompleteButtonState();
}

class _CompleteButtonState extends State<CompleteButton> {
  final ProgressStore _store = ProgressStore();
  bool _done = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final done = await _store.isLessonComplete(widget.levelId);
    if (!mounted) return;
    setState(() {
      _done = done;
      _loading = false;
    });
  }

  Future<void> _markComplete() async {
    await _store.markLessonComplete(widget.levelId);
    if (!mounted) return;
    setState(() => _done = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('অভিনন্দন! লেভেলটি সম্পন্ন হয়েছে।')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_done) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text(
              'এই লেভেলটি সম্পন্ন হয়েছে',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _markComplete,
          icon: const Icon(Icons.check),
          label: const Text('সম্পন্ন করেছি', style: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}

/// সংখ্যা লেখার ইনপুট ফিল্ড — বাংলা লেবেল + "ইঞ্চি" সাফিক্স।
class InchField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final String? hintText;

  const InchField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.errorText,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: 'ইঞ্চি',
        hintText: hintText,
        errorText: errorText,
        border: const OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }
}

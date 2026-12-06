import 'package:flutter/material.dart';

import '../core/grading.dart';
import '../core/measurements.dart';
import 'draft_calculators.dart';
import 'lesson_widgets.dart';

/// "ক্যালকুলেটর" ট্যাব: বডিস ব্লক, হাতা আর সাইজ গ্রেডিং।
class CalculatorsPage extends StatefulWidget {
  const CalculatorsPage({super.key});

  @override
  State<CalculatorsPage> createState() => _CalculatorsPageState();
}

class _CalculatorsPageState extends State<CalculatorsPage> {
  final TextEditingController _chestController =
      TextEditingController(text: '38');
  final TextEditingController _waistController =
      TextEditingController(text: '30');
  final TextEditingController _hipController =
      TextEditingController(text: '40');
  final TextEditingController _backLengthController =
      TextEditingController(text: '16');

  GradingBase _base = baseSizeM;
  String? _baseError;

  @override
  void dispose() {
    _chestController.dispose();
    _waistController.dispose();
    _hipController.dispose();
    _backLengthController.dispose();
    super.dispose();
  }

  void _applyCustomBase() {
    final chest = double.tryParse(_chestController.text.trim());
    final waist = double.tryParse(_waistController.text.trim());
    final hip = double.tryParse(_hipController.text.trim());
    final backLength = double.tryParse(_backLengthController.text.trim());
    setState(() {
      if (chest == null || waist == null || hip == null || backLength == null) {
        _baseError = 'সব মাপ সংখ্যায় লিখুন।';
        return;
      }
      for (final entry in {
        'chest': chest,
        'waist': waist,
        'hip': hip,
        'backLength': backLength,
      }.entries) {
        final error = validateMeasurement(entry.key, entry.value);
        if (error != null) {
          _baseError = error;
          return;
        }
      }
      _baseError = null;
      _base = GradingBase(
        chest: chest,
        waist: waist,
        hip: hip,
        backLength: backLength,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'ক্যালকুলেটর',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SectionHeading('বডিস ব্লক ক্যালকুলেটর'),
        const BodiceCalculatorSection(
          showPainter: false,
          showSteps: false,
          showShare: true,
          showEaseBox: false,
        ),
        const SectionHeading('হাতার ক্যালকুলেটর'),
        const SleeveCalculatorSection(),
        const SectionHeading('সাইজ গ্রেডিং (Size Grading)'),
        const Text(
          'বেস সাইজ M থেকে S, L, XL আর XXL-এর মাপ বের করা হয়। নিচে নিজের '
          'বেস মাপ দিলে সেই অনুযায়ী নতুন করে গ্রেড করা হবে।',
          style: TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 12),
        _gradingTable(),
        const SizedBox(height: 16),
        const Text(
          'নিজের বেস মাপ দিন',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'বুক (Chest)',
          controller: _chestController,
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'কোমর (Waist)',
          controller: _waistController,
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'নিতম্ব (Hip)',
          controller: _hipController,
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'পেছনের দৈর্ঘ্য (Back Length)',
          controller: _backLengthController,
        ),
        if (_baseError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _baseError!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _applyCustomBase,
            icon: const Icon(Icons.table_chart_outlined),
            label: const Text('এই মাপে গ্রেড করি'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'বর্তমান বেস: বুক ${fmt(_base.chest)}", কোমর ${fmt(_base.waist)}", '
          'নিতম্ব ${fmt(_base.hip)}", পেছনের দৈর্ঘ্য ${fmt(_base.backLength)}"।',
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }

  Widget _gradingTable() {
    const sizes = ['S', 'M', 'L', 'XL', 'XXL'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Table(
          border: TableBorder.all(color: Colors.grey),
          children: [
            const TableRow(
              decoration: BoxDecoration(color: Color(0xFFE3EBFB)),
              children: [
                _Cell('সাইজ', bold: true),
                _Cell('বুক', bold: true),
                _Cell('কোমর', bold: true),
                _Cell('নিতম্ব', bold: true),
                _Cell('পেছনের দৈর্ঘ্য', bold: true),
              ],
            ),
            for (final size in sizes)
              TableRow(
                decoration: size == 'M'
                    ? const BoxDecoration(color: Color(0xFFF0EDE6))
                    : null,
                children: [
                  _Cell(size, bold: true),
                  _Cell('${fmt(gradeFromBase(_base, size).chest)}"'),
                  _Cell('${fmt(gradeFromBase(_base, size).waist)}"'),
                  _Cell('${fmt(gradeFromBase(_base, size).hip)}"'),
                  _Cell(
                    '${fmt(gradeFromBase(_base, size).backLength)}"',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String text;
  final bool bold;

  const _Cell(this.text, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: bold ? FontWeight.bold : null),
      ),
    );
  }
}

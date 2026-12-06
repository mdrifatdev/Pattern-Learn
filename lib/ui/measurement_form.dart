import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/measurements.dart';
import 'lesson_widgets.dart';

/// সংরক্ষিত মাপগুলো পড়ে — "pl_measure_" দিয়ে শুরু হওয়া কী থেকে।
Future<Map<String, double>> loadSavedMeasurements() async {
  final prefs = await SharedPreferences.getInstance();
  final result = <String, double>{};
  for (final key in measurementNamesBn.keys) {
    final value = prefs.getDouble('pl_measure_$key');
    if (value != null) {
      result[key] = value;
    }
  }
  return result;
}

/// পুনঃব্যবহারযোগ্য মাপের ফর্ম।
///
/// প্রতিটি মাপের জন্য বাংলা লেবেল + "ইঞ্চি" সাফিক্সসহ TextField।
/// ভুল মাপে [validateMeasurement] থেকে বাংলা ত্রুটি ইনলাইনে দেখায়।
/// "সংরক্ষণ করুন" চাপলে সব ঠিক থাকলে মানগুলো SharedPreferences-এ
/// "pl_measure_" উপসর্গসহ কী-তে সংরক্ষণ করে, যাতে লেভেল ৩ আগেই ভরে নিতে পারে।
class MeasurementForm extends StatefulWidget {
  /// কোন মাপগুলো দেখাতে হবে (কী-এর তালিকা)।
  final List<String> keys;

  /// আগে থেকে বসানো মান (থাকলে)।
  final Map<String, double> initialValues;

  const MeasurementForm({
    super.key,
    required this.keys,
    this.initialValues = const {},
  });

  @override
  State<MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends State<MeasurementForm> {
  late final Map<String, TextEditingController> _controllers;
  final Map<String, String?> _errors = {};
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final key in widget.keys)
        key: TextEditingController(
          text: widget.initialValues[key] != null
              ? fmt(widget.initialValues[key]!)
              : '',
        ),
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// একটি মাপ যাচাই করে — core-এর validateMeasurement() ব্যবহার করে।
  ///
  /// যেসব মাপের সীমা core-এ নেই (যেমন frontLength, wrist, armholeDepth),
  /// সেগুলোর জন্য UI স্তরে শুধু ০-এর বেশি কি না যাচাই করা হয়।
  String? _validate(String key, String text) {
    final value = double.tryParse(text.trim());
    final name = measurementNamesBn[key] ?? key;
    if (text.trim().isEmpty) {
      return '$name-এর মাপ দিন।';
    }
    if (value == null) {
      return '$name-এর মাপ সংখ্যায় লিখুন।';
    }
    final coreError = validateMeasurement(key, value);
    if (coreError != 'অজানা মাপ') {
      return coreError;
    }
    if (value <= 0) {
      return '$name-এর মাপ ০-এর বেশি হতে হবে।';
    }
    return null;
  }

  void _onChanged(String key) {
    setState(() {
      _errors[key] = _validate(key, _controllers[key]!.text);
      _saved = false;
    });
  }

  Future<void> _save() async {
    var hasError = false;
    final values = <String, double>{};
    setState(() {
      for (final key in widget.keys) {
        final error = _validate(key, _controllers[key]!.text);
        _errors[key] = error;
        if (error != null) {
          hasError = true;
        } else {
          values[key] = double.parse(_controllers[key]!.text.trim());
        }
      }
    });
    if (hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('লাল চিহ্নিত মাপগুলো ঠিক করে নিন।')),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    for (final entry in values.entries) {
      await prefs.setDouble('pl_measure_${entry.key}', entry.value);
    }
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('মাপ সংরক্ষণ করা হয়েছে।')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final key in widget.keys)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _controllers[key],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText:
                    '${measurementNamesBn[key] ?? key} (${_enName(key)})',
                suffixText: 'ইঞ্চি',
                helperText: measurementHints[key],
                errorText: _errors[key],
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => _onChanged(key),
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('সংরক্ষণ করুন'),
          ),
        ),
        if (_saved)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 18),
                SizedBox(width: 6),
                Text('মাপ সংরক্ষণ করা হয়েছে — লেভেল ৩-এ এগুলো আগেই ভরা থাকবে।'),
              ],
            ),
          ),
      ],
    );
  }

  String _enName(String key) {
    const en = {
      'chest': 'Chest',
      'waist': 'Waist',
      'hip': 'Hip',
      'shoulder': 'Shoulder',
      'sleeveLength': 'Sleeve Length',
      'bodyLength': 'Body Length',
      'neck': 'Neck',
      'armholeDepth': 'Armhole Depth',
      'armholeCirc': 'Armhole Circ',
      'backLength': 'Back Length',
      'frontLength': 'Front Length',
      'wrist': 'Wrist',
    };
    return en[key] ?? key;
  }
}

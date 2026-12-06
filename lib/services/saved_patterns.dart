import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// নিজের সংরক্ষিত প্যাটার্ন — নাম, পোশাকের ধরন, মাপ ও ড্রাফটের সারাংশ।
class SavedPattern {
  /// প্যাটার্নের নাম, যেমন 'আমার শার্ট'।
  final String name;

  /// পোশাকের ধরন, যেমন 'শার্ট', 'প্যান্ট', 'কুর্তা'।
  final String garment;

  /// মাপগুলো (কী → মান, ইঞ্চিতে)।
  final Map<String, double> measurements;

  /// ড্রাফটের সারাংশ — শেয়ার করার মতো বাংলা লেখা।
  final String summary;

  const SavedPattern({
    required this.name,
    required this.garment,
    required this.measurements,
    required this.summary,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'garment': garment,
        'measurements': measurements,
        'summary': summary,
      };

  factory SavedPattern.fromJson(Map<String, dynamic> json) {
    final raw = json['measurements'] as Map<String, dynamic>;
    return SavedPattern(
      name: json['name'] as String,
      garment: json['garment'] as String,
      measurements: raw.map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      summary: json['summary'] as String,
    );
  }
}

/// সংরক্ষিত প্যাটার্নের তালিকা — SharedPreferences-এ JSON হিসেবে,
/// কী 'pl_saved_patterns'। সম্পূর্ণ অফলাইন।
class SavedPatternStore {
  static const String _key = 'pl_saved_patterns';

  /// সব সংরক্ষিত প্যাটার্ন পড়ে (না থাকলে খালি তালিকা)।
  Future<List<SavedPattern>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    final result = <SavedPattern>[];
    for (final item in raw) {
      try {
        result.add(
          SavedPattern.fromJson(jsonDecode(item) as Map<String, dynamic>),
        );
      } catch (_) {
        // ভাঙা এন্ট্রি বাদ দিই — বাকিগুলো ঠিক থাকে।
      }
    }
    return result;
  }

  /// একটি প্যাটার্ন সংরক্ষণ করে।
  Future<void> save(SavedPattern pattern) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await loadAll();
    all.add(pattern);
    await prefs.setStringList(
      _key,
      [for (final p in all) jsonEncode(p.toJson())],
    );
  }

  /// ইনডেক্স অনুযায়ী একটি প্যাটার্ন মুছে ফেলে।
  Future<void> deleteAt(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await loadAll();
    if (index < 0 || index >= all.length) return;
    all.removeAt(index);
    await prefs.setStringList(
      _key,
      [for (final p in all) jsonEncode(p.toJson())],
    );
  }
}

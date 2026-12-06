import 'package:flutter/material.dart';

import '../services/saved_patterns.dart';

/// "প্যাটার্ন সংরক্ষণ করি" বোতাম — নাম লিখে নিজের প্যাটার্ন সংরক্ষণ করে।
///
/// সংরক্ষিত প্যাটার্ন ক্যালকুলেটর ট্যাবের "আমার সংরক্ষিত প্যাটার্ন" অংশে
/// দেখা যায়; সেখান থেকে মুছেও ফেলা যায়। সম্পূর্ণ অফলাইন।
class SavePatternButton extends StatelessWidget {
  /// পোশাকের ধরন, যেমন 'শার্ট', 'প্যান্ট', 'কুর্তা'।
  final String garment;

  /// মাপগুলো (কী → মান, ইঞ্চিতে)।
  final Map<String, double> measurements;

  /// ড্রাফটের সারাংশ — বাংলা লেখা।
  final String summary;

  const SavePatternButton({
    super.key,
    required this.garment,
    required this.measurements,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _askNameAndSave(context),
        icon: const Icon(Icons.bookmark_add_outlined),
        label: const Text('প্যাটার্ন সংরক্ষণ করি'),
      ),
    );
  }

  Future<void> _askNameAndSave(BuildContext context) async {
    final controller = TextEditingController(text: 'আমার $garment');
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('প্যাটার্নের নাম দিন'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'নাম — যেমন আমার শার্ট',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('সংরক্ষণ করি'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    await SavedPatternStore().save(
      SavedPattern(
        name: name,
        garment: garment,
        measurements: measurements,
        summary: summary,
      ),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('প্যাটার্ন সংরক্ষণ করা হয়েছে।')),
      );
    }
  }
}

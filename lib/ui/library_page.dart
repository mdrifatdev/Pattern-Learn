import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/projects.dart';
import '../data/projects.dart';
import '../services/saved_patterns.dart';

/// প্যাটার্ন লাইব্রেরি — v1.3.0।
///
/// বিল্ট-ইন টেমপ্লেট (৫টি) + ব্যবহারকারীর সংরক্ষিত প্যাটার্ন
/// (SavedPatternStore) একসঙ্গে দেখায়। প্রতিটি খোলা/দেখা আর
/// শেয়ার করা যায়।
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final SavedPatternStore _store = SavedPatternStore();
  List<SavedPattern> _saved = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await _store.loadAll();
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _loading = false;
    });
  }

  Future<void> _deleteSaved(int index) async {
    await _store.deleteAt(index);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('প্যাটার্নটি মুছে ফেলা হয়েছে।')));
  }

  String _shareTextForSaved(SavedPattern pattern) {
    final lines = <String>[
      'আমার প্যাটার্ন — ${pattern.name} (${pattern.garment})',
      '',
      'মাপ (ইঞ্চিতে):',
      for (final entry in pattern.measurements.entries)
        '${entry.key}: ${fmtProject(entry.value)}"',
      '',
      pattern.summary,
      '',
      '— PatternLearn',
    ];
    return lines.join('\n');
  }

  String _shareTextForTemplate(LibraryTemplate template) {
    final lines = <String>[
      'প্যাটার্ন টেমপ্লেট — ${template.name} (${template.garment})',
      '',
      template.description,
      '',
      'মাপ (ইঞ্চিতে):',
      for (final entry in template.measurements.entries)
        '${entry.key}: ${fmtProject(entry.value)}"',
      '',
      '— PatternLearn',
    ];
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'প্যাটার্ন লাইব্রেরি',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'বিল্ট-ইন টেমপ্লেট আর আপনার সংরক্ষিত প্যাটার্ন — এক জায়গায়। '
          'যেকোনোটি খুলে দেখুন, শেয়ার করুন।',
          style: TextStyle(fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 16),
        const Text(
          'বিল্ট-ইন টেমপ্লেট',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final template in builtInTemplates)
          _TemplateCard(
            template: template,
            onShare: () => SharePlus.instance.share(ShareParams(text: _shareTextForTemplate(template))),
          ),
        const SizedBox(height: 16),
        const Text(
          'আমার সংরক্ষিত প্যাটার্ন',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_saved.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'এখনো কোনো প্যাটার্ন সংরক্ষণ করা হয়নি। ক্যালকুলেটর থেকে '
                'নিজের প্যাটার্ন সংরক্ষণ করলে তা এখানে দেখা যাবে।',
                style: TextStyle(fontSize: 15, height: 1.6),
              ),
            ),
          )
        else
          for (var i = 0; i < _saved.length; i++)
            _SavedCard(
              pattern: _saved[i],
              onShare: () => SharePlus.instance.share(ShareParams(text: _shareTextForSaved(_saved[i]))),
              onDelete: () => _deleteSaved(i),
            ),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final LibraryTemplate template;
  final VoidCallback onShare;

  const _TemplateCard({required this.template, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          template.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(template.garment),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.description,
                  style: const TextStyle(fontSize: 15, height: 1.6),
                ),
                const SizedBox(height: 8),
                for (final entry in template.measurements.entries)
                  Text(
                    '${entry.key}: ${fmtProject(entry.value)}"',
                    style: const TextStyle(fontSize: 15),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onShare,
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('শেয়ার করি'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  final SavedPattern pattern;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  const _SavedCard({
    required this.pattern,
    required this.onShare,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          pattern.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(pattern.garment),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pattern.summary, style: const TextStyle(fontSize: 15, height: 1.6)),
                const SizedBox(height: 8),
                for (final entry in pattern.measurements.entries)
                  Text(
                    '${entry.key}: ${fmtProject(entry.value)}"',
                    style: const TextStyle(fontSize: 15),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onShare,
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('শেয়ার করি'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outlined),
                      tooltip: 'মুছে ফেলি',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

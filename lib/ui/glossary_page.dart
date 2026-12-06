import 'package:flutter/material.dart';

import '../data/glossary.dart';
import '../theme.dart';

/// শব্দকোষ পাতা — বাংলা বা ইংরেজিতে খুঁজুন, বিভাগ দিয়ে ছাঁকুন,
/// শব্দে ট্যাপ করলে অর্থ খুলে যায়।
class GlossaryPage extends StatefulWidget {
  const GlossaryPage({super.key});

  @override
  State<GlossaryPage> createState() => _GlossaryPageState();
}

class _GlossaryPageState extends State<GlossaryPage> {
  final TextEditingController _searchController = TextEditingController();
  String _category = 'সব';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GlossaryEntry> get _filtered {
    final searched = searchGlossary(_query);
    if (_category == 'সব') return searched;
    return searched.where((e) => e.category == _category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('শব্দকোষ (Glossary)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'কোনো শব্দের অর্থ জানতে চান? বাংলা বা ইংরেজিতে লিখে খুঁজুন — '
            'সব শব্দের বাংলা অর্থ, ব্যাখ্যা আর কোথায় ব্যবহার হয়, তা দেওয়া আছে।',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'খুঁজুন — যেমন সিম, Seam, গ্রেইনলাইন',
              prefixIcon: Icon(Icons.search_outlined),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _categoryChip('সব'),
              for (final category in glossaryCategories)
                _categoryChip(category),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${results.length}টি শব্দ পাওয়া গেছে',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (results.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'কিছু পাওয়া যায়নি — বানান দেখে আবার লিখুন, বা বিভাগ বদলে দেখুন।',
                  style: TextStyle(fontSize: 15),
                ),
              ),
            ),
          for (final entry in results) _entryCard(entry),
        ],
      ),
    );
  }

  Widget _categoryChip(String category) {
    final selected = _category == category;
    return ChoiceChip(
      label: Text(category),
      selected: selected,
      selectedColor: AppTheme.cobalt.withValues(alpha: 0.2),
      onSelected: (_) => setState(() => _category = category),
    );
  }

  Widget _entryCard(GlossaryEntry entry) {
    return Card(
      child: ExpansionTile(
        title: Text(
          '${entry.bn} (${entry.en})',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(entry.category),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.meaning, style: const TextStyle(fontSize: 15, height: 1.6)),
                const SizedBox(height: 6),
                Text(
                  'কোথায় ব্যবহার হয়: ${entry.usedIn}',
                  style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/cheat_sheets.dart';
import 'lesson_widgets.dart';

/// CAD চিট শিট (CAD Cheat Sheets) — v1.7.0।
///
/// চারটি সফটওয়্যারের গুরুত্বপূর্ণ কমান্ড এক পাতায় করে — কাজ
/// অনুযায়ী সাজানো, বাংলায় ব্যাখ্যাসহ। ইন্টারভিউয়ের আগে
/// রিভিশনের জন্য।
class CheatSheetsPage extends StatelessWidget {
  const CheatSheetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CAD চিট শিট (Cheat Sheets)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Gerber, Lectra, Optitex, Tukatech — প্রতিটি সফটওয়্যারের '
            'গুরুত্বপূর্ণ কমান্ড এক পাতায়। কমান্ডের নাম আর কাজ জানাটাই '
            'ইন্টারভিউতে আসল; কীবোর্ড শর্টকাট সংস্করণ অনুযায়ী বদলায়, '
            'তাই এখানে কমান্ডের নামই দেওয়া হয়েছে।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          for (final sheet in cheatSheets)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CheatSheetPage(sheet: sheet),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.computer_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sheet.software,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(sheet.intro),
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

/// একটি সফটওয়্যারের চিট শিটের পাতা।
class CheatSheetPage extends StatelessWidget {
  final CheatSheet sheet;

  const CheatSheetPage({super.key, required this.sheet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${sheet.software} — চিট শিট')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(sheet.intro, style: const TextStyle(fontSize: 15, height: 1.6)),
          for (final group in sheet.groups) ...[
            SectionHeading(group.title),
            for (final command in group.commands)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.keyboard_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${command.name} — ${command.meaning}',
                        style: const TextStyle(fontSize: 15, height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

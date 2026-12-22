import 'package:flutter/material.dart';

import 'data/diy.dart';
import 'services/progress_store.dart';
import 'theme.dart';
import 'ui/calculators_page.dart';
import 'ui/certificate_page.dart';
import 'ui/cheat_sheets_page.dart';
import 'ui/diy_page.dart';
import 'ui/drills_page.dart';
import 'ui/factory_english_page.dart';
import 'ui/final_exam_page.dart';
import 'ui/flashcards_page.dart';
import 'ui/garments_page.dart';
import 'ui/glossary_page.dart';
import 'ui/hands_on_page.dart';
import 'ui/lesson_page.dart';
import 'ui/library_page.dart';
import 'ui/projects_page.dart';

void main() {
  runApp(const PatternLearnApp());
}

/// Pattern শিখি — পোশাকের প্যাটার্ন মেকিং শেখার অ্যাপ।
///
/// সম্পূর্ণ বাংলা-ফার্স্ট: লেসন, UI, নির্দেশনা, বোতাম — সব বাংলায়;
/// টেকনিক্যাল শব্দগুলো বন্ধনীতে ইংরেজিতে (যেমন Bodice Block, Grainline,
/// Ease)। অফলাইন-ফার্স্ট, কোনো নেটওয়ার্ক কল নেই।
class PatternLearnApp extends StatelessWidget {
  const PatternLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pattern শিখি',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

/// ১২টি লেভেলের তথ্য।
class LevelInfo {
  final String id;
  final String title;
  final String subtitle;

  const LevelInfo({
    required this.id,
    required this.title,
    required this.subtitle,
  });
}

const List<LevelInfo> levels = [
  LevelInfo(
    id: 'level_1',
    title: 'লেভেল ১ — বেসিক (Basics)',
    subtitle: 'প্যাটার্ন কী, কী কী টুল লাগে, কাগজ আর ফিতার সঙ্গে পরিচয়।',
  ),
  LevelInfo(
    id: 'level_2',
    title: 'লেভেল ২ — শরীরের মাপ (Body Measurement)',
    subtitle: 'সঠিকভাবে মাপ নেওয়া: বুক, কোমর, নিতম্ব, কাঁধ, গলা।',
  ),
  LevelInfo(
    id: 'level_3',
    title: 'লেভেল ৩ — বেসিক বডিস ব্লক (Basic Bodice Block)',
    subtitle: 'মাপ থেকে প্রথম বডিস ব্লকের ড্রাফট আঁকা।',
  ),
  LevelInfo(
    id: 'level_4',
    title: 'লেভেল ৪ — হাতা ও শার্ট (Sleeve & Shirt)',
    subtitle: 'হাতার ড্রাফট আর শার্টের প্যাটার্ন — সব মিলিয়ে একটা পোশাক।',
  ),
  LevelInfo(
    id: 'level_5',
    title: 'লেভেল ৫ — প্যান্ট / ট্রাউজার (Trouser)',
    subtitle: 'প্যান্টের ড্রাফট — রাইজ, ফর্ক, হাঁটু আর পায়ের তলা।',
  ),
  LevelInfo(
    id: 'level_6',
    title: 'লেভেল ৬ — কুর্তা ও জ্যাকেট (Kurta & Jacket)',
    subtitle: 'বডিস ব্লক থেকে কুর্তা আর জ্যাকেট — ইজ়, গলা আর দৈর্ঘ্য বদলে যায়।',
  ),
  LevelInfo(
    id: 'level_7',
    title: 'লেভেল ৭ — ফিটিং ও সাধারণ ভুল (Fitting)',
    subtitle: '৮টি সাধারণ ফিটিং সমস্যার কারণ আর সমাধান।',
  ),
  LevelInfo(
    id: 'level_8',
    title: 'লেভেল ৮ — অ্যাডভান্সড ড্রাফটিং (Advanced Drafting)',
    subtitle: 'ডার্ট সরানো, প্রিন্সেস সিম, কলার ও হাতার ভ্যারিয়েশন, প্লিট, সঙ্কোচন, মার্কার।',
  ),
  LevelInfo(
    id: 'level_9',
    title: 'লেভেল ৯ — স্কার্ট ও ড্রেস, শিশুদের পোশাক (Skirt & Dress)',
    subtitle: 'স্কার্টের ড্রাফট, ড্রেস, শিশুদের পোশাকের নিয়ম ও নিরাপত্তা।',
  ),
  LevelInfo(
    id: 'level_10',
    title: 'লেভেল ১০ — গার্মেন্টস CAD (CAD)',
    subtitle: 'কম্পিউটারে প্যাটার্ন — Gerber, Lectra, Optitex, Tukatech আর CAD ওয়ার্কফ্লো।',
  ),
  LevelInfo(
    id: 'level_11',
    title: 'লেভেল ১১ — CAD প্র্যাকটিকাল (CAD Practical)',
    subtitle: 'সফটওয়্যারের ধাপ, CAD বডিস, গ্রেড রুল টেবিল, মার্কার, বায়ার স্পেক, স্যাম্পল অ্যাপ্রুভাল, DXF চেকলিস্ট।',
  ),
  LevelInfo(
    id: 'level_12',
    title: 'লেভেল ১২ — চাকরির প্রস্তুতি (Job Ready)',
    subtitle: 'পোর্টফোলিও, ইন্টারভিউ প্রশ্নোত্তর, ফ্যাক্টরি ওয়ার্কফ্লো, ক্যাপস্টোন প্রজেক্ট, সার্টিফিকেট।',
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProgressStore _store = ProgressStore();
  int _tabIndex = 0;
  int _completed = 0;
  Set<String> _completedIds = {};
  int _diyCompleted = 0;

  @override
  void initState() {
    super.initState();
    _refreshProgress();
  }

  /// ProgressStore থেকে অগ্রগতি পড়ে — লেসন থেকে ফিরলেও আবার পড়া হয়।
  Future<void> _refreshProgress() async {
    final count = await _store.completedCount();
    final ids = <String>{};
    for (final id in ProgressStore.levelIds) {
      if (await _store.isLessonComplete(id)) {
        ids.add(id);
      }
    }
    var diyDone = 0;
    for (final guide in diyGuides) {
      if (await _store.isDiyComplete(guide.id, guide.steps.length)) {
        diyDone++;
      }
    }
    if (!mounted) return;
    setState(() {
      _completed = count;
      _completedIds = ids;
      _diyCompleted = diyDone;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pattern শিখি')),
      body: _tabIndex == 0
          ? _buildLearnTab()
          : _tabIndex == 1
              ? const CalculatorsPage()
              : _tabIndex == 2
                  ? const ProjectsPage()
                  : _tabIndex == 3
                      ? const LibraryPage()
                      : const GlossaryPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _tabIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            label: 'শিখি',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate_outlined),
            label: 'ক্যালকুলেটর',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build_outlined),
            label: 'প্রজেক্ট',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_outlined),
            label: 'লাইব্রেরি',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            label: 'শব্দকোষ',
          ),
        ],
      ),
    );
  }

  Widget _buildLearnTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Pattern শিখি',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'শুরু থেকে পোশাকের প্যাটার্ন মেকিং শিখুন — ধাপে ধাপে, বাংলায়।',
          style: TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: _completed / ProgressStore.levelIds.length,
                minHeight: 8,
                backgroundColor: Theme.of(context).dividerColor,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$_completed/${ProgressStore.levelIds.length} লেভেল সম্পন্ন',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HandsOnPage(),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.draw_outlined, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'হাতে-কলমে শেখো',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'পড়ে নয়, নিজে করে শেখো — নিজে আঁকো, দেখে শেখো, '
                          'ভুল ধরো, ধাপ সাজাও, মাপ বদলে দেখো।',
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...levels.map(_buildLevelCard),
        Card(
          child: InkWell(
            onTap: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute<void>(
                      builder: (_) => const DiyPage(),
                    ),
                  )
                  .then((_) => _refreshProgress());
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.checkroom_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'নিজে বানাও (Nije Banao)',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'নিজের টি-শার্ট আর প্যান্ট নিজে বানান — কাপড় কেটে আর সেলাই করে, ধাপে ধাপে।',
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_diyCompleted/${diyGuides.length} গাইড সম্পন্ন',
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
        const SizedBox(height: 12),
        _buildSectionCard(
          icon: Icons.fitness_center_outlined,
          title: 'প্র্যাকটিস ড্রিল (Practice Drills)',
          subtitle:
              'মাপ, গ্রেডিং আর মার্কারের হিসাবের অনুশীলন — উত্তর দিলেই সঙ্গে সঙ্গে ব্যাখ্যা।',
          page: const DrillsPage(),
        ),
        _buildSectionCard(
          icon: Icons.checkroom_outlined,
          title: 'নতুন পোশাকের ড্রাফট',
          subtitle:
              'টি-শার্ট, পোলো, হুডি আর জিন্স প্যান্টের পূর্ণ ড্রাফট — ধাপে ধাপে।',
          page: const GarmentsPage(),
        ),
        _buildSectionCard(
          icon: Icons.computer_outlined,
          title: 'CAD চিট শিট (Cheat Sheets)',
          subtitle:
              'Gerber, Lectra, Optitex, Tukatech — গুরুত্বপূর্ণ কমান্ড এক পাতায়।',
          page: const CheatSheetsPage(),
        ),
        _buildSectionCard(
          icon: Icons.style_outlined,
          title: 'ফ্ল্যাশকার্ড (Flashcards)',
          subtitle:
              'শব্দকোষের সব শব্দ কার্ডে — ট্যাপ করে অর্থ দেখুন, জানি/জানি না চিহ্ন দিন।',
          page: const FlashcardsPage(),
        ),
        _buildSectionCard(
          icon: Icons.translate_outlined,
          title: 'ফ্যাক্টরি ইংরেজি (Factory English)',
          subtitle:
              'বায়ার-মার্চেন্ডাইজারের সঙ্গে বলার লাইন আর ইমেইল লেখার টেমপ্লেট।',
          page: const FactoryEnglishPage(),
        ),
        Card(
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FinalExamPage(),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.emoji_events_outlined),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ফাইনাল রিভিশন পরীক্ষা',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'সব ১০টি লেভেল থেকে ২০টি প্রশ্ন — নিজেকে যাচাই করুন।',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CertificatePage(),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.workspace_premium_outlined),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'আমার সার্টিফিকেট',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '১২টি লেভেল, ফাইনাল পরীক্ষা আর ক্যাপস্টোন — আপনার শেখার সারাংশ।',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  /// একটি সেকশনের কার্ড (v1.7.0) — ট্যাপ করলে সেই পাতা খোলে।
  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => page),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(subtitle),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard(LevelInfo level) {
    final done = _completedIds.contains(level.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () {
            Navigator.of(context)
                .push(
                  MaterialPageRoute<void>(
                    builder: (_) => LessonPage(
                      levelId: level.id,
                      levelTitle: level.title,
                    ),
                  ),
                )
                .then((_) => _refreshProgress());
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(level.subtitle),
                    ],
                  ),
                ),
                if (done)
                  const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

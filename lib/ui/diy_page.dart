import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/diy.dart';
import '../services/progress_store.dart';
import 'glossary_page.dart';
import 'lesson_widgets.dart';
import 'quiz_widget.dart';

/// নিজে বানাও (Nije Banao) — v1.6.0।
///
/// দুটি গাইড: টি-শার্ট আর প্যান্ট — কাপড় কেটে আর সেলাই করে পুরো
/// পোশাক বানানো। v1.3.0-এর প্র্যাকটিস প্রজেক্টের সঙ্গে গুলিয়ে
/// ফেলবেন না — ওগুলো প্যাটার্ন ড্রাফটিং শেখায়, এখানে কাটা আর
/// সেলাই শেখানো হয়।
class DiyPage extends StatelessWidget {
  const DiyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'নিজে বানাও (Nije Banao)',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'প্যাটার্ন শেখা হয়েছে — এবার নিজের হাতে জামা বানানোর পালা। '
          'একটা টি-শার্ট আর একটা ইলাস্টিক-কোমরের প্যান্ট, কাপড় কেটে '
          'আর সেলাই করে — ধাপে ধাপে, বাংলায়। ভিডিও লিংক দেখে নিতে '
          'পারেন, আর প্রতিটি ধাপে টিক দিলে অগ্রগতি সংরক্ষিত থাকে।',
          style: TextStyle(fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 16),
        for (final guide in diyGuides) _GuideCard(guide: guide),
      ],
    );
  }
}

/// একটি গাইডের কার্ড — ট্যাপ করলে গাইডের পাতা খোলে।
class _GuideCard extends StatelessWidget {
  final DiyGuide guide;

  const _GuideCard({required this.guide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DiyGuidePage(guide: guide),
              ),
            );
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
                      Text(
                        guide.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(guide.subtitle),
                      const SizedBox(height: 4),
                      Text(
                        '${guide.steps.length}টি ধাপ · ভিডিওসহ',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.65),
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
    );
  }
}

/// একটি গাইডের বিস্তারিত পাতা — কাপড়, টুল, মাপ, ধাপের চেকলিস্ট,
/// ভিডিও লিংক আর কুইজ।
class DiyGuidePage extends StatefulWidget {
  final DiyGuide guide;

  const DiyGuidePage({super.key, required this.guide});

  @override
  State<DiyGuidePage> createState() => _DiyGuidePageState();
}

class _DiyGuidePageState extends State<DiyGuidePage> {
  final Set<int> _doneSteps = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final done = <int>{};
    for (var i = 0; i < widget.guide.steps.length; i++) {
      if (prefs.getBool(
            '${ProgressStore.diyStepKeyPrefix}${widget.guide.id}_step_$i',
          ) ??
          false) {
        done.add(i);
      }
    }
    if (!mounted) return;
    setState(() {
      _doneSteps.addAll(done);
      _loading = false;
    });
  }

  Future<void> _toggleStep(int index, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      '${ProgressStore.diyStepKeyPrefix}${widget.guide.id}_step_$index',
      value,
    );
    setState(() {
      if (value) {
        _doneSteps.add(index);
      } else {
        _doneSteps.remove(index);
      }
    });
  }

  Future<void> _openVideo(VideoLink video) async {
    final uri = Uri.parse(video.url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('লিংক খোলা যায়নি: ${video.url}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    final allDone =
        !_loading && _doneSteps.length == guide.steps.length;
    return Scaffold(
      appBar: AppBar(title: Text(guide.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            guide.intro,
            style: const TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 12),
          InfoBox(title: 'কাপড়', body: guide.fabricNote),
          const SectionHeading('যা যা লাগবে'),
          for (final tool in guide.tools)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 15, height: 1.6),
                  children: [
                    TextSpan(
                      text: '• ${tool.name}: ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: tool.use),
                  ],
                ),
              ),
            ),
          const SectionHeading('উদাহরণের মাপ (M সাইজ)'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final (label, value) in guide.measurements)
                    ResultRow(label: label, value: value),
                ],
              ),
            ),
          ),
          const SectionHeading('ধাপে ধাপে — টিক দিয়ে এগোন'),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            for (var i = 0; i < guide.steps.length; i++)
              _DiyStepCard(
                step: guide.steps[i],
                done: _doneSteps.contains(i),
                onToggle: (value) => _toggleStep(i, value),
              ),
          if (allDone)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: InfoBox(
                title: 'অভিনন্দন! গাইডটি সম্পন্ন হয়েছে',
                body:
                    'সব ধাপে টিক দেওয়া হয়েছে — পোশাকটা তৈরি! পরে দেখে '
                    'জানাবেন কেমন হলো, আর ছবি শেয়ার করতে চাইলে লাইব্রেরি '
                    'ট্যাবে প্যাটার্নটা সংরক্ষণ করুন।',
              ),
            ),
          const SectionHeading('ভিডিও দেখুন — ধাপে ধাপে'),
          const Text(
            'নিচের টিউটোরিয়ালগুলো ব্রাউজারে খুলবে — ভিডিও দেখে ধাপগুলো '
            'মিলিয়ে নিন। (ইন্টারনেট লাগবে — শুধু ভিডিও দেখার জন্য।)',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 8),
          for (final video in guide.videos)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openVideo(video),
                  icon: const Icon(Icons.play_circle_outlined),
                  label: Text(video.title),
                ),
              ),
            ),
          SectionHeading('কুইজ — ${guide.title}'),
          QuizWidget(lessonId: guide.id, questions: guide.quiz),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/// একটি ধাপের কার্ড — চেকবক্স, নির্দেশনা, আর বিগিনার-ব্যাখ্যার
/// চারটি সারি (উপমা/কেন/উদাহরণ/সাধারণ ভুল)।
class _DiyStepCard extends StatelessWidget {
  final DiyStep step;
  final bool done;
  final ValueChanged<bool> onToggle;

  const _DiyStepCard({
    required this.step,
    required this.done,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: done,
                  onChanged: (value) => onToggle(value ?? false),
                ),
                Expanded(
                  child: Text(
                    step.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              step.instruction,
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
            const SizedBox(height: 8),
            _row('উপমা', step.analogy, Icons.lightbulb_outlined),
            _row('কেন?', step.why, Icons.help_outline),
            _row('উদাহরণ', step.workedExample, Icons.calculate_outlined),
            _row('সাধারণ ভুল', step.mistake, Icons.warning_amber_outlined),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final term in step.glossaryTerms)
                  ActionChip(
                    label: Text(term),
                    avatar: const Icon(Icons.book_outlined, size: 16),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const GlossaryPage(),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 15, height: 1.6),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

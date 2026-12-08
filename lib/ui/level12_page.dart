import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/job_ready.dart';
import '../data/lessons.dart';
import '../data/projects.dart';
import '../services/saved_patterns.dart';
import 'beginner_widgets.dart';
import 'certificate_page.dart';
import 'lesson_widgets.dart';
import 'projects_page.dart';
import 'quiz_widget.dart';

/// লেভেল ১২ — চাকরির প্রস্তুতি (Job Ready)
class Level12Page extends StatelessWidget {
  const Level12Page({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BeginnerSection(levelId: 'level_12'),
        const Text(
          'লেভেল ১২ — চাকরির প্রস্তুতি (Job Ready)',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          '১১টি লেভেলে প্যাটার্ন শেখা হয়েছে — এবার সেটা দিয়ে চাকরি '
          'পাওয়ার পালা। পোর্টফোলিও, ইন্টারভিউ প্রশ্নোত্তর, ফ্যাক্টরি '
          'ওয়ার্কফ্লো, ক্যাপস্টোন প্রজেক্ট আর সার্টিফিকেট — চাকরির মতো '
          'করে, ধাপে ধাপে।',
          style: TextStyle(fontSize: 15),
        ),
        for (final section in level12Intro)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('পোর্টফোলিও বানানো'),
        for (final section in level12Portfolio)
          LessonSectionView(heading: section.heading, body: section.body),
        const _PortfolioCard(),
        const SectionHeading('কুইজ — পোর্টফোলিও'),
        const QuizWidget(
          lessonId: 'level_12_portfolio',
          questions: level12QuizPortfolio,
        ),
        const SectionHeading('ইন্টারভিউ প্রশ্নোত্তর'),
        for (final section in level12InterviewIntro)
          LessonSectionView(heading: section.heading, body: section.body),
        for (final qa in level12InterviewQA) _InterviewQaCard(qa: qa),
        const SectionHeading('কুইজ — মক ইন্টারভিউ'),
        const QuizWidget(
          lessonId: 'level_12_interview',
          questions: level12QuizInterview,
        ),
        const SectionHeading('ফ্যাক্টরি ওয়ার্কফ্লো — বায়ার স্পেক থেকে শিপমেন্ট'),
        for (final section in level12Workflow)
          LessonSectionView(heading: section.heading, body: section.body),
        const _WorkflowTimelineCard(),
        const SectionHeading('কুইজ — ফ্যাক্টরি ওয়ার্কফ্লো'),
        const QuizWidget(
          lessonId: 'level_12_workflow',
          questions: level12QuizWorkflow,
        ),
        const SectionHeading('ক্যাপস্টোন প্রজেক্ট — পুরো একটা শার্ট'),
        for (final section in level12Capstone)
          LessonSectionView(heading: section.heading, body: section.body),
        Builder(
          builder: (context) => SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const ProjectDetailPage(project: capstoneProject),
                  ),
                );
              },
              icon: const Icon(Icons.build_outlined),
              label: const Text('ক্যাপস্টোন প্রজেক্ট খুলি'),
            ),
          ),
        ),
        const SectionHeading('কুইজ — ক্যাপস্টোন'),
        const QuizWidget(
          lessonId: 'level_12_capstone',
          questions: level12QuizCapstone,
        ),
        const SectionHeading('সমাপনী সার্টিফিকেট'),
        for (final section in level12Certificate)
          LessonSectionView(heading: section.heading, body: section.body),
        Builder(
          builder: (context) => SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CertificatePage(),
                  ),
                );
              },
              icon: const Icon(Icons.workspace_premium_outlined),
              label: const Text('আমার সার্টিফিকেট দেখি'),
            ),
          ),
        ),
        const SectionHeading('কুইজ — সার্টিফিকেট'),
        const QuizWidget(
          lessonId: 'level_12_certificate',
          questions: level12QuizCertificate,
        ),
        const SectionHeading('চাকরির প্রস্তুতিতে সাধারণ ভুল'),
        for (final section in level12Mistakes)
          LessonSectionView(heading: section.heading, body: section.body),
        const SectionHeading('কুইজ — চাকরির প্রস্তুতি (রিভিশন)'),
        const QuizWidget(
          lessonId: 'level_12_review',
          questions: level12QuizReview,
        ),
        const SizedBox(height: 12),
        const InfoBox(
          title: 'চাকরির জন্য টিপস',
          body:
              'ইন্টারভিউতে ৩টি জিনিস নিয়ে যান: পোর্টফোলিও (৫টি অংশের '
              'নমুনা), সার্টিফিকেটের সারাংশ, আর আত্মবিশ্বাস। প্রশ্নের '
              'উত্তর সংখ্যা দিয়ে শুরু করুন, তারপর "কেন" বলুন — যেমন: '
              '"বুকের পাশ L-এ (২২, ১১.৭৫) যাবে, কারণ গ্রেড রুল X +১, '
              'Y +০.২৫।" সংখ্যা আর কারণ — দুটোই একসঙ্গে বললে ইন্টারভিউয়ার '
              'বুঝবেন আপনি কাজটা বোঝেন।',
        ),
        const CompleteButton(levelId: 'level_12'),
      ],
    );
  }
}

/// একটি ইন্টারভিউ প্রশ্নোত্তরের কার্ড — প্রশ্ন, আদর্শ উত্তর, টিপস।
class _InterviewQaCard extends StatelessWidget {
  final InterviewQA qa;

  const _InterviewQaCard({required this.qa});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'প্রশ্ন: ${qa.question}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'উত্তর: ${qa.answer}',
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'মনে রাখুন: ${qa.tip}',
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// পোর্টফোলিওর সারাংশের কার্ড — ব্যবহারকারীর সংরক্ষিত প্যাটার্ন
/// থেকে কোন অংশ আছে, কোনটা বাকি, আর স্কোর কত — শেয়ার বোতামসহ।
class _PortfolioCard extends StatefulWidget {
  const _PortfolioCard();

  @override
  State<_PortfolioCard> createState() => _PortfolioCardState();
}

class _PortfolioCardState extends State<_PortfolioCard> {
  final SavedPatternStore _store = SavedPatternStore();
  List<SavedPattern> _patterns = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final patterns = await _store.loadAll();
    if (!mounted) return;
    setState(() {
      _patterns = patterns;
      _loading = false;
    });
  }

  Future<void> _share() async {
    final text = buildPortfolioShareText(
      patterns: _patterns,
      ownerName: 'আমার',
    );
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    final covered = portfolioCoveredSlots(_patterns);
    final missing = portfolioMissingSlots(_patterns);
    final score = portfolioScore(_patterns);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'আমার পোর্টফোলিও — এখনকার অবস্থা',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$score/100',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'সংরক্ষিত প্যাটার্ন: ${_patterns.length}টি · '
              'ঢাকা পড়েছে ${covered.length}/5টি অংশ',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            for (final slot in portfolioRequiredSlots)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      covered.contains(slot)
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: covered.contains(slot)
                          ? Colors.green
                          : Theme.of(context).disabledColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        portfolioSlotNames[slot]!,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'বাকি: ${[for (final slot in missing) portfolioSlotNames[slot]].join(', ')} — '
                'লাইব্রেরি ট্যাবে গিয়ে এই প্যাটার্নগুলো সংরক্ষণ করুন।',
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ],
            if (missing.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'পোর্টফোলিও সম্পূর্ণ! ৫টি অংশই আছে।',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _share,
                icon: const Icon(Icons.share_outlined),
                label: const Text('পোর্টফোলিও শেয়ার করি'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ফ্যাক্টরি ওয়ার্কফ্লোর সময়সূচির কার্ড — প্রতিটি ধাপ কোন দিন
/// থেকে কোন দিন, মোট ৩০ দিন।
class _WorkflowTimelineCard extends StatelessWidget {
  const _WorkflowTimelineCard();

  @override
  Widget build(BuildContext context) {
    final schedule = workflowSchedule(exampleWorkflow);
    final total = workflowTotalDays(exampleWorkflow);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'সময়সূচি — ৫০০০ পিস শার্টের অর্ডার',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'মোট $total দিন — ১ম দিন থেকে $totalতম দিন পর্যন্ত।',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            for (final (stage, start, end) in schedule)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            stage.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          'দিন $start–$end (${stage.days} দিন)',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'হস্তান্তর: ${stage.handoffTo} · ${stage.document}',
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

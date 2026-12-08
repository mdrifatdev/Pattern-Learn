import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/job_ready.dart';
import '../data/final_exam.dart';
import '../data/projects.dart';
import '../services/progress_store.dart';
import '../services/saved_patterns.dart';
import 'lesson_widgets.dart';

/// সমাপনী সার্টিফিকেটের পাতা — লেভেল ১২, v1.5.0।
///
/// ProgressStore (লেভেল, পরীক্ষার সেরা স্কোর, কুইজ, প্রজেক্ট),
/// SavedPatternStore (পোর্টফোলিও স্কোর) আর ফাইনাল পরীক্ষার প্রশ্নের
/// সংখ্যা থেকে CertificateData বানিয়ে দেখায়। যোগ্য হলে
/// সার্টিফিকেটের মতো করে সাজানো কার্ড, না হলে কী বাকি আছে তার
/// তালিকা। শেয়ার আর A4 প্রিন্ট-সারাংশ বোতাম আছে।
class CertificatePage extends StatefulWidget {
  const CertificatePage({super.key});

  @override
  State<CertificatePage> createState() => _CertificatePageState();
}

class _CertificatePageState extends State<CertificatePage> {
  final ProgressStore _store = ProgressStore();
  final SavedPatternStore _patternStore = SavedPatternStore();
  CertificateData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final levelsDone = await _store.completedCount();
    final examBest = await _store.quizBestScore('final_exam');
    final quizzesDone = await _store.quizAttemptedCount();
    var projectsDone = 0;
    for (final project in practiceProjects) {
      if (await _store.isProjectComplete(
        project.id,
        project.stages.length,
      )) {
        projectsDone++;
      }
    }
    final capstoneDone = await _store.isProjectComplete(
      capstoneProject.id,
      capstoneProject.stages.length,
    );
    if (capstoneDone) projectsDone++;
    final patterns = await _patternStore.loadAll();
    if (!mounted) return;
    setState(() {
      _data = CertificateData(
        levelsDone: levelsDone,
        totalLevels: ProgressStore.levelIds.length,
        examBest: examBest,
        examTotal: finalExamQuestions.length,
        projectsDone: projectsDone,
        totalProjects: practiceProjects.length + 1,
        quizzesDone: quizzesDone,
        portfolioScore: portfolioScore(patterns),
        capstoneDone: capstoneDone,
      );
      _loading = false;
    });
  }

  Future<void> _share() async {
    final data = _data;
    if (data == null) return;
    await SharePlus.instance.share(
      ShareParams(text: buildCertificateShareText(data)),
    );
  }

  Future<void> _shareA4() async {
    final data = _data;
    if (data == null) return;
    await SharePlus.instance.share(
      ShareParams(text: buildCertificateA4Text(data)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(title: const Text('আমার সার্টিফিকেট')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'সমাপনী সার্টিফিকেট',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'প্যাটার্ন মেকিং (Pattern Making) — Job Ready কোর্সের সারাংশ। '
            'সার্টিফিকেট পেতে ৩টি শর্ত: সব ১২টি লেভেল শেষ, ফাইনাল '
            'পরীক্ষায় ৬০% বা তার বেশি, আর ক্যাপস্টোন প্রজেক্ট শেষ।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (data != null) ...[
            _CertificateCard(data: data),
            const SizedBox(height: 16),
            if (!data.eligible)
              InfoBox(
                title: 'সার্টিফিকেট পেতে এখনো বাকি',
                body:
                    'লেভেল: ${data.levelsDone}/${data.totalLevels} শেষ। '
                    'ফাইনাল পরীক্ষা: ${data.examBest}/${data.examTotal} '
                    '(৬০% হতে ${data.examTotal * 3 ~/ 5} বা তার বেশি লাগে)। '
                    'ক্যাপস্টোন: ${data.capstoneDone ? 'শেষ' : 'বাকি'}। '
                    'বাকি ধাপগুলো শেষ করলেই সার্টিফিকেট পাবেন।',
              )
            else
              const InfoBox(
                title: 'অভিনন্দন!',
                body:
                    'তিনটি শর্তই পূরণ হয়েছে — আপনি Job Ready কোর্সটি শেষ '
                    'করেছেন। এই সারাংশটি শেয়ার করে ইন্টারভিউয়ারকে দেখাতে '
                    'পারেন, আর পোর্টফোলিওর সঙ্গে রাখতে পারেন। মনে রাখবেন: '
                    'চাকরিতে আসল প্রমাণ আপনার পোর্টফোলিও আর ইন্টারভিউতে '
                    'দেওয়া উত্তর।',
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _share,
                icon: const Icon(Icons.share_outlined),
                label: const Text('সার্টিফিকেট শেয়ার করি'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _shareA4,
                icon: const Icon(Icons.print_outlined),
                label: const Text('A4 প্রিন্ট-সারাংশ শেয়ার করি'),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'A4 সারাংশে পাতার নম্বরসহ পুরো সার্টিফিকেট থাকে — ছাপিয়ে '
              'পোর্টফোলিওর সঙ্গে রাখুন।',
              style: TextStyle(fontSize: 14, height: 1.6),
            ),
          ],
        ],
      ),
    );
  }
}

/// সার্টিফিকেটের মতো করে সাজানো কার্ড — সোনালি বর্ডার, মাঝখানে
/// শিরোনাম, নিচে সারাংশের সারি।
class _CertificateCard extends StatelessWidget {
  final CertificateData data;

  const _CertificateCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFB45309), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              size: 48,
              color: Color(0xFFB45309),
            ),
            const SizedBox(height: 8),
            const Text(
              '— Pattern শিখি —',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text(
              'সমাপনী সার্টিফিকেট',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              'প্যাটার্ন মেকিং — Job Ready',
              style: TextStyle(fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const Divider(height: 24),
            _row('লেভেল সম্পন্ন', '${data.levelsDone}/${data.totalLevels}'),
            _row(
              'ফাইনাল পরীক্ষা (সেরা স্কোর)',
              '${data.examBest}/${data.examTotal}',
            ),
            _row(
              'প্রজেক্ট সম্পন্ন',
              '${data.projectsDone}/${data.totalProjects}'
                  '${data.capstoneDone ? ' (ক্যাপস্টোনসহ)' : ''}',
            ),
            _row('কুইজে অংশগ্রহণ', '${data.quizzesDone}টি'),
            _row('পোর্টফোলিও স্কোর', '${data.portfolioScore}/100'),
            const Divider(height: 24),
            Text(
              data.eligible ? '✓ সার্টিফিকেট প্রাপ্ত' : 'সার্টিফিকেট এখনো বাকি',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: data.eligible ? Colors.green : Colors.orange.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 15)),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

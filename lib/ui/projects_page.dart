import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/projects.dart';
import '../data/projects.dart';
import '../services/progress_store.dart';
import 'lesson_widgets.dart';

/// প্র্যাকটিস প্রজেক্টের পাতা — v1.3.0।
///
/// ৩টি গাইডেড প্রজেক্ট (শার্ট, প্যান্ট, কুর্তা) — প্রতিটিতে ৬টি ধাপ,
/// প্রতিটি ধাপে চেকলিস্ট (টিক দিলে সংরক্ষিত হয়) আর সেলফ-চেক।
/// উদাহরণের মাপের ড্রাফট, শেয়ার আর A4 সারাংশও এখান থেকে করা যায়।
class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'প্র্যাকটিস প্রজেক্ট',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'একটা পুরো পোশাক বানান — মাপ থেকে শেষ পর্যন্ত। প্রতিটি ধাপে '
          'টিক দিন, আর সেলফ-চেক প্রশ্নে নিজেকে যাচাই করুন। উদাহরণের মাপ '
          'দিয়ে শুরু করুন, তারপর নিজের মাপে বানান।',
          style: TextStyle(fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 16),
        for (final project in practiceProjects)
          _ProjectCard(project: project),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectDefinition project;

  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProjectDetailPage(project: project),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(project.intro, style: const TextStyle(fontSize: 15, height: 1.6)),
              const SizedBox(height: 8),
              Text(
                '${project.stages.length}টি ধাপ · সেলফ-চেকসহ',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// একটি প্রজেক্টের বিস্তারিত পাতা — ধাপের চেকলিস্ট, সেলফ-চেক,
/// উদাহরণের ড্রাফট, শেয়ার আর A4 সারাংশ।
class ProjectDetailPage extends StatefulWidget {
  final ProjectDefinition project;

  const ProjectDetailPage({super.key, required this.project});

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  late List<bool> _done;
  bool _loading = true;

  String get _keyPrefix =>
      '${ProgressStore.projectStageKeyPrefix}${widget.project.id}_stage_';

  @override
  void initState() {
    super.initState();
    _done = List<bool>.filled(widget.project.stages.length, false);
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      for (var i = 0; i < _done.length; i++) {
        _done[i] = prefs.getBool('$_keyPrefix$i') ?? false;
      }
      _loading = false;
    });
  }

  Future<void> _toggle(int index, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_keyPrefix$index', value);
    if (!mounted) return;
    setState(() => _done[index] = value);
  }

  int get _completedCount => _done.where((d) => d).length;

  List<String> get _draftLines {
    switch (widget.project.id) {
      case 'shirt':
        return shirtExampleDraftLines();
      case 'pant':
        return pantExampleDraftLines();
      case 'kurta':
        return kurtaExampleDraftLines();
      case 'capstone':
        // ক্যাপস্টোন পুরুষের শার্ট — শার্ট প্রজেক্টের একই মাপ ও ড্রাফট।
        return shirtExampleDraftLines();
      default:
        return const [];
    }
  }

  Future<void> _share() async {
    final text = buildProjectShareText(
      projectTitle: widget.project.title,
      measurements: widget.project.exampleMeasurements,
      draftLines: _draftLines,
      completedStages: _completedCount,
      totalStages: widget.project.stages.length,
    );
    await SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _shareA4() async {
    final text = buildA4SummaryText(
      projectTitle: widget.project.title,
      measurements: widget.project.exampleMeasurements,
      draftLines: _draftLines,
      stageTitles: [for (final s in widget.project.stages) s.title],
    );
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(project.intro, style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 12),
          InfoBox(
            title: 'কাজ করা উদাহরণ — এই মাপে ড্রাফট',
            body: project.workedExample,
          ),
          const SizedBox(height: 12),
          if (!_loading)
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: _completedCount / project.stages.length,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$_completedCount/${project.stages.length} ধাপ',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          const SectionHeading('ধাপের চেকলিস্ট — সেলফ-চেকসহ'),
          for (var i = 0; i < project.stages.length; i++)
            _StageCard(
              stage: project.stages[i],
              done: _loading ? false : _done[i],
              onChanged: (value) => _toggle(i, value ?? false),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share_outlined),
              label: const Text('প্রজেক্টটি শেয়ার করি'),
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
            'A4 সারাংশে পাতার নম্বরসহ পুরো প্রজেক্টের মাপ, ড্রাফট আর '
            'চেকলিস্ট থাকে — ছাপিয়ে প্যাটার্নের সঙ্গে রাখুন।',
            style: TextStyle(fontSize: 14, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  final ProjectStage stage;
  final bool done;
  final ValueChanged<bool?> onChanged;

  const _StageCard({
    required this.stage,
    required this.done,
    required this.onChanged,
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
            CheckboxListTile(
              value: done,
              onChanged: onChanged,
              contentPadding: EdgeInsets.zero,
              title: Text(
                stage.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Text(stage.instruction, style: const TextStyle(fontSize: 15, height: 1.6)),
            const SizedBox(height: 6),
            Text(
              'কেন: ${stage.why}',
              style: const TextStyle(fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'নিজেকে যাচাই করুন: ${stage.selfCheckQuestion}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stage.selfCheckAnswer,
                    style: const TextStyle(fontSize: 14, height: 1.6),
                  ),
                  if (stage.calculator.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'ক্যালকুলেটর: ${stage.calculator}',
                      style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

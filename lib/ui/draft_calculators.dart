import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/bodice.dart';
import '../core/measurements.dart';
import '../core/share_text.dart';
import '../core/sleeve.dart';
import '../data/lessons.dart';
import 'bodice_painter.dart';
import 'lesson_widgets.dart';
import 'measurement_form.dart';

/// বডিস ব্লক ক্যালকুলেটর — লেভেল ৩ আর ক্যালকুলেটর ট্যাব দুই জায়গাতেই
/// ব্যবহৃত হয়। মাপ বদলালে [calculateBodice] দিয়ে লাইভ হিসাব করে।
class BodiceCalculatorSection extends StatefulWidget {
  /// ড্রয়িং দেখাবে কি না (লেভেল ৩-এ হ্যাঁ, ক্যালকুলেটরে না)।
  final bool showPainter;

  /// নম্বরসহ ধাপের তালিকা দেখাবে কি না (না হলে সংক্ষিপ্ত ফলাফল)।
  final bool showSteps;

  /// শেয়ার বোতাম দেখাবে কি না।
  final bool showShare;

  /// "Ease কী?" ব্যাখ্যার বাক্স দেখাবে কি না।
  final bool showEaseBox;

  const BodiceCalculatorSection({
    super.key,
    this.showPainter = true,
    this.showSteps = true,
    this.showShare = true,
    this.showEaseBox = false,
  });

  @override
  State<BodiceCalculatorSection> createState() =>
      _BodiceCalculatorSectionState();
}

class _BodiceCalculatorSectionState extends State<BodiceCalculatorSection> {
  static const _defaults = <String, double>{
    'chest': 38,
    'waist': 30,
    'hip': 40,
    'backLength': 16,
    'shoulder': 5,
    'neck': 15,
  };

  static const _fields = [
    'chest',
    'waist',
    'hip',
    'backLength',
    'shoulder',
    'neck',
  ];

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String?> _errors = {};
  BodiceDraft? _draft;
  BodiceInput? _input;

  @override
  void initState() {
    super.initState();
    for (final key in _fields) {
      _controllers[key] = TextEditingController(
        text: fmt(_defaults[key]!),
      );
    }
    _recompute();
    _prefillSaved();
  }

  /// সংরক্ষিত মাপ থাকলে তা দিয়ে ফর্ম ভরে নেয়।
  Future<void> _prefillSaved() async {
    final saved = await loadSavedMeasurements();
    if (!mounted || saved.isEmpty) return;
    setState(() {
      for (final key in _fields) {
        if (saved[key] != null) {
          _controllers[key]!.text = fmt(saved[key]!);
        }
      }
    });
    _recompute();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _parse(String key) {
    final value = double.tryParse(_controllers[key]!.text.trim());
    if (value == null) {
      _errors[key] = '${measurementNamesBn[key]}-এর মাপ সংখ্যায় লিখুন।';
      return null;
    }
    final error = validateMeasurement(key, value);
    _errors[key] = error;
    return error == null ? value : null;
  }

  void _recompute() {
    final values = <String, double>{};
    var ok = true;
    for (final key in _fields) {
      final value = _parse(key);
      if (value == null) {
        ok = false;
      } else {
        values[key] = value;
      }
    }
    setState(() {
      if (!ok) {
        _draft = null;
        _input = null;
        return;
      }
      _input = BodiceInput(
        chest: values['chest']!,
        waist: values['waist']!,
        hip: values['hip']!,
        backLength: values['backLength']!,
        shoulder: values['shoulder']!,
        neck: values['neck']!,
      );
      _draft = calculateBodice(_input!);
    });
  }

  Future<void> _share() async {
    if (_draft == null || _input == null) return;
    await SharePlus.instance.share(
      ShareParams(text: buildDraftShareText(_draft!, _input!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final key in _fields)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InchField(
              label: measurementNamesBn[key] ?? key,
              controller: _controllers[key]!,
              errorText: _errors[key],
              hintText: measurementHints[key],
              onChanged: (_) => _recompute(),
            ),
          ),
        if (_draft == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'মাপগুলো ঠিক করে দিন — সব মাপ ০-এর বেশি হতে হবে।',
              style: TextStyle(color: Colors.red),
            ),
          ),
        if (_draft != null) ...[
          if (widget.showPainter) ...[
            const SizedBox(height: 8),
            BodiceDrawing(
              draft: _draft!,
              backLength: _input!.backLength,
            ),
            const SizedBox(height: 4),
            const Text(
              'ছবিতে: কালো রেখা বডিসের আকৃতি, নীল রেখা বুক ও কোমরের রেখা, '
              'ভাঙা নীল রেখা সামনের গলার বাঁক।',
              style: TextStyle(fontSize: 13),
            ),
          ],
          if (widget.showEaseBox) ...[
            const SizedBox(height: 16),
            const InfoBox(title: 'Ease কী?', body: easeExplainer),
          ],
          const SectionHeading('ড্রাফটের ধাপগুলো'),
          if (widget.showSteps)
            ..._steps(_draft!, _input!)
          else
            ..._compactResults(_draft!),
          if (widget.showShare) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _share,
                icon: const Icon(Icons.share_outlined),
                label: const Text('ড্রাফট শেয়ার করি'),
              ),
            ),
          ],
        ],
      ],
    );
  }

  /// নম্বরসহ ধাপের তালিকা — প্রতিটি ধাপে বাংলা ধাপ, সূত্র আর ফলাফল।
  List<Widget> _steps(BodiceDraft d, BodiceInput i) {
    final rows = [
      (
        'অর্ধ-বুক বের করি',
        'বুক ÷ ২ + ২" (Ease)',
        '${fmt(d.halfBust)}"',
      ),
      (
        'অর্ধ-কোমর বের করি',
        'কোমর ÷ ২ + ১" (Ease)',
        '${fmt(d.halfWaist)}"',
      ),
      (
        'অর্ধ-নিতম্ব বের করি',
        'নিতম্ব ÷ ২ + ২" (Ease)',
        '${fmt(d.halfHip)}"',
      ),
      (
        'আর্মহোলের গভীরতা বের করি',
        'বুক ÷ ৪ + ২"',
        '${fmt(d.armholeDepth)}"',
      ),
      (
        'পেছনের ফ্রেম বের করি',
        '(বুক + ৪") ÷ ৪ − ০.৫"',
        '${fmt(d.backFrame)}"',
      ),
      (
        'সামনের ফ্রেম বের করি',
        '(বুক + ৪") ÷ ৪ + ০.৫"',
        '${fmt(d.frontFrame)}"',
      ),
      (
        'গলার প্রস্থ বের করি',
        'গলা ÷ ৬',
        '${fmt(d.neckWidth)}"',
      ),
      (
        'সামনের গলার গভীরতা বের করি',
        'গলা ÷ ৬ + ১"',
        '${fmt(d.frontNeckDepth)}"',
      ),
      (
        'কোমরের চাপ বের করি',
        'অর্ধ-বুক − অর্ধ-কোমর',
        '${fmt(d.waistSuppression)}"',
      ),
      (
        'কাঁধের ঢাল (স্থির)',
        'পেছন ১.৫", সামনে ১.৭৫"',
        '${fmt(d.shoulderDropBack)}" / ${fmt(d.shoulderDropFront)}"',
      ),
    ];
    return [
      for (var k = 0; k < rows.length; k++)
        StepRow(
          number: k + 1,
          step: rows[k].$1,
          formula: rows[k].$2,
          result: rows[k].$3,
        ),
    ];
  }

  /// সংক্ষিপ্ত ফলাফল — ক্যালকুলেটর ট্যাবের জন্য।
  List<Widget> _compactResults(BodiceDraft d) {
    return [
      ResultRow(label: 'অর্ধ-বুক (Half Bust)', value: '${fmt(d.halfBust)}"'),
      ResultRow(
        label: 'অর্ধ-কোমর (Half Waist)',
        value: '${fmt(d.halfWaist)}"',
      ),
      ResultRow(
        label: 'অর্ধ-নিতম্ব (Half Hip)',
        value: '${fmt(d.halfHip)}"',
      ),
      ResultRow(
        label: 'আর্মহোলের গভীরতা (Armhole Depth)',
        value: '${fmt(d.armholeDepth)}"',
      ),
      ResultRow(
        label: 'পেছনের ফ্রেম (Back Frame)',
        value: '${fmt(d.backFrame)}"',
      ),
      ResultRow(
        label: 'সামনের ফ্রেম (Front Frame)',
        value: '${fmt(d.frontFrame)}"',
      ),
      ResultRow(
        label: 'গলার প্রস্থ (Neck Width)',
        value: '${fmt(d.neckWidth)}"',
      ),
      ResultRow(
        label: 'সামনের গলার গভীরতা (Front Neck Depth)',
        value: '${fmt(d.frontNeckDepth)}"',
      ),
      ResultRow(
        label: 'কোমরের চাপ (Waist Suppression)',
        value: '${fmt(d.waistSuppression)}"',
      ),
    ];
  }
}

/// হাতার ক্যালকুলেটর — লেভেল ৪ আর ক্যালকুলেটর ট্যাব দুই জায়গাতেই
/// ব্যবহৃত হয়। [calculateSleeve] দিয়ে লাইভ হিসাব করে।
class SleeveCalculatorSection extends StatefulWidget {
  const SleeveCalculatorSection({super.key});

  @override
  State<SleeveCalculatorSection> createState() =>
      _SleeveCalculatorSectionState();
}

class _SleeveCalculatorSectionState extends State<SleeveCalculatorSection> {
  final TextEditingController _armholeController =
      TextEditingController(text: '18');
  final TextEditingController _lengthController =
      TextEditingController(text: '24');
  SleeveDraft? _draft;
  String? _armholeError;
  String? _lengthError;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _armholeController.dispose();
    _lengthController.dispose();
    super.dispose();
  }

  void _recompute() {
    final armhole = double.tryParse(_armholeController.text.trim());
    final length = double.tryParse(_lengthController.text.trim());
    setState(() {
      _armholeError = armhole == null
          ? 'আর্মহোলের পরিধি সংখ্যায় লিখুন।'
          : validateMeasurement('armholeCirc', armhole);
      _lengthError = length == null
          ? 'হাতার দৈর্ঘ্য সংখ্যায় লিখুন।'
          : validateMeasurement('sleeveLength', length);
      if (_armholeError == null && _lengthError == null) {
        _draft = calculateSleeve(
          SleeveInput(armholeCirc: armhole!, sleeveLength: length!),
        );
      } else {
        _draft = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'বডিস থেকে আর্মহোলের কার্ভ মেপে নিন; বুক ৩৮"-এর জন্য আনুমানিক ১৮.৪"।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'আর্মহোলের পরিধি (Armhole Circ)',
          controller: _armholeController,
          errorText: _armholeError,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'হাতার দৈর্ঘ্য (Sleeve Length)',
          controller: _lengthController,
          errorText: _lengthError,
          onChanged: (_) => _recompute(),
        ),
        if (_draft != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'ক্যাপের উচ্চতা (Cap Height) — আর্মহোলের পরিধি ÷ ৪',
            value: '${fmt(_draft!.capHeight)}"',
          ),
          ResultRow(
            label: 'হাতার প্রস্থ (Sleeve Width) — আর্মহোলের পরিধি ÷ ২ + ১',
            value: '${fmt(_draft!.sleeveWidth)}"',
          ),
          ResultRow(
            label: 'বাইসেপের প্রস্থ (Bicep Width) — হাতার প্রস্থের সমান',
            value: '${fmt(_draft!.bicepWidth)}"',
          ),
          ResultRow(
            label: 'কাফের প্রস্থ (Cuff Width) — হাতার প্রস্থ − ৪ (কমপক্ষে ৫")',
            value: '${fmt(_draft!.cuffWidth)}"',
          ),
        ],
      ],
    );
  }
}

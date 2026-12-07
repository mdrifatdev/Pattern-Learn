import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/advanced.dart';
import '../core/bodice.dart';
import '../core/consumption.dart';
import '../core/kurta.dart';
import '../core/measurements.dart';
import '../core/share_text.dart';
import '../core/skirt.dart';
import '../core/sleeve.dart';
import '../core/trouser.dart';
import '../data/lessons.dart';
import 'bodice_painter.dart';
import 'diagrams.dart';
import 'lesson_widgets.dart';
import 'measurement_form.dart';
import 'save_pattern_button.dart';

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
              showNumbers: widget.showSteps,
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
            const SizedBox(height: 8),
            SavePatternButton(
              garment: 'বডিস ব্লক',
              measurements: {
                'chest': _input!.chest,
                'waist': _input!.waist,
                'hip': _input!.hip,
                'backLength': _input!.backLength,
              },
              summary:
                  'বুক ${fmt(_input!.chest)}", কোমর ${fmt(_input!.waist)}", '
                  'নিতম্ব ${fmt(_input!.hip)}", পেছনের দৈর্ঘ্য '
                  '${fmt(_input!.backLength)}" — অর্ধ-বুক '
                  '${fmt(_draft!.halfBust)}"।',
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
          SleeveDrawing(
            draft: _draft!,
            sleeveLength: double.parse(_lengthController.text.trim()),
          ),
          const SizedBox(height: 4),
          const Text(
            'ছবিতে: ক্যাপের বাঁক (ওপরে), হাতার প্রস্থ আর কাফ (নিচে)। '
            'নম্বরগুলো: ১ ক্যাপের উচ্চতা, ২ হাতার প্রস্থ, ৩ বাইসেপ, ৪ কাফ।',
            style: TextStyle(fontSize: 13),
          ),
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

/// ট্রাউজার ক্যালকুলেটর — লেভেল ৫ আর ক্যালকুলেটর ট্যাব দুই জায়গাতেই
/// ব্যবহৃত হয়। [calculateTrouser] দিয়ে লাইভ হিসাব করে।
class TrouserCalculatorSection extends StatefulWidget {
  const TrouserCalculatorSection({super.key});

  @override
  State<TrouserCalculatorSection> createState() =>
      _TrouserCalculatorSectionState();
}

class _TrouserCalculatorSectionState extends State<TrouserCalculatorSection> {
  static const _defaults = <String, double>{
    'waist': 32,
    'hip': 38,
    'inseam': 30,
    'outseam': 40,
  };

  static const _fields = ['waist', 'hip', 'inseam', 'outseam'];

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String?> _errors = {};
  TrouserDraft? _draft;
  TrouserInput? _input;

  @override
  void initState() {
    super.initState();
    for (final key in _fields) {
      _controllers[key] = TextEditingController(
        text: fmt(_defaults[key]!),
      );
    }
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
      _input = TrouserInput(
        waist: values['waist']!,
        hip: values['hip']!,
        inseam: values['inseam']!,
        outseam: values['outseam']!,
      );
      try {
        _draft = calculateTrouser(_input!);
      } on ArgumentError catch (e) {
        _errors['outseam'] = e.message;
        _draft = null;
        _input = null;
      }
    });
  }

  Future<void> _share() async {
    if (_draft == null || _input == null) return;
    await SharePlus.instance.share(
      ShareParams(text: buildTrouserShareText(_draft!, _input!)),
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
              'মাপগুলো ঠিক করে দিন — আউটসিম ইনসিমের চেয়ে বড় হতে হবে।',
              style: TextStyle(color: Colors.red),
            ),
          ),
        if (_draft != null) ...[
          const SizedBox(height: 8),
          TrouserDrawing(draft: _draft!, outseam: _input!.outseam),
          const SizedBox(height: 4),
          const Text(
            'ছবিতে: কালো রেখা সামনের পায়ের আকৃতি, নীল ড্যাশ রেখা নিতম্ব ও '
            'হাঁটুর রেখা। নম্বরগুলো ধাপের সঙ্গে মিলিয়ে দেখুন।',
            style: TextStyle(fontSize: 13),
          ),
          const SectionHeading('ড্রাফটের ধাপগুলো'),
          ..._steps(_draft!),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share_outlined),
              label: const Text('ড্রাফট শেয়ার করি'),
            ),
          ),
          const SizedBox(height: 8),
          SavePatternButton(
            garment: 'প্যান্ট',
            measurements: {
              'waist': _input!.waist,
              'hip': _input!.hip,
              'inseam': _input!.inseam,
              'outseam': _input!.outseam,
            },
            summary:
                'কোমর ${fmt(_input!.waist)}", নিতম্ব ${fmt(_input!.hip)}", '
                'ইনসিম ${fmt(_input!.inseam)}", আউটসিম '
                '${fmt(_input!.outseam)}" — সামনের রাইজ '
                '${fmt(_draft!.frontRise)}", পেছনের রাইজ '
                '${fmt(_draft!.backRise)}"।',
          ),
        ],
      ],
    );
  }

  List<Widget> _steps(TrouserDraft d) {
    final rows = [
      ('সামনের নিতম্বের প্রস্থ বের করি', 'নিতম্ব ÷ ৪ + ০.৫"', '${fmt(d.frontHipWidth)}"'),
      ('পেছনের নিতম্বের প্রস্থ বের করি', 'নিতম্ব ÷ ৪ + ১"', '${fmt(d.backHipWidth)}"'),
      ('সামনের কোমরের প্রস্থ বের করি', 'কোমর ÷ ৪ + ০.৫"', '${fmt(d.frontWaistWidth)}"'),
      ('পেছনের কোমরের প্রস্থ বের করি', 'কোমর ÷ ৪ + ১"', '${fmt(d.backWaistWidth)}"'),
      ('সামনের রাইজ বের করি', 'নিতম্ব ÷ ৪ + ১"', '${fmt(d.frontRise)}"'),
      ('পেছনের রাইজ বের করি', 'সামনের রাইজ + ২"', '${fmt(d.backRise)}"'),
      ('সামনের ফর্ক বের করি', 'নিতম্ব ÷ ১২', '${fmt(d.frontFork)}"'),
      ('পেছনের ফর্ক বের করি', 'নিতম্ব ÷ ৬', '${fmt(d.backFork)}"'),
      ('সামনের হাঁটুর প্রস্থ বের করি', 'নিতম্ব ÷ ৮', '${fmt(d.frontKneeWidth)}"'),
      ('পেছনের হাঁটুর প্রস্থ বের করি', 'নিতম্ব ÷ ৮ + ০.৫"', '${fmt(d.backKneeWidth)}"'),
      ('সামনের পায়ের তলার প্রস্থ বের করি', 'নিতম্ব ÷ ৮ − ০.২৫"', '${fmt(d.frontBottomWidth)}"'),
      ('পেছনের পায়ের তলার প্রস্থ বের করি', 'নিতম্ব ÷ ৮ + ০.২৫"', '${fmt(d.backBottomWidth)}"'),
      ('কোমর থেকে হাঁটুর দূরত্ব বের করি', 'সামনের রাইজ + ইনসিম ÷ ২', '${fmt(d.kneeFromWaist)}"'),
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
}

/// কুর্তা ক্যালকুলেটর — লেভেল ৬ আর ক্যালকুলেটর ট্যাব দুই জায়গাতেই
/// ব্যবহৃত হয়। [calculateKurta] দিয়ে লাইভ হিসাব করে।
class KurtaCalculatorSection extends StatefulWidget {
  const KurtaCalculatorSection({super.key});

  @override
  State<KurtaCalculatorSection> createState() =>
      _KurtaCalculatorSectionState();
}

class _KurtaCalculatorSectionState extends State<KurtaCalculatorSection> {
  final TextEditingController _chestController =
      TextEditingController(text: '38');
  final TextEditingController _waistController =
      TextEditingController(text: '30');
  final TextEditingController _hipController =
      TextEditingController(text: '40');
  final TextEditingController _lengthController =
      TextEditingController(text: '42');
  final TextEditingController _neckController =
      TextEditingController(text: '15');
  KurtaDraft? _draft;
  KurtaInput? _input;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _chestController.dispose();
    _waistController.dispose();
    _hipController.dispose();
    _lengthController.dispose();
    _neckController.dispose();
    super.dispose();
  }

  void _recompute() {
    final chest = double.tryParse(_chestController.text.trim());
    final waist = double.tryParse(_waistController.text.trim());
    final hip = double.tryParse(_hipController.text.trim());
    final length = double.tryParse(_lengthController.text.trim());
    final neck = double.tryParse(_neckController.text.trim());
    setState(() {
      if (chest == null || waist == null || hip == null || length == null || neck == null) {
        _error = 'সব মাপ সংখ্যায় লিখুন।';
        _draft = null;
        _input = null;
        return;
      }
      final checks = {
        'chest': chest,
        'waist': waist,
        'hip': hip,
        'kurtaLength': length,
        'neck': neck,
      };
      for (final entry in checks.entries) {
        final error = validateMeasurement(entry.key, entry.value);
        if (error != null) {
          _error = error;
          _draft = null;
          _input = null;
          return;
        }
      }
      _error = null;
      _input = KurtaInput(
        chest: chest,
        waist: waist,
        hip: hip,
        length: length,
        neck: neck,
      );
      _draft = calculateKurta(_input!);
    });
  }

  Future<void> _share() async {
    if (_draft == null || _input == null) return;
    await SharePlus.instance.share(
      ShareParams(text: buildKurtaShareText(_draft!, _input!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InchField(
          label: 'বুক (Chest)',
          controller: _chestController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'কোমর (Waist)',
          controller: _waistController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'নিতম্ব (Hip)',
          controller: _hipController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'কুর্তার দৈর্ঘ্য (Kurta Length)',
          controller: _lengthController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'গলা (Neck)',
          controller: _neckController,
          onChanged: (_) => _recompute(),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
        if (_draft != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'অর্ধ-বুক (Half Chest) — বুক ÷ ২ + ২.৫"',
            value: '${fmt(_draft!.halfChest)}"',
          ),
          ResultRow(
            label: 'অর্ধ-কোমর (Half Waist) — কোমর ÷ ২ + ১.৫"',
            value: '${fmt(_draft!.halfWaist)}"',
          ),
          ResultRow(
            label: 'অর্ধ-নিতম্ব (Half Hip) — নিতম্ব ÷ ২ + ২.৫"',
            value: '${fmt(_draft!.halfHip)}"',
          ),
          ResultRow(
            label: 'গলার প্রস্থ (Neck Width) — গলা ÷ ৬',
            value: '${fmt(_draft!.neckWidth)}"',
          ),
          ResultRow(
            label: 'সামনের গলার গভীরতা — গলা ÷ ৬ + ১.৫"',
            value: '${fmt(_draft!.frontNeckDepth)}"',
          ),
          ResultRow(
            label: 'পেছনের গলার গভীরতা (Back Neck Depth)',
            value: '${fmt(_draft!.backNeckDepth)}"',
          ),
          ResultRow(
            label: 'পাশের চেরা (Side Slit)',
            value: '${fmt(_draft!.sideSlit)}"',
          ),
          ResultRow(
            label: 'প্ল্যাকেটের দৈর্ঘ্য (Placket Length)',
            value: '${fmt(_draft!.placketLength)}"',
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share_outlined),
              label: const Text('ড্রাফট শেয়ার করি'),
            ),
          ),
          const SizedBox(height: 8),
          SavePatternButton(
            garment: 'কুর্তা',
            measurements: {
              'chest': _input!.chest,
              'waist': _input!.waist,
              'hip': _input!.hip,
              'kurtaLength': _input!.length,
            },
            summary:
                'বুক ${fmt(_input!.chest)}", কোমর ${fmt(_input!.waist)}", '
                'নিতম্ব ${fmt(_input!.hip)}", দৈর্ঘ্য '
                '${fmt(_input!.length)}" — অর্ধ-বুক '
                '${fmt(_draft!.halfChest)}"।',
          ),
        ],
      ],
    );
  }
}

/// জ্যাকেট ক্যালকুলেটর — লেভেল ৬ আর ক্যালকুলেটর ট্যাব দুই জায়গাতেই
/// ব্যবহৃত হয়। [calculateJacket] দিয়ে লাইভ হিসাব করে।
class JacketCalculatorSection extends StatefulWidget {
  const JacketCalculatorSection({super.key});

  @override
  State<JacketCalculatorSection> createState() =>
      _JacketCalculatorSectionState();
}

class _JacketCalculatorSectionState extends State<JacketCalculatorSection> {
  final TextEditingController _chestController =
      TextEditingController(text: '38');
  final TextEditingController _waistController =
      TextEditingController(text: '30');
  final TextEditingController _lengthController =
      TextEditingController(text: '28');
  final TextEditingController _neckController =
      TextEditingController(text: '15');
  JacketDraft? _draft;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _chestController.dispose();
    _waistController.dispose();
    _lengthController.dispose();
    _neckController.dispose();
    super.dispose();
  }

  void _recompute() {
    final chest = double.tryParse(_chestController.text.trim());
    final waist = double.tryParse(_waistController.text.trim());
    final length = double.tryParse(_lengthController.text.trim());
    final neck = double.tryParse(_neckController.text.trim());
    setState(() {
      if (chest == null || waist == null || length == null || neck == null) {
        _error = 'সব মাপ সংখ্যায় লিখুন।';
        _draft = null;
        return;
      }
      for (final entry in {
        'chest': chest,
        'waist': waist,
        'bodyLength': length,
        'neck': neck,
      }.entries) {
        final error = validateMeasurement(entry.key, entry.value);
        if (error != null) {
          _error = error;
          _draft = null;
          return;
        }
      }
      _error = null;
      _draft = calculateJacket(
        JacketInput(chest: chest, waist: waist, length: length, neck: neck),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InchField(
          label: 'বুক (Chest)',
          controller: _chestController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'কোমর (Waist)',
          controller: _waistController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'জ্যাকেটের দৈর্ঘ্য (Jacket Length)',
          controller: _lengthController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'গলা (Neck)',
          controller: _neckController,
          onChanged: (_) => _recompute(),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
        if (_draft != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'অর্ধ-বুক (Half Chest) — বুক ÷ ২ + ৩"',
            value: '${fmt(_draft!.halfChest)}"',
          ),
          ResultRow(
            label: 'অর্�ধ-কোমর (Half Waist) — কোমর ÷ ২ + ২"',
            value: '${fmt(_draft!.halfWaist)}"',
          ),
          ResultRow(
            label: 'গলার প্রস্থ (Neck Width) — গলা ÷ ৬',
            value: '${fmt(_draft!.neckWidth)}"',
          ),
          ResultRow(
            label: 'ল্যাপেলের প্রস্থ (Lapel Width)',
            value: '${fmt(_draft!.lapelWidth)}"',
          ),
          ResultRow(
            label: 'শোল্ডার প্যাড (Shoulder Pad)',
            value: '${fmt(_draft!.shoulderPad)}"',
          ),
        ],
      ],
    );
  }
}

/// কাপড়ের খরচের ক্যালকুলেটর — পোশাক বেছে নিলে সেই অনুযায়ী মাপ চায়,
/// ক্ষেত্রফল পদ্ধতিতে কাপড়ের খরচ (মিটার ও গজ) বের করে।
class ConsumptionCalculatorSection extends StatefulWidget {
  const ConsumptionCalculatorSection({super.key});

  @override
  State<ConsumptionCalculatorSection> createState() =>
      _ConsumptionCalculatorSectionState();
}

class _ConsumptionCalculatorSectionState
    extends State<ConsumptionCalculatorSection> {
  String _garment = 'শার্ট';
  final TextEditingController _lengthController =
      TextEditingController(text: '28');
  final TextEditingController _widthController =
      TextEditingController(text: '21');
  final TextEditingController _sleeveLengthController =
      TextEditingController(text: '24');
  final TextEditingController _sleeveWidthController =
      TextEditingController(text: '10');
  final TextEditingController _fabricWidthController =
      TextEditingController(text: '44');
  ConsumptionResult? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _lengthController.dispose();
    _widthController.dispose();
    _sleeveLengthController.dispose();
    _sleeveWidthController.dispose();
    _fabricWidthController.dispose();
    super.dispose();
  }

  void _recompute() {
    final length = double.tryParse(_lengthController.text.trim());
    final width = double.tryParse(_widthController.text.trim());
    final sleeveLength = double.tryParse(_sleeveLengthController.text.trim());
    final sleeveWidth = double.tryParse(_sleeveWidthController.text.trim());
    final fabricWidth = double.tryParse(_fabricWidthController.text.trim());
    setState(() {
      if (length == null ||
          width == null ||
          sleeveLength == null ||
          sleeveWidth == null ||
          fabricWidth == null) {
        _error = 'সব মাপ সংখ্যায় লিখুন।';
        _result = null;
        return;
      }
      if (length <= 0 ||
          width <= 0 ||
          sleeveLength <= 0 ||
          sleeveWidth <= 0 ||
          fabricWidth <= 0) {
        _error = 'সব মাপ ০-এর বেশি হতে হবে।';
        _result = null;
        return;
      }
      _error = null;
      double area;
      if (_garment == 'প্যান্ট') {
        // প্যান্টে: দৈর্ঘ্য = আউটসিম, প্রস্থ = সামনের + পেছনের পায়ের প্রস্থ,
        // হাতার জায়গায় দ্বিতীয় পায়ের প্রস্থ ধরা হয়।
        area = trouserArea(length, width, sleeveWidth);
      } else if (_garment == 'কুর্তা') {
        area = kurtaArea(length, width, sleeveLength, sleeveWidth);
      } else {
        area = shirtArea(length, width, sleeveLength, sleeveWidth);
      }
      _result = calculateConsumption(area, fabricWidth);
    });
  }

  Future<void> _share() async {
    if (_result == null) return;
    final fabricWidth = double.tryParse(_fabricWidthController.text.trim()) ?? 44;
    await SharePlus.instance.share(
      ShareParams(
        text: buildConsumptionShareText(_garment, fabricWidth, _result!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'কোন পোশাকের কাপড়ের খরচ বের করবেন? পোশাক অনুযায়ী নিচের মাপগুলো '
          'দিন — ক্ষেত্রফল পদ্ধতিতে হিসাব হবে (লে-আউট দক্ষতা ৭৫%, বাড়তি ১০%)।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        DropdownButton<String>(
          value: _garment,
          items: const [
            DropdownMenuItem(value: 'শার্ট', child: Text('শার্ট')),
            DropdownMenuItem(value: 'প্যান্ট', child: Text('প্যান্ট')),
            DropdownMenuItem(value: 'কুর্তা', child: Text('কুর্তা')),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _garment = value;
              if (value == 'প্যান্ট') {
                _lengthController.text = '40';
                _widthController.text = '13.17';
                _sleeveWidthController.text = '16.83';
              } else if (value == 'কুর্তা') {
                _lengthController.text = '42';
                _widthController.text = '21.5';
                _sleeveWidthController.text = '10';
              } else {
                _lengthController.text = '28';
                _widthController.text = '21';
                _sleeveWidthController.text = '10';
              }
            });
            _recompute();
          },
        ),
        const SizedBox(height: 12),
        InchField(
          label: _garment == 'প্যান্ট'
              ? 'আউটসিম (Outseam)'
              : _garment == 'কুর্তা'
                  ? 'কুর্তার দৈর্ঘ্য (Kurta Length)'
                  : 'শরীরের দৈর্ঘ্য (Body Length)',
          controller: _lengthController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: _garment == 'প্যান্ট'
              ? 'সামনের পায়ের প্রস্থ (Front Leg Width)'
              : 'অর্ধ-বুক (Half Bust / Chest)',
          controller: _widthController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'হাতার দৈর্ঘ্য (Sleeve Length)',
          controller: _sleeveLengthController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: _garment == 'প্যান্ট'
              ? 'পেছনের পায়ের প্রস্থ (Back Leg Width)'
              : 'হাতার প্রস্থ (Sleeve Width)',
          controller: _sleeveWidthController,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'কাপড়ের প্রস্থ (Fabric Width)',
          controller: _fabricWidthController,
          onChanged: (_) => _recompute(),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
        if (_result != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'মোট ক্ষেত্রফল (Total Area)',
            value: '${fmt(_result!.totalAreaSqInch)} বর্গ ইঞ্চি',
          ),
          ResultRow(
            label: 'কাপড় লাগবে (মিটারে)',
            value: '${fmt(_result!.lengthMetres)} মি',
          ),
          ResultRow(
            label: 'কাপড় লাগবে (গজে)',
            value: '${fmt(_result!.lengthYards)} গজ',
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share_outlined),
              label: const Text('খরচ শেয়ার করি'),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// v1.2.0 — অ্যাডভান্সড, স্কার্ট, সঙ্কোচন, প্লিট ও মার্কার ক্যালকুলেটর
// ---------------------------------------------------------------------------

/// স্কার্ট ক্যালকুলেটর — লেভেল ৯ আর ক্যালকুলেটর ট্যাব দুই জায়গাতেই
/// ব্যবহৃত হয়। [calculateSkirt] দিয়ে লাইভ হিসাব করে।
class SkirtCalculatorSection extends StatefulWidget {
  const SkirtCalculatorSection({super.key});

  @override
  State<SkirtCalculatorSection> createState() =>
      _SkirtCalculatorSectionState();
}

class _SkirtCalculatorSectionState extends State<SkirtCalculatorSection> {
  final TextEditingController _waistController =
      TextEditingController(text: '30');
  final TextEditingController _hipController =
      TextEditingController(text: '40');
  final TextEditingController _lengthController =
      TextEditingController(text: '22');
  SkirtDraft? _draft;
  String? _waistError;
  String? _hipError;
  String? _lengthError;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _waistController.dispose();
    _hipController.dispose();
    _lengthController.dispose();
    super.dispose();
  }

  void _recompute() {
    final waist = double.tryParse(_waistController.text.trim());
    final hip = double.tryParse(_hipController.text.trim());
    final length = double.tryParse(_lengthController.text.trim());
    setState(() {
      _waistError = waist == null
          ? 'কোমরের মাপ সংখ্যায় লিখুন।'
          : validateMeasurement('waist', waist);
      _hipError = hip == null
          ? 'নিতম্বের মাপ সংখ্যায় লিখুন।'
          : validateMeasurement('hip', hip);
      _lengthError = length == null
          ? 'দৈর্ঘ্য সংখ্যায় লিখুন।'
          : (length <= 0 || length > 40
              ? 'স্কার্টের দৈর্ঘ্য ০ থেকে ৪০"-এর মধ্যে হতে হবে।'
              : null);
      if (_waistError == null &&
          _hipError == null &&
          _lengthError == null &&
          hip! > waist!) {
        _draft = calculateSkirt(
          SkirtInput(waist: waist, hip: hip, length: length!),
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
          'কোমর ৩০", নিতম্ব ৪০", দৈর্ঘ্য ২২" হলে কোয়ার্টার কোমর ৮", '
          'কোয়ার্টার নিতম্ব ১১", এ-লাইন হেম ১৪" হয়।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'কোমর (Waist)',
          controller: _waistController,
          errorText: _waistError,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'নিতম্ব (Hip)',
          controller: _hipController,
          errorText: _hipError,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'স্কার্টের দৈর্ঘ্য (Length)',
          controller: _lengthController,
          errorText: _lengthError,
          onChanged: (_) => _recompute(),
        ),
        if (_draft != null) ...[
          const SizedBox(height: 8),
          SkirtDrawing(
            quarterWaist: _draft!.quarterWaist,
            quarterHip: _draft!.quarterHip,
            aLineHem: _draft!.aLineHem,
            length: double.parse(_lengthController.text.trim()),
          ),
          const SizedBox(height: 8),
          ResultRow(
            label: 'কোয়ার্টার কোমর — কোমর ÷ ৪ + ০.৫',
            value: '${fmt(_draft!.quarterWaist)}"',
          ),
          ResultRow(
            label: 'কোয়ার্টার নিতম্ব — নিতম্ব ÷ ৪ + ১',
            value: '${fmt(_draft!.quarterHip)}"',
          ),
          ResultRow(
            label: 'এ-লাইন হেম — কোয়ার্টার নিতম্ব + ৩',
            value: '${fmt(_draft!.aLineHem)}"',
          ),
          ResultRow(
            label: 'ডার্ট মোট (২টি ডার্টে ${fmt(_draft!.dartEach)}" করে)',
            value: '${fmt(_draft!.dartIntake)}"',
          ),
          ResultRow(
            label: 'স্কার্টের ক্ষেত্রফল',
            value:
                '${fmt(skirtArea(double.parse(_lengthController.text.trim()), _draft!.quarterWaist, _draft!.aLineHem))} বর্গ ইঞ্চি',
          ),
        ],
      ],
    );
  }
}

/// সঙ্কোচন (Shrinkage) ক্যালকুলেটর — তৈরি মাপ পেতে কত লম্বা কাটতে হবে।
class ShrinkageCalculatorSection extends StatefulWidget {
  const ShrinkageCalculatorSection({super.key});

  @override
  State<ShrinkageCalculatorSection> createState() =>
      _ShrinkageCalculatorSectionState();
}

class _ShrinkageCalculatorSectionState
    extends State<ShrinkageCalculatorSection> {
  final TextEditingController _finishedController =
      TextEditingController(text: '30');
  final TextEditingController _shrinkageController =
      TextEditingController(text: '3');
  double? _cutLength;
  String? _finishedError;
  String? _shrinkageError;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _finishedController.dispose();
    _shrinkageController.dispose();
    super.dispose();
  }

  void _recompute() {
    final finished = double.tryParse(_finishedController.text.trim());
    final shrinkage = double.tryParse(_shrinkageController.text.trim());
    setState(() {
      _finishedError = finished == null
          ? 'তৈরি দৈর্ঘ্য সংখ্যায় লিখুন।'
          : (finished <= 0
              ? 'তৈরি দৈর্ঘ্য ০-এর বেশি হতে হবে।'
              : null);
      _shrinkageError = shrinkage == null
          ? 'সঙ্কোচনের হার সংখ্যায় লিখুন।'
          : (shrinkage < 0 || shrinkage >= 100
              ? 'সঙ্কোচনের হার ০ থেকে ১০০-এর মধ্যে হতে হবে।'
              : null);
      if (_finishedError == null && _shrinkageError == null) {
        _cutLength = cutLengthWithShrinkage(finished!, shrinkage!);
      } else {
        _cutLength = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'সুতি কাপড়ে সঙ্কোচন ৩–৫%, পলিয়েস্টারে ০–১%। তৈরি ৩০", সঙ্কোচন ৩% '
          'হলে কাটতে হবে ৩০.৯৩"।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'তৈরি দৈর্ঘ্য (Finished Length)',
          controller: _finishedController,
          errorText: _finishedError,
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _shrinkageController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'সঙ্কোচনের হার (Shrinkage)',
            suffixText: '%',
            errorText: _shrinkageError,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => _recompute(),
        ),
        if (_cutLength != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'কাটতে হবে — তৈরি ÷ (১ − সঙ্কোচন%)',
            value: '${fmt(_cutLength!)}"',
          ),
        ],
      ],
    );
  }
}

/// প্লিট ও গ্যাদার ক্যালকুলেটর — তৈরি প্রস্থের জন্য কত কাপড় লাগবে।
class PleatCalculatorSection extends StatefulWidget {
  const PleatCalculatorSection({super.key});

  @override
  State<PleatCalculatorSection> createState() =>
      _PleatCalculatorSectionState();
}

class _PleatCalculatorSectionState extends State<PleatCalculatorSection> {
  final TextEditingController _widthController =
      TextEditingController(text: '20');
  PleatType _type = PleatType.knife;
  double? _needed;
  String? _widthError;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _widthController.dispose();
    super.dispose();
  }

  void _recompute() {
    final width = double.tryParse(_widthController.text.trim());
    setState(() {
      _widthError = width == null
          ? 'তৈরি প্রস্থ সংখ্যায় লিখুন।'
          : (width <= 0 ? 'তৈরি প্রস্থ ০-এর বেশি হতে হবে।' : null);
      if (_widthError == null) {
        _needed = pleatFabricNeeded(width!, _type);
      } else {
        _needed = null;
      }
    });
  }

  String get _typeLabel => switch (_type) {
    PleatType.knife => 'নাইফ প্লিট — তৈরি প্রস্থ × ৩',
    PleatType.box => 'বক্স প্লিট — তৈরি প্রস্থ × ৩',
    PleatType.gather => 'গ্যাদার — তৈরি প্রস্থ × ২.৫',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'তৈরি প্রস্থ ২০" হলে নাইফ বা বক্স প্লিটে ৬০", গ্যাদারে ৫০" কাপড় লাগে।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<PleatType>(
          initialValue: _type,
          decoration: const InputDecoration(
            labelText: 'প্লিটের ধরন',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: PleatType.knife,
              child: Text('নাইফ প্লিট (Knife Pleat)'),
            ),
            DropdownMenuItem(
              value: PleatType.box,
              child: Text('বক্স প্লিট (Box Pleat)'),
            ),
            DropdownMenuItem(
              value: PleatType.gather,
              child: Text('গ্যাদার (Gather)'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _type = value;
                _recompute();
              });
            }
          },
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'তৈরি প্রস্থ (Finished Width)',
          controller: _widthController,
          errorText: _widthError,
          onChanged: (_) => _recompute(),
        ),
        if (_needed != null) ...[
          const SizedBox(height: 8),
          ResultRow(label: _typeLabel, value: '${fmt(_needed!)}"'),
        ],
      ],
    );
  }
}

/// মার্কার এফিশিয়েন্সি ক্যালকুলেটর — কাপড়ের কত শতাংশ ব্যবহার হলো।
class MarkerCalculatorSection extends StatefulWidget {
  const MarkerCalculatorSection({super.key});

  @override
  State<MarkerCalculatorSection> createState() =>
      _MarkerCalculatorSectionState();
}

class _MarkerCalculatorSectionState extends State<MarkerCalculatorSection> {
  final TextEditingController _patternController =
      TextEditingController(text: '1200');
  final TextEditingController _markerController =
      TextEditingController(text: '1500');
  double? _efficiency;
  String? _patternError;
  String? _markerError;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _patternController.dispose();
    _markerController.dispose();
    super.dispose();
  }

  void _recompute() {
    final pattern = double.tryParse(_patternController.text.trim());
    final marker = double.tryParse(_markerController.text.trim());
    setState(() {
      _patternError = pattern == null
          ? 'প্যাটার্নের ক্ষেত্রফল সংখ্যায় লিখুন।'
          : (pattern <= 0 ? 'ক্ষেত্রফল ০-এর বেশি হতে হবে।' : null);
      _markerError = marker == null
          ? 'মার্কারের ক্ষেত্রফল সংখ্যায় লিখুন।'
          : (marker <= 0 ? 'ক্ষেত্রফল ০-এর বেশি হতে হবে।' : null);
      if (_patternError == null &&
          _markerError == null &&
          pattern! <= marker!) {
        _efficiency = markerEfficiency(pattern, marker);
      } else {
        _efficiency = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'টুকরো ১২০০, মার্কার ১৫০০ হলে এফিশিয়েন্সি ৮০% — বাকি ২০% কাপড় নষ্ট।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _patternController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'প্যাটার্নের মোট ক্ষেত্রফল',
            suffixText: 'বর্গ ইঞ্চি',
            errorText: _patternError,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => _recompute(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _markerController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'মার্কারের ক্ষেত্রফল',
            suffixText: 'বর্গ ইঞ্চি',
            errorText: _markerError,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => _recompute(),
        ),
        if (_efficiency != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'মার্কার এফিশিয়েন্সি',
            value: '${fmt(_efficiency!)}%',
          ),
          ResultRow(
            label: 'নষ্ট কাপড়',
            value: '${fmt(100 - _efficiency!)}%',
          ),
        ],
      ],
    );
  }
}

/// কলার ও হাতার ভ্যারিয়েশন ক্যালকুলেটর — ধরন বদলে হিসাব দেখায়।
class VariationCalculatorSection extends StatefulWidget {
  const VariationCalculatorSection({super.key});

  @override
  State<VariationCalculatorSection> createState() =>
      _VariationCalculatorSectionState();
}

class _VariationCalculatorSectionState
    extends State<VariationCalculatorSection> {
  final TextEditingController _neckController =
      TextEditingController(text: '15');
  final TextEditingController _armholeController =
      TextEditingController(text: '18');
  CollarType _collarType = CollarType.shirt;
  SleeveType _sleeveType = SleeveType.basic;
  CollarDraft? _collar;
  SleeveVariation? _sleeve;
  String? _neckError;
  String? _armholeError;

  @override
  void initState() {
    super.initState();
    _recompute();
  }

  @override
  void dispose() {
    _neckController.dispose();
    _armholeController.dispose();
    super.dispose();
  }

  void _recompute() {
    final neck = double.tryParse(_neckController.text.trim());
    final armhole = double.tryParse(_armholeController.text.trim());
    setState(() {
      _neckError = neck == null
          ? 'গলার মাপ সংখ্যায় লিখুন।'
          : validateMeasurement('neck', neck);
      _armholeError = armhole == null
          ? 'আর্মহোলের পরিধি সংখ্যায় লিখুন।'
          : validateMeasurement('armholeCirc', armhole);
      _collar = _neckError == null
          ? calculateCollar(neck!, _collarType)
          : null;
      _sleeve = _armholeError == null
          ? calculateSleeveVariation(armhole!, _sleeveType)
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'গলা ১৫" হলে শার্ট কলার ১৬" × ৩.৫", পিটার প্যান ১৬" × ২", '
          'স্ট্যান্ড ১৫.৫" × ১.৫"। আর্মহোল ১৮" হলে পাফ হাতার ক্যাপ ৬", '
          'প্রস্থ ১৩"।',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<CollarType>(
          initialValue: _collarType,
          decoration: const InputDecoration(
            labelText: 'কলারের ধরন',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: CollarType.shirt,
              child: Text('শার্ট কলার'),
            ),
            DropdownMenuItem(
              value: CollarType.peterPan,
              child: Text('পিটার প্যান কলার'),
            ),
            DropdownMenuItem(
              value: CollarType.stand,
              child: Text('স্ট্যান্ড / ম্যান্ডারিন কলার'),
            ),
            DropdownMenuItem(
              value: CollarType.shawl,
              child: Text('শাল কলার'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _collarType = value;
                _recompute();
              });
            }
          },
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'গলা (Neck)',
          controller: _neckController,
          errorText: _neckError,
          onChanged: (_) => _recompute(),
        ),
        if (_collar != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'কলারের দৈর্ঘ্য',
            value: '${fmt(_collar!.length)}"',
          ),
          ResultRow(
            label: 'কলারের প্রস্থ / উচ্চতা',
            value: '${fmt(_collar!.width)}"',
          ),
        ],
        const SizedBox(height: 16),
        DropdownButtonFormField<SleeveType>(
          initialValue: _sleeveType,
          decoration: const InputDecoration(
            labelText: 'হাতার ধরন',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: SleeveType.basic,
              child: Text('সাধারণ হাতা'),
            ),
            DropdownMenuItem(
              value: SleeveType.puff,
              child: Text('পাফ হাতা'),
            ),
            DropdownMenuItem(
              value: SleeveType.bell,
              child: Text('বেল হাতা'),
            ),
            DropdownMenuItem(
              value: SleeveType.raglan,
              child: Text('রাগলান হাতা'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _sleeveType = value;
                _recompute();
              });
            }
          },
        ),
        const SizedBox(height: 12),
        InchField(
          label: 'আর্মহোলের পরিধি (Armhole Circ)',
          controller: _armholeController,
          errorText: _armholeError,
          onChanged: (_) => _recompute(),
        ),
        if (_sleeve != null) ...[
          const SizedBox(height: 8),
          ResultRow(
            label: 'ক্যাপের উচ্চতা',
            value: '${fmt(_sleeve!.capHeight)}"',
          ),
          ResultRow(
            label: 'হাতার প্রস্থ (বাইসেপ)',
            value: '${fmt(_sleeve!.sleeveWidth)}"',
          ),
          ResultRow(
            label: 'কাফের প্রস্থ',
            value: '${fmt(_sleeve!.cuffWidth)}"',
          ),
        ],
      ],
    );
  }
}

/// অ্যাডভান্সড গ্রেডিং (Point Grading) — পয়েন্টের টেবিল দেখায়।
class AdvancedGradingSection extends StatelessWidget {
  const AdvancedGradingSection({super.key});

  @override
  Widget build(BuildContext context) {
    const sizes = ['S', 'M', 'L', 'XL', 'XXL'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Table(
          border: TableBorder.all(color: Colors.grey),
          children: [
            const TableRow(
              decoration: BoxDecoration(color: Color(0xFFE3EBFB)),
              children: [
                _Cell('সাইজ', bold: true),
                _Cell('গলার প্রস্থ', bold: true),
                _Cell('কাঁধ', bold: true),
                _Cell('আর্মহোলের গভীরতা', bold: true),
                _Cell('পেছনের দৈর্ঘ্য', bold: true),
              ],
            ),
            for (final size in sizes)
              TableRow(
                decoration: size == 'M'
                    ? const BoxDecoration(color: Color(0xFFF0EDE6))
                    : null,
                children: [
                  _Cell(size, bold: true),
                  _Cell(
                    '${fmt(gradeAdvanced(advancedBaseM, size).neckWidth)}"',
                  ),
                  _Cell(
                    '${fmt(gradeAdvanced(advancedBaseM, size).shoulderLength)}"',
                  ),
                  _Cell(
                    '${fmt(gradeAdvanced(advancedBaseM, size).armholeDepth)}"',
                  ),
                  _Cell(
                    '${fmt(gradeAdvanced(advancedBaseM, size).backLength)}"',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String text;
  final bool bold;

  const _Cell(this.text, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: bold ? FontWeight.bold : null),
      ),
    );
  }
}

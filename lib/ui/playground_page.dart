import 'package:flutter/material.dart';

import '../core/bodice.dart';
import '../core/hands_on.dart';
import '../theme.dart';
import 'bodice_painter.dart';

/// মাপ বদলে দেখো (Measurement Playground) — v1.8.0 হাতে-কলমে মোড।
///
/// স্লাইডারে মাপ বদলালে বডিসের ছবি আর সংখ্যাগুলো সঙ্গে সঙ্গে
/// বদলে যায় — কোন মাপ বদলালে প্যাটার্নের কোথায় কী হয়, সেটা
/// চোখে দেখে শেখা। শুরুটা লেভেল ৩-এর মাপ থেকে (বুক ৩৮,
/// কোমর ৩০, নিতম্ব ৪০, পেছনের দৈর্ঘ্য ১৬)।
class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage({super.key});

  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage> {
  double _chest = handsOnBodiceInput.chest;
  double _waist = handsOnBodiceInput.waist;
  double _hip = handsOnBodiceInput.hip;
  double _backLength = handsOnBodiceInput.backLength;
  double _sleeveLength = 24;

  BodiceInput get _input => BodiceInput(
    chest: _chest,
    waist: _waist,
    hip: _hip,
    backLength: _backLength,
    shoulder: handsOnBodiceInput.shoulder,
    neck: handsOnBodiceInput.neck,
  );

  void _reset() {
    setState(() {
      _chest = handsOnBodiceInput.chest;
      _waist = handsOnBodiceInput.waist;
      _hip = handsOnBodiceInput.hip;
      _backLength = handsOnBodiceInput.backLength;
      _sleeveLength = 24;
    });
  }

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final readout = playgroundReadout(input, sleeveLength: _sleeveLength);
    final draft = readout.draft;
    final notes = playgroundChangeNotes(handsOnBodiceInput, input);

    return Scaffold(
      appBar: AppBar(title: const Text('মাপ বদলে দেখো')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'স্লাইডার নাড়িয়ে মাপ বদলাও — বডিসের ছবি আর '
            'সংখ্যাগুলো সঙ্গে সঙ্গে বদলে যাবে। কোন মাপ বদলালে '
            'প্যাটার্নের কোথায় কী হয়, চোখে দেখে শেখো।',
            style: TextStyle(fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 4),
          const Text(
            'কাঁধ 5" আর গলা 15" স্থির রাখা হয়েছে।',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          BodiceDrawing(draft: draft, backLength: _backLength),
          const SizedBox(height: 12),
          _slider(
            label: 'বুক (Chest)',
            value: _chest,
            min: 32,
            max: 48,
            onChanged: (v) => setState(() => _chest = v),
          ),
          _slider(
            label: 'কোমর (Waist)',
            value: _waist,
            min: 24,
            max: 42,
            onChanged: (v) => setState(() => _waist = v),
          ),
          _slider(
            label: 'নিতম্ব (Hip)',
            value: _hip,
            min: 34,
            max: 50,
            onChanged: (v) => setState(() => _hip = v),
          ),
          _slider(
            label: 'পেছনের দৈর্ঘ্য (Back Length)',
            value: _backLength,
            min: 13,
            max: 19,
            onChanged: (v) => setState(() => _backLength = v),
          ),
          _slider(
            label: 'হাতার দৈর্ঘ্য (Sleeve Length)',
            value: _sleeveLength,
            min: 8,
            max: 26,
            onChanged: (v) => setState(() => _sleeveLength = v),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
            label: const Text('আগের মাপে ফিরো'),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'বডিসের সংখ্যা',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.cobalt,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _numberRow('অর্ধ-বুক', draft.halfBust),
                  _numberRow('অর্ধ-কোমর', draft.halfWaist),
                  _numberRow('অর্ধ-নিতম্ব', draft.halfHip),
                  _numberRow('আর্মহোল গভীরতা', draft.armholeDepth),
                  _numberRow(
                    'কোমরের চাপ (Suppression)',
                    draft.waistSuppression,
                  ),
                  _numberRow('গলার প্রস্থ', draft.neckWidth),
                  _numberRow('সামনের গলার গভীরতা', draft.frontNeckDepth),
                  const Divider(height: 24),
                  const Text(
                    'হাতার সংখ্যা',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.cobalt,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _numberRow(
                    'আর্মহোলের পরিধি (আনুমানিক)',
                    readout.armholeCircEstimate,
                  ),
                  _numberRow('ক্যাপের উচ্চতা', readout.sleeve.capHeight),
                  _numberRow('হাতার প্রস্থ', readout.sleeve.sleeveWidth),
                  _numberRow('কাফ', readout.sleeve.cuffWidth),
                  _numberRow('হাতার দৈর্ঘ্য', _sleeveLength),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'কী বদলালো আর কেন',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.cobalt,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (notes.isEmpty)
                    const Text(
                      'স্লাইডার নাড়িয়ে মাপ বদলাও — প্যাটার্নটা '
                      'কীভাবে বদলায় দেখো।',
                      style: TextStyle(fontSize: 15, height: 1.6),
                    )
                  else
                    for (final note in notes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '•  ',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.vermilion,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                note,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Text(
              fmtInch(value),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.cobalt,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: ((max - min) * 2).round(),
          label: fmtInch(value),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _numberRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
          Text(
            fmtInch(value),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

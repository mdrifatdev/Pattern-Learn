import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/data/glossary.dart';
import 'package:patternlearn/services/saved_patterns.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Glossary — শব্দকোষ', () {
    test('at least 60 terms', () {
      expect(glossaryEntries.length, greaterThanOrEqualTo(60));
    });

    test('v1.2.0: at least 100 terms — নতুন অ্যাডভান্সড ও CAD শব্দসহ', () {
      expect(glossaryEntries.length, greaterThanOrEqualTo(100));
    });

    test('v1.2.0: নতুন CAD ও অ্যাডভান্সড শব্দ খুঁজে পাওয়া যায়', () {
      expect(
        searchGlossary('Tech Pack').any((e) => e.en == 'Tech Pack'),
        isTrue,
      );
      expect(
        searchGlossary('Grade Rule Table').any((e) => e.en == 'Grade Rule Table'),
        isTrue,
      );
      expect(
        searchGlossary('Dart Manipulation')
            .any((e) => e.en == 'Dart Manipulation'),
        isTrue,
      );
      expect(
        searchGlossary('A-line Skirt').any((e) => e.en == 'A-line Skirt'),
        isTrue,
      );
    });

    test('no duplicate English terms', () {
      final seen = <String>{};
      for (final entry in glossaryEntries) {
        expect(
          seen.add(entry.en.toLowerCase()),
          isTrue,
          reason: 'Duplicate English term: ${entry.en}',
        );
      }
    });

    test('every entry has a Bangla name, meaning and usage', () {
      for (final entry in glossaryEntries) {
        expect(entry.bn.trim(), isNotEmpty);
        expect(entry.en.trim(), isNotEmpty);
        expect(entry.meaning.trim(), isNotEmpty);
        expect(entry.usedIn.trim(), isNotEmpty);
        expect(
          glossaryCategories.contains(entry.category),
          isTrue,
          reason: 'Unknown category ${entry.category} for ${entry.en}',
        );
      }
    });

    test('search finds by English term', () {
      final results = searchGlossary('seam');
      expect(results, isNotEmpty);
      expect(
        results.any((e) => e.en.toLowerCase().contains('seam')),
        isTrue,
      );
    });

    test('search finds by Bangla word', () {
      final results = searchGlossary('সিম');
      expect(results, isNotEmpty);
      expect(results.any((e) => e.bn.contains('সিম')), isTrue);
    });

    test('search finds inside the meaning text', () {
      final results = searchGlossary('ডিএক্সএফ');
      expect(results, isNotEmpty);
    });

    test('empty query returns all entries', () {
      expect(searchGlossary(''), hasLength(glossaryEntries.length));
    });

    test('seam lesson terms are present', () {
      for (final term in ['Seam', 'Seam Allowance', 'Topstitch']) {
        expect(
          glossaryEntries.any((e) => e.en == term),
          isTrue,
          reason: 'Missing glossary term: $term',
        );
      }
    });

    test('garment part terms are present', () {
      for (final term in ['Collar', 'Waistband', 'Placket', 'Cuff']) {
        expect(
          glossaryEntries.any((e) => e.en == term),
          isTrue,
          reason: 'Missing glossary term: $term',
        );
      }
    });

    test('CAD terms are present', () {
      for (final term in ['CAD', 'DXF', 'Marker']) {
        expect(
          glossaryEntries.any((e) => e.en == term),
          isTrue,
          reason: 'Missing glossary term: $term',
        );
      }
    });
  });

  group('SavedPatternStore — সংরক্ষিত প্যাটার্ন', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('save then load returns the pattern', () async {
      final store = SavedPatternStore();
      await store.save(
        const SavedPattern(
          name: 'আমার শার্ট',
          garment: 'শার্ট',
          measurements: {'chest': 38, 'waist': 30},
          summary: 'বুক 38", কোমর 30"।',
        ),
      );
      final all = await store.loadAll();
      expect(all, hasLength(1));
      expect(all.first.name, 'আমার শার্ট');
      expect(all.first.measurements['chest'], 38);
    });

    test('deleteAt removes only that pattern', () async {
      final store = SavedPatternStore();
      await store.save(
        const SavedPattern(
          name: 'এক',
          garment: 'শার্ট',
          measurements: {},
          summary: 'এক',
        ),
      );
      await store.save(
        const SavedPattern(
          name: 'দুই',
          garment: 'প্যান্ট',
          measurements: {},
          summary: 'দুই',
        ),
      );
      await store.deleteAt(0);
      final all = await store.loadAll();
      expect(all, hasLength(1));
      expect(all.first.name, 'দুই');
    });

    test('loadAll on empty store returns empty list', () async {
      final store = SavedPatternStore();
      expect(await store.loadAll(), isEmpty);
    });
  });
}

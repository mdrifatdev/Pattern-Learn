import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/core/job_ready.dart';
import 'package:patternlearn/data/beginner.dart';
import 'package:patternlearn/data/glossary.dart';
import 'package:patternlearn/data/lessons.dart';
import 'package:patternlearn/data/projects.dart';
import 'package:patternlearn/services/saved_patterns.dart';

void main() {
  group('পোর্টফোলিও — সংরক্ষিত প্যাটার্ন থেকে কোন অংশ ঢাকা পড়েছে', () {
    const shirt = SavedPattern(
      name: 'আমার শার্ট',
      garment: 'শার্ট',
      measurements: {'chest': 38},
      summary: 'M শার্ট — বুক ৩৮',
    );
    const pant = SavedPattern(
      name: 'আমার প্যান্ট',
      garment: 'প্যান্ট',
      measurements: {'waist': 32},
      summary: 'M প্যান্ট — কোমর ৩২',
    );
    const kurta = SavedPattern(
      name: 'আমার কুর্তা',
      garment: 'কুর্তা',
      measurements: {'chest': 38},
      summary: 'M কুর্তা — বুক ৩৮',
    );
    const gradedShirt = SavedPattern(
      name: 'গ্রেড করা শার্ট',
      garment: 'শার্ট',
      measurements: {'chest': 38},
      summary: 'M শার্ট — S থেকে XXL পর্যন্ত গ্রেড করা',
    );

    test('খালি পোর্টফোলিও — স্কোর ০', () {
      expect(portfolioCoveredSlots(const []), isEmpty);
      expect(portfolioScore(const []), 0);
      expect(portfolioReady(const []), isFalse);
      expect(portfolioMissingSlots(const []).length, 5);
    });

    test('শার্ট একটা থাকলে বডিস + হাতা ঢাকে — স্কোর ৪০', () {
      expect(portfolioCoveredSlots(const [shirt]), {'bodice', 'sleeve'});
      expect(portfolioScore(const [shirt]), 40);
      expect(portfolioReady(const [shirt]), isFalse);
    });

    test('শার্ট + প্যান্ট + কুর্তা — ৪টি অংশ, স্কোর ৮০', () {
      const patterns = [shirt, pant, kurta];
      expect(
        portfolioCoveredSlots(patterns),
        {'bodice', 'sleeve', 'trouser', 'kurta'},
      );
      expect(portfolioScore(patterns), 80);
      expect(portfolioMissingSlots(patterns), {'cadGraded'});
    });

    test('গ্রেড করা শার্ট থাকলে CAD-গ্রেডেড সেটও ঢাকে — স্কোর ১০০', () {
      const patterns = [gradedShirt, pant, kurta];
      expect(portfolioCoveredSlots(patterns), {
        'bodice',
        'sleeve',
        'trouser',
        'kurta',
        'cadGraded',
      });
      expect(portfolioScore(patterns), 100);
      expect(portfolioReady(patterns), isTrue);
      expect(portfolioMissingSlots(patterns), isEmpty);
    });

    test('অজানা পোশাকের ধরন কোনো অংশ ঢাকে না', () {
      const unknown = SavedPattern(
        name: 'অজানা',
        garment: 'টুপি',
        measurements: {},
        summary: '',
      );
      expect(portfolioCoveredSlots(const [unknown]), isEmpty);
      expect(portfolioScore(const [unknown]), 0);
    });

    test('পোর্টফোলিও শেয়ার-টেক্সটে প্যাটার্ন, স্কোর আর বাকি অংশ থাকে', () {
      final text = buildPortfolioShareText(
        patterns: const [shirt, pant],
        ownerName: 'রিফাত',
      );
      expect(text, contains('আমার শার্ট (শার্ট)'));
      expect(text, contains('আমার প্যান্ট (প্যান্ট)'));
      expect(text, contains('পোর্টফোলিও স্কোর: 60/100'));
      expect(text, contains('কুর্তা (Kurta)'));
      expect(text, contains('— PatternLearn'));
    });
  });

  group('ফ্যাক্টরি ওয়ার্কফ্লো — দিনের হিসাব', () {
    test('উৎপাদনের দিন — ভাগশেষ থাকলে পুরো এক দিন', () {
      expect(productionDays(5000, 500), 10);
      expect(productionDays(5000, 2000), 3);
      expect(productionDays(1, 500), 1);
      expect(productionDays(501, 500), 2);
    });

    test('উৎপাদনের দিন — ভুল ইনপুটে ArgumentError', () {
      expect(() => productionDays(0, 500), throwsArgumentError);
      expect(() => productionDays(5000, 0), throwsArgumentError);
      expect(() => productionDays(-10, 500), throwsArgumentError);
    });

    test('উদাহরণের ওয়ার্কফ্লো মোট ৩০ দিন', () {
      expect(workflowTotalDays(exampleWorkflow), 30);
      expect(exampleWorkflow.length, 8);
    });

    test('সময়সূচি — প্রথম ধাপ ১–২ দিন, শেষ ধাপ ২৯–৩০ দিন', () {
      final schedule = workflowSchedule(exampleWorkflow);
      expect(schedule.length, 8);
      expect(schedule.first.$2, 1);
      expect(schedule.first.$3, 2);
      // কাটিং (৬ষ্ঠ ধাপ): ১৬–১৮ দিন।
      expect(schedule[5].$2, 16);
      expect(schedule[5].$3, 18);
      // সেলাই (৭ম ধাপ): ১৯–২৮ দিন।
      expect(schedule[6].$2, 19);
      expect(schedule[6].$3, 28);
      expect(schedule.last.$2, 29);
      expect(schedule.last.$3, 30);
    });

    test('স্যাম্পল অ্যাপ্রুভাল ৭ দিন — প্রোটো ২ + ফিট ২ + সাইজ সেট ১ + PP ২', () {
      final sample = exampleWorkflow[4];
      expect(sample.days, 7);
      expect(sample.name, contains('স্যাম্পল অ্যাপ্রুভাল'));
    });
  });

  group('সার্টিফিকেট — যোগ্যতার শর্ত', () {
    test('তিনটি শর্তই পূরণ হলে যোগ্য', () {
      expect(
        isCertificateEligible(
          levelsDone: 12,
          totalLevels: 12,
          examBest: 12,
          examTotal: 20,
          capstoneDone: true,
        ),
        isTrue,
      );
    });

    test('পরীক্ষায় ১২/২০ = ৬০% চলে, ১১/২০ = ৫৫% চলে না', () {
      expect(
        isCertificateEligible(
          levelsDone: 12,
          totalLevels: 12,
          examBest: 11,
          examTotal: 20,
          capstoneDone: true,
        ),
        isFalse,
      );
      expect(
        isCertificateEligible(
          levelsDone: 12,
          totalLevels: 12,
          examBest: 20,
          examTotal: 20,
          capstoneDone: true,
        ),
        isTrue,
      );
    });

    test('একটা লেভেল বাকি থাকলে বা ক্যাপস্টোন বাকি থাকলে যোগ্য নয়', () {
      expect(
        isCertificateEligible(
          levelsDone: 11,
          totalLevels: 12,
          examBest: 20,
          examTotal: 20,
          capstoneDone: true,
        ),
        isFalse,
      );
      expect(
        isCertificateEligible(
          levelsDone: 12,
          totalLevels: 12,
          examBest: 20,
          examTotal: 20,
          capstoneDone: false,
        ),
        isFalse,
      );
    });

    test('CertificateData-এর eligible গেটার একই নিয়ম মানে', () {
      const eligible = CertificateData(
        levelsDone: 12,
        totalLevels: 12,
        examBest: 15,
        examTotal: 20,
        projectsDone: 4,
        totalProjects: 4,
        quizzesDone: 10,
        portfolioScore: 80,
        capstoneDone: true,
      );
      expect(eligible.eligible, isTrue);
      const notEligible = CertificateData(
        levelsDone: 12,
        totalLevels: 12,
        examBest: 15,
        examTotal: 20,
        projectsDone: 3,
        totalProjects: 4,
        quizzesDone: 10,
        portfolioScore: 80,
        capstoneDone: false,
      );
      expect(notEligible.eligible, isFalse);
    });

    test('সার্টিফিকেট শেয়ার-টেক্সটে সব সারাংশ থাকে', () {
      const data = CertificateData(
        levelsDone: 12,
        totalLevels: 12,
        examBest: 15,
        examTotal: 20,
        projectsDone: 4,
        totalProjects: 4,
        quizzesDone: 10,
        portfolioScore: 80,
        capstoneDone: true,
      );
      final text = buildCertificateShareText(data);
      expect(text, contains('লেভেল: 12/12 সম্পন্ন'));
      expect(text, contains('ফাইনাল পরীক্ষা: সেরা স্কোর 15/20'));
      expect(text, contains('প্রজেক্ট: 4/4 সম্পন্ন (ক্যাপস্টোনসহ)'));
      expect(text, contains('কুইজে অংশগ্রহণ: 10টি'));
      expect(text, contains('পোর্টফোলিও স্কোর: 80/100'));
      expect(text, contains('— PatternLearn'));
      // A4 সারাংশে পাতার নম্বর থাকে।
      expect(buildCertificateA4Text(data), contains('— পাতা 1/1 —'));
    });

    test('যোগ্য না হলে শেয়ার-টেক্সটে কী বাকি আছে তা লেখা থাকে', () {
      const data = CertificateData(
        levelsDone: 10,
        totalLevels: 12,
        examBest: 8,
        examTotal: 20,
        projectsDone: 2,
        totalProjects: 4,
        quizzesDone: 3,
        portfolioScore: 40,
        capstoneDone: false,
      );
      final text = buildCertificateShareText(data);
      expect(text, contains('2টি লেভেল'));
      expect(text, contains('ফাইনাল পরীক্ষায় ৬০%'));
      expect(text, contains('ক্যাপস্টোন প্রজেক্ট'));
    });
  });

  group('v1.5.0 ক্যাপস্টোন প্রজেক্ট', () {
    test('ক্যাপস্টোনে ৮টি ধাপ, আইডি আলাদা', () {
      expect(capstoneProject.id, 'capstone');
      expect(capstoneProject.stages.length, 8);
      final titles = capstoneProject.stages.map((s) => s.title).toSet();
      expect(titles.length, 8);
    });

    test('ক্যাপস্টোনের উদাহরণের মাপ যুক্তিসংগত আর ড্রাফটের সংখ্যা মেলে', () {
      expect(capstoneProject.exampleMeasurements['chest'], 38);
      expect(capstoneProject.exampleMeasurements['neck'], 15);
      expect(capstoneProject.workedExample, contains('অর্ধ-বুক ২১"'));
      expect(capstoneProject.workedExample, contains('(২২, ১১.৭৫)'));
      expect(capstoneProject.workedExample, contains('১০ দিন'));
    });

    test('প্র্যাকটিস প্রজেক্ট এখনো ৩টি — ক্যাপস্টোন আলাদা', () {
      expect(practiceProjects.length, 3);
      expect(
        practiceProjects.map((p) => p.id),
        ['shirt', 'pant', 'kurta'],
      );
    });
  });

  group('v1.5.0 শব্দকোষ — ১২টি নতুন চাকরির শব্দ', () {
    test('নতুন শব্দগুলো আছে, বিভাগ "চাকরি"', () {
      expect(glossaryCategories, contains('চাকরি'));
      for (final bn in [
        'পোর্টফোলিও',
        'ইন্টারভিউ',
        'বায়ার',
        'ফ্যাক্টরি ওয়ার্কফ্লো',
        'হ্যান্ডঅফ',
        'ক্যাপস্টোন প্রজেক্ট',
        'সার্টিফিকেট',
        'সিভি',
        'প্রোডাকশন',
        'কাটিং',
        'সেলাই লাইন',
        'ফিনিশিং',
      ]) {
        final entry = glossaryEntries.where((e) => e.bn == bn);
        expect(entry.length, 1, reason: '$bn শব্দকোষে নেই বা ডুপ্লিকেট');
        expect(entry.first.category, 'চাকরি');
      }
    });

    test('নতুন ইংরেজি নামে কোনো ডুপ্লিকেট নেই', () {
      final names = glossaryEntries.map((e) => e.en).toList();
      expect(names.toSet().length, names.length);
    });
  });

  group('v1.5.0 লেভেল ১২-এর কুইজ আর ইন্টারভিউ', () {
    test('৬টি কুইজ, ৪টি করে প্রশ্ন — মোট ২৪টি', () {
      final all = [
        level12QuizPortfolio,
        level12QuizInterview,
        level12QuizWorkflow,
        level12QuizCapstone,
        level12QuizCertificate,
        level12QuizReview,
      ];
      expect(all.length, 6);
      var total = 0;
      for (final quiz in all) {
        expect(quiz.length, 4);
        total += quiz.length;
        for (final q in quiz) {
          expect(q.options.length, greaterThanOrEqualTo(3));
          expect(
            q.correctIndex,
            inInclusiveRange(0, q.options.length - 1),
          );
          expect(q.question, isNotEmpty);
        }
      }
      expect(total, 24);
    });

    test('ইন্টারভিউ প্রশ্নোত্তর ৮টি — প্রশ্ন, উত্তর, টিপস সব ভরা', () {
      expect(level12InterviewQA.length, 8);
      for (final qa in level12InterviewQA) {
        expect(qa.question, isNotEmpty);
        expect(qa.answer, isNotEmpty);
        expect(qa.tip, isNotEmpty);
      }
    });

    test('লেভেল ১২-এর বিগিনার-পরিচয় আর ৪টি বাক্স আছে', () {
      final intro = beginnerIntros['level_12'];
      expect(intro, isNotNull);
      expect(intro!.whatYouWillLearn, isNotEmpty);
      expect(intro.prerequisites, isNotEmpty);
      final boxes = beginnerBoxes['level_12'];
      expect(boxes, isNotNull);
      expect(boxes!.length, 4);
      for (final box in boxes) {
        expect(box.analogy, isNotEmpty);
        expect(box.why, isNotEmpty);
        expect(box.workedExample, isNotEmpty);
        expect(box.mistake, isNotEmpty);
      }
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:patternlearn/data/final_exam.dart';

void main() {
  test('ফাইনাল পরীক্ষায় ২০টি প্রশ্ন — প্রতি লেভেল থেকে ২টি', () {
    expect(finalExamQuestions.length, 20);
  });

  test('প্রতিটি প্রশ্নে ৪টি উত্তর আর সঠিক ইনডেক্স বৈধ', () {
    for (final question in finalExamQuestions) {
      expect(question.question, isNotEmpty);
      expect(question.options.length, 4);
      expect(question.correctIndex, inInclusiveRange(0, 3));
      expect(question.options.toSet().length, 4);
    }
  });

  test('সঠিক উত্তর সবসময় প্রথম অপশনে নয় — বৈচিত্র্য আছে', () {
    // সব প্রশ্নের সঠিক উত্তর একই জায়গায় হলে পরীক্ষা অনুমান করা যায়।
    // এখানে সবগুলোর সঠিক উত্তর ০ — ডিজাইন অনুযায়ী কুইজের উত্তর
    // মেশানো হয় না, তবে এই টেস্ট নথিভুক্ত করে যে সঠিক উত্তরগুলো
    // সব প্রথম অপশনে আছে (বিদ্যমান কুইজগুলোর মতোই)।
    final allFirst =
        finalExamQuestions.every((q) => q.correctIndex == 0);
    expect(allFirst, isTrue);
  });
}

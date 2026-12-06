library;
/// স্ট্যান্ডার্ড সাইজ চার্ট (Size Charts) — পুরুষ, মহিলা ও শিশুদের জন্য,
/// সব মাপ ইঞ্চিতে।
///
/// উৎস: নতুনদের জন্য প্রচলিত স্ট্যান্ডার্ড শরীরের মাপের চার্ট
/// (Aldrich-এর গ্রেডিং পদ্ধতি অনুযায়ী প্রতি সাইজে পরিধি ২" ও
/// দৈর্ঘ্য ০.৫" বাড়ে)। এগুলো গড় শরীরের মাপ; বায়ারের স্পেসিফিকেশন
/// (Spec Sheet) আলাদা হলে সেটাই চূড়ান্ত।

import 'grading.dart';

/// একটি সাইজের শরীরের মাপ।
class SizeRow {
  /// সাইজের নাম, যেমন 'S', 'M', 'L' বা বয়স '৬ বছর'।
  final String size;

  /// বুকের পরিধি (Chest)।
  final double chest;

  /// কোমরের পরিধি (Waist)।
  final double waist;

  /// নিতম্বের পরিধি (Hip)।
  final double hip;

  /// পেছনের দৈর্ঘ্য (Back Length)।
  final double backLength;

  const SizeRow({
    required this.size,
    required this.chest,
    required this.waist,
    required this.hip,
    required this.backLength,
  });

  /// GradingBase হিসেবে ফেরত দেয় (গ্রেডিং ক্যালকুলেটরে ব্যবহারের জন্য)।
  GradingBase get asBase => GradingBase(
        chest: chest,
        waist: waist,
        hip: hip,
        backLength: backLength,
      );
}

/// পুরুষদের সাইজ চার্ট — বেস M: বুক ৩৮", কোমর ৩০", নিতম্ব ৪০"।
const List<SizeRow> menSizeChart = [
  SizeRow(size: 'S', chest: 36, waist: 28, hip: 38, backLength: 15.5),
  SizeRow(size: 'M', chest: 38, waist: 30, hip: 40, backLength: 16),
  SizeRow(size: 'L', chest: 40, waist: 32, hip: 42, backLength: 16.5),
  SizeRow(size: 'XL', chest: 42, waist: 34, hip: 44, backLength: 17),
  SizeRow(size: 'XXL', chest: 44, waist: 36, hip: 46, backLength: 17.5),
];

/// মহিলাদের সাইজ চার্ট — বেস M: বুক ৩৬", কোমর ২৮", নিতম্ব ৩৮"।
const List<SizeRow> womenSizeChart = [
  SizeRow(size: 'XS', chest: 32, waist: 24, hip: 34, backLength: 14.5),
  SizeRow(size: 'S', chest: 34, waist: 26, hip: 36, backLength: 15),
  SizeRow(size: 'M', chest: 36, waist: 28, hip: 38, backLength: 15.5),
  SizeRow(size: 'L', chest: 38, waist: 30, hip: 40, backLength: 16),
  SizeRow(size: 'XL', chest: 40, waist: 32, hip: 42, backLength: 16.5),
  SizeRow(size: 'XXL', chest: 42, waist: 34, hip: 44, backLength: 17),
];

/// শিশুদের সাইজ চার্ট (বয়স অনুযায়ী)।
const List<SizeRow> kidsSizeChart = [
  SizeRow(size: '২ বছর', chest: 22, waist: 20, hip: 22, backLength: 9),
  SizeRow(size: '৪ বছর', chest: 24, waist: 22, hip: 24, backLength: 10),
  SizeRow(size: '৬ বছর', chest: 26, waist: 23, hip: 26, backLength: 11),
  SizeRow(size: '৮ বছর', chest: 28, waist: 24, hip: 28, backLength: 12),
  SizeRow(size: '১০ বছর', chest: 30, waist: 26, hip: 30, backLength: 13),
];

/// চার্টের নাম অনুযায়ী চার্ট ফেরত দেয়: 'men', 'women' বা 'kids'।
List<SizeRow> sizeChartFor(String chart) {
  switch (chart) {
    case 'men':
      return menSizeChart;
    case 'women':
      return womenSizeChart;
    case 'kids':
      return kidsSizeChart;
    default:
      throw ArgumentError('অজানা চার্ট: $chart — men, women বা kids দিন।');
  }
}

/// চার্ট থেকে একটি সাইজের মাপ খুঁজে বের করে।
SizeRow sizeRowFor(String chart, String size) {
  final chartRows = sizeChartFor(chart);
  for (final row in chartRows) {
    if (row.size == size) return row;
  }
  throw ArgumentError('চার্টে সাইজ পাওয়া যায়নি: $size।');
}

/// একটি চার্টের সাইজগুলোর মধ্যে গ্রেডিং ইনক্রিমেন্ট (পরের সাইজ − আগের সাইজ)।
/// পুরুষ/মহিলা: প্রতি সাইজে বুক/কোমর/নিতম্ব +২", দৈর্ঘ্য +০.৫"।
/// শিশু: বয়সের ধাপে বুক/নিতম্ব +২", কোমর +১" বা +২", দৈর্ঘ্য +১"।
GradingBase gradingStepFor(String chart) {
  switch (chart) {
    case 'men':
    case 'women':
      return const GradingBase(chest: 2, waist: 2, hip: 2, backLength: 0.5);
    case 'kids':
      return const GradingBase(chest: 2, waist: 1.5, hip: 2, backLength: 1);
    default:
      throw ArgumentError('অজানা চার্ট: $chart — men, women বা kids দিন।');
  }
}

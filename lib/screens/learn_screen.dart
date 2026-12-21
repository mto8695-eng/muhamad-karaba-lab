import 'package:flutter/material.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  static const List<_LessonItem> _lessons = [
    _LessonItem(
      title: 'بازنەی Start / Stop و Latch (Holding)',
      summary:
          'دوگمەی STOP (NC) بە سەرەکی دەبەسترێت، START (NO) بە هاوتەریب لەگەڵ کۆنتاکتی یارمەتیدەری KM1 دادەنرێت بۆ مانەوەی کۆیل لە دۆخی کارادا.',
      tag: 'Classic Control',
    ),
    _LessonItem(
      title: 'پاراستنی ئۆڤەرلۆد (FR1) و RCD',
      summary:
          'FR1 ماتۆڕ دەپارێزێت لە زۆربوونی تەوژم؛ RCD (30mA) بە خێرایی بازنە دەبڕێت لە کاتی لێکەوتنی کارەبا بۆ زەوی.',
      tag: 'Safety',
    ),
    _LessonItem(
      title: 'بنەمای VFD (V/f Control)',
      summary:
          'گۆڕینی فریکوێنس لەگەڵ پاراستنی ڕێژەی ڤۆڵتیە بۆ کۆنتڕۆڵکردنی خێرایی ماتۆڕی سێ-فاز بەبێ شۆکی میکانیکی.',
      tag: 'Drives',
    ),
    _LessonItem(
      title: 'پشکنینی سەرەتایی سێت-ئەپ و سویچگیر',
      summary:
          'پێش چالاککردنی فیدەر یان ماتۆڕ، تێستکردنی کۆنتاکتەکان، دڵنیابوون لە نیوتڕاڵ و نەبوونی شۆرتی L-N زۆر گرنگە.',
      tag: 'Field Check',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فێرکاری و ڕێنمایی')),
      body: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: _lessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = _lessons[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(label: Text(item.tag)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item.summary),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LessonItem {
  final String title;
  final String summary;
  final String tag;

  const _LessonItem({
    required this.title,
    required this.summary,
    required this.tag,
  });
}

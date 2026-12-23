import 'package:flutter/material.dart';
// ignore_for_file: prefer_const_constructors

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const classes = ['buildings', 'forest', 'mountain', 'sea'];
    const counts = [12, 48, 31, 22];
    final max = counts.reduce((a, b) => a > b ? a : b);
    return Scaffold(
      appBar: AppBar(title: const Text('التحليلات — Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('توزيع التصنيفات', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...List.generate(classes.length, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(classes[i]),
                    Text('${counts[i]}', style: const TextStyle(fontFamily: 'Fira Code')),
                  ],
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(value: counts[i] / max, minHeight: 8),
              ],
            ),
          )),
          const SizedBox(height: 24),
          const Text('مقارنة الموديلات', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  _ModelRow('CNN', '94.2%', '12.4 ms'),
                  Divider(),
                  _ModelRow('VGG16', '97.8%', '48.1 ms'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('متوسط الثقة', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Stat('96.1%', 'متوسط'),
                  _Stat('99.2%', 'أعلى'),
                  _Stat('71.4%', 'أدنى'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModelRow extends StatelessWidget {
  final String name, acc, time;
  const _ModelRow(this.name, this.acc, this.time);
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text('دقة $acc', style: const TextStyle(fontFamily: 'Fira Code')),
          Text(time, style: const TextStyle(fontFamily: 'Fira Code', color: Colors.grey)),
        ],
      );
}

class _Stat extends StatelessWidget {
  final String v, l;
  const _Stat(this.v, this.l);
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(v, style: const TextStyle(fontFamily: 'Fira Code', fontSize: 20, fontWeight: FontWeight.bold)),
          Text(l, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      );
}

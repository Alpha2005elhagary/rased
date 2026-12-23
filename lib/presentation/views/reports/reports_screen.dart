import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  final reports = const [
    ('تقرير يومي', '2026-12-22', '128 صورة • 96.1% ثقة'),
    ('تقرير أسبوعي', '2026-12-15', '892 صورة • 95.4% ثقة'),
    ('تقرير شهري', '2026-11-30', '3,420 صورة • 94.8% ثقة'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تقارير الرصد الدورية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...reports.map((r) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(r.$2, style: const TextStyle(fontFamily: 'Fira Code', fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(r.$3, style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.picture_as_pdf, size: 16),
                            label: const Text('PDF'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.table_chart, size: 16),
                            label: const Text('CSV'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.refresh),
            label: const Text('توليد تقرير جديد'),
          ),
        ],
      ),
    );
  }
}

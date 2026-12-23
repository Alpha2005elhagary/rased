import 'package:flutter/material.dart';
// ignore_for_file: prefer_const_constructors

class LogsScreen extends StatelessWidget {
  const LogsScreen({super.key});

  final logs = const [
    ('18:12:04', 'INFO', 'FastAPI health check OK'),
    ('18:10:22', 'WARN', 'Low confidence 71.40% on CNN'),
    ('18:04:01', 'INFO', 'Synced 3 samples to Appwrite'),
    ('17:58:33', 'INFO', 'Heartbeat sent (30s)'),
    ('17:42:10', 'ERROR', 'Backend timeout, retrying'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سجل النظام والنبض')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Heartbeat: 30s', style: TextStyle(fontFamily: 'Fira Code')),
              Text('Uptime: 04d 18:42:10', style: TextStyle(fontFamily: 'Fira Code')),
            ],
          ),
          const SizedBox(height: 12),
          ...logs.map((l) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Text(l.$1, style: const TextStyle(fontFamily: 'Fira Code', fontSize: 11, color: Colors.grey)),
                      const SizedBox(width: 8),
                      _level(l.$2),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l.$3, style: const TextStyle(fontSize: 13))),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _level(String l) {
    Color c = Colors.grey;
    if (l == 'WARN') c = Colors.orange;
    if (l == 'ERROR') c = Colors.red;
    if (l == 'INFO') c = Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
      child: Text(l, style: TextStyle(fontFamily: 'Fira Code', fontSize: 10, color: c, fontWeight: FontWeight.bold)),
    );
  }
}

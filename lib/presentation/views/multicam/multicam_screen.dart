import 'package:flutter/material.dart';
// ignore_for_file: prefer_const_constructors

class MultiCamScreen extends StatelessWidget {
  const MultiCamScreen({super.key});

  final cameras = const [
    ('Kiosk A — Lobby', 'متصل', Icons.videocam),
    ('RTSP Cam 2 — Gate', 'متصل', Icons.videocam),
    ('RTSP Cam 3 — Roof', 'غير متصل', Icons.videocam_off),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نقاط الكاميرات المتعددة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('3 نقاط (Kiosk & RTSP)', style: TextStyle(fontWeight: FontWeight.w600)),
                  Chip(label: Text('2 متصل', style: TextStyle(fontFamily: 'Fira Code'))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...cameras.map((c) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(c.$3),
                  title: Text(c.$1),
                  subtitle: Text(c.$2, style: TextStyle(color: c.$2 == 'متصل' ? Colors.green : Colors.red)),
                  trailing: const Icon(Icons.chevron_left),
                ),
              )),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('إضافة نقطة كاميرا'),
          ),
        ],
      ),
    );
  }
}

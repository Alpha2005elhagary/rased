import 'package:flutter/material.dart';
// ignore_for_file: prefer_const_constructors

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  bool demoMode = false;
  bool offlineMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الجلسة و Demo Mode')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('وضع العرض (Demo Mode)', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('استخدام بيانات تجريبية بدون اتصال بالخادم', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('تفعيل Demo Mode'),
                    value: demoMode,
                    onChanged: (v) => setState(() => demoMode = v),
                    contentPadding: EdgeInsets.zero,
                  ),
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
                  const Text('وضع عدم الاتصال', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('العمل بدون إنترنت باستخدام SQLite', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('Offline Mode'),
                    value: offlineMode,
                    onChanged: (v) => setState(() => offlineMode = v),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('معلومات الجلسة', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  _InfoRow('المستخدم', 'admin@rased.app'),
                  _InfoRow('الجهاز', 'DNP NX9'),
                  _InfoRow('الإصدار', '1.0.0'),
                  _InfoRow('Backend', 'http://localhost:8010'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String k, v;
  const _InfoRow(this.k, this.v);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: const TextStyle(color: Colors.grey)),
            Text(v, style: const TextStyle(fontFamily: 'Fira Code', fontSize: 12)),
          ],
        ),
      );
}

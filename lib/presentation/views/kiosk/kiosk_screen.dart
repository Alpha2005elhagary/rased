import 'package:flutter/material.dart';

class KioskScreen extends StatefulWidget {
  const KioskScreen({super.key});
  @override
  State<KioskScreen> createState() => _KioskScreenState();
}

class _KioskScreenState extends State<KioskScreen> {
  bool kioskMode = true;
  bool autoRestart = true;
  bool wakeLock = true;
  bool hideNav = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('وضع الكيوسك 24/7')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _toggle('وضع الكيوسك', 'إخفاء شريط التنقل وشريط الحالة', kioskMode, (v) => setState(() => kioskMode = v)),
                  _toggle('إعادة تشغيل تلقائي', 'إعادة تشغيل التطبيق عند تعطله', autoRestart, (v) => setState(() => autoRestart = v)),
                  _toggle('Wake Lock', 'إبقاء الشاشة مضاءة دائماً', wakeLock, (v) => setState(() => wakeLock = v)),
                  _toggle('إخفاء شريط التنقل', 'وضع ملء الشاشة', hideNav, (v) => setState(() => hideNav = v)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.lock_open),
            label: const Text('تفعيل وضع الكيوسك'),
          ),
        ],
      ),
    );
  }

  Widget _toggle(String t, String d, bool v, ValueChanged<bool> cb) => SwitchListTile(
        title: Text(t),
        subtitle: Text(d, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        value: v,
        onChanged: cb,
        contentPadding: EdgeInsets.zero,
      );
}

import 'package:flutter/material.dart';

class MonitorScreen extends StatefulWidget {
  const MonitorScreen({super.key});
  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> {
  bool autoCapture = true;
  String interval = '5m';
  final intervals = const ['1m', '5m', '15m', '30m'];
  String lastCycle = 'آخر دورة: غابات (97.14%) • الآن';

  final alerts = const [
    ('انخفاض ثقة التصنيف (71.40%)', 'CNN • ضباب خفيف • تم الوسم للمراجعة', '18:10'),
    ('إعادة اتصال ناجحة بـ FastAPI', 'تمت مزامنة 3 عينات إلى Appwrite', '16:04'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('المراقبة — Auto-Monitor 24/7')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Auto-capture scheduler
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الالتقاط التلقائي المجدول', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('تصوير وتصنيف تلقائي عبر الكاميرا', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                      Switch(value: autoCapture, onChanged: (v) => setState(() => autoCapture = v)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('فترة الالتقاط'),
                      Text('Next: 04:18', style: TextStyle(fontFamily: 'Fira Code', color: cs.primary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: intervals.map((v) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ChoiceChip(
                          label: Text(v, style: const TextStyle(fontFamily: 'Fira Code')),
                          selected: interval == v,
                          onSelected: (_) => setState(() => interval = v),
                        ),
                      ),
                    )).toList(),
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(lastCycle, style: const TextStyle(fontSize: 12))),
                      ElevatedButton.icon(
                        onPressed: () => setState(() => lastCycle = 'آخر دورة: بحر (96.35%) • الآن'),
                        icon: const Icon(Icons.play_arrow, size: 16),
                        label: const Text('رصد الآن'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Multi-cam quick link
          Card(
            child: ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('نقاط الكاميرات المتعددة'),
              subtitle: const Text('3 نقاط متصلة (Kiosk & RTSP)'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 16),
          // Smart alert rules
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('قواعد التنبيه الذكية', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('3 Rules', style: TextStyle(fontFamily: 'Fira Code', color: cs.primary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _rule('تنبيه تغيّر الفئة المفاجئ', 'تحوّل المشهد من غابات إلى مباني', true),
                  _rule('تنبيه ثقة منخفضة (< 75%)', 'وسم الصورة للمراجعة', true),
                  _rule('مراقبة التوسع العمراني (buildings)', 'إرسال تنبيه при رصد مباني', false),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Alert feed
          const Text('سجل التنبيهات', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...alerts.map((a) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.$1, style: const TextStyle(fontWeight: FontWeight.w500)),
                            Text(a.$2, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                      Text(a.$3, style: const TextStyle(fontFamily: 'Fira Code', fontSize: 12)),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _rule(String title, String desc, bool value) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      value: value,
      onChanged: (_) {},
      contentPadding: EdgeInsets.zero,
    );
  }
}

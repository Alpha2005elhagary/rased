import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _tile(BuildContext context, {required String title, String? subtitle, required Widget trailing}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.labelLarge),
                  if (subtitle != null) Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات — Always-On 24/7')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(context, title: 'تفعيل وضع 24/7', subtitle: 'Foreground Service + إشعار مستمر', trailing: Switch(value: vm.alwaysOn, onChanged: vm.setAlwaysOn)),
          _tile(context, title: 'منع إطفاء الشاشة (Kiosk Mode)', subtitle: 'تفعيل Wake Lock', trailing: Switch(value: vm.kioskMode, onChanged: vm.setKioskMode)),
          _tile(context, title: 'تشغيل تلقائي بعد إعادة التشغيل', subtitle: 'RECEIVE_BOOT_COMPLETED', trailing: Switch(value: vm.autoRestart, onChanged: vm.setAutoRestart)),
          _tile(context, title: 'مزامنة الصور عبر Wi-Fi فقط', subtitle: 'تأجيل رفع صور Appwrite', trailing: Switch(value: vm.wifiOnlySync, onChanged: vm.setWifiOnlySync)),
          _tile(context, title: 'ثيم الشروق والغروب التلقائي', subtitle: 'تبديل تلقائي للوضع الداكن ليلاً', trailing: Switch(value: vm.autoTheme, onChanged: vm.setAutoTheme)),
          _tile(context, title: 'الوضع الداكن', subtitle: null, trailing: Switch(value: vm.darkMode, onChanged: vm.setDarkMode)),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('فترة فحص النبض (Heartbeat)', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: '15s', label: Text('15s')),
                      ButtonSegment(value: '30s', label: Text('30s')),
                      ButtonSegment(value: '60s', label: Text('60s')),
                    ],
                    selected: {vm.heartbeatInterval},
                    onSelectionChanged: (s) => vm.setHeartbeat(s.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.errorContainer, foregroundColor: Theme.of(context).colorScheme.onErrorContainer),
              onPressed: () {},
              icon: const Icon(Icons.stop_circle),
              label: const Text('إيقاف الخدمة الخلفية'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await context.read<AuthViewModel>().logout();
                if (context.mounted) context.go('/onboarding');
              },
              icon: const Icon(Icons.logout),
              label: const Text('تسجيل الخروج'),
            ),
          ),
        ],
      ),
    );
  }
}

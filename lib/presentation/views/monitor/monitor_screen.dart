import 'package:flutter/material.dart';

class MonitorScreen extends StatelessWidget {
  const MonitorScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المراقبة التلقائية والتنبيهات')),
      body: Center(child: Text('المراقبة', style: Theme.of(context).textTheme.headlineMedium)),
    );
  }
}

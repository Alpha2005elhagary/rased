import 'package:flutter/material.dart';
class ReportsScreen extends StatelessWidget { const ReportsScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تقارير الرصد الدورية')), body: Center(child: Text('التقارير', style: Theme.of(context).textTheme.headlineMedium))); }

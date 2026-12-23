import 'package:flutter/material.dart';
class LogsScreen extends StatelessWidget { const LogsScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('سجل النظام والنبض')), body: Center(child: Text('السجلات', style: Theme.of(context).textTheme.headlineMedium))); }

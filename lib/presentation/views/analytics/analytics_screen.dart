import 'package:flutter/material.dart';
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('التحليلات ومقارنة الموديلات')), body: Center(child: Text('التحليلات', style: Theme.of(context).textTheme.headlineMedium)));
}

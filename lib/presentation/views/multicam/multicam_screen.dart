import 'package:flutter/material.dart';
class MultiCamScreen extends StatelessWidget { const MultiCamScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('نقاط الكاميرات المتعددة')), body: Center(child: Text('الكاميرات', style: Theme.of(context).textTheme.headlineMedium))); }

import 'package:flutter/material.dart';
class KioskScreen extends StatelessWidget { const KioskScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('وضع الكيوسك 24/7')), body: Center(child: Text('الكيوسك', style: Theme.of(context).textTheme.headlineMedium))); }

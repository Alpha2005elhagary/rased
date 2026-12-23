import 'package:flutter/material.dart';
class SessionScreen extends StatelessWidget { const SessionScreen({super.key}); @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الجلسة و Demo Mode')), body: Center(child: Text('الجلسة', style: Theme.of(context).textTheme.headlineMedium))); }

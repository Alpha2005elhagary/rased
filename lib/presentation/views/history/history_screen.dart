import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/history_viewmodel.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistoryViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('السجل — التنبؤات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: vm.items.isEmpty
                ? null
                : () async {
                    await vm.clear();
                  },
          ),
        ],
      ),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(vm.error!, textAlign: TextAlign.center)))
              : vm.items.isEmpty
              ? Center(child: Text('لا توجد تنبؤات بعد', style: Theme.of(context).textTheme.bodyMedium))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: vm.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final p = vm.items[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.predictedClass.toUpperCase(), style: Theme.of(context).textTheme.titleMedium),
                                  Text('${p.modelUsed} • ${(p.confidence * 100).toStringAsFixed(2)}%', style: Theme.of(context).textTheme.bodySmall),
                                  Text(p.createdAt.toLocal().toString().substring(0, 19), style: Theme.of(context).textTheme.labelSmall),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                if (p.id != null) await vm.repository.deleteHistory(p.id!);
                                await vm.load();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

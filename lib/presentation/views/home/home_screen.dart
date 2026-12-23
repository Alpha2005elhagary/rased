import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../../core/theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Uint8List? _imageBytes;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().checkBackend();
    });
  }

  Future<void> _pick(ImageSource src) async {
    final p = ImagePicker();
    final f = await p.pickImage(source: src, maxWidth: 1024, imageQuality: 90);
    if (f == null) return;
    final b = await f.readAsBytes();
    setState(() {
      _imageBytes = b;
      _fileName = f.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.visibility, color: null),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('راصد', style: Theme.of(context).textTheme.titleLarge),
                Text('Live 24/7', style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.wb_sunny_outlined)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('حالة النظام', style: Theme.of(context).textTheme.titleMedium),
                        _LiveDot(alive: vm.backendAlive),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: vm.backendAlive ? AppColors.success : AppColors.lightError),
                        const SizedBox(width: 6),
                        Text(vm.backendAlive ? 'متصل • FastAPI' : 'غير متصل', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'cnn', label: Text('CNN')),
                        ButtonSegment(value: 'vgg16', label: Text('VGG16')),
                      ],
                      selected: {vm.selectedModel},
                      onSelectionChanged: (s) => vm.setModel(s.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Image
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (_imageBytes != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(_imageBytes!, height: 240, fit: BoxFit.cover),
                      )
                    else
                      Container(
                        height: 200,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: cs.outlineVariant, width: 1.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_outlined, size: 48, color: cs.onSurfaceVariant),
                            const SizedBox(height: 8),
                            Text('لم يتم اختيار صورة', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pick(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('التقاط'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pick(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('معرض'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: (_imageBytes == null || vm.loading) ? null : () {
                          vm.classify(_imageBytes!, _fileName ?? 'img.jpg');
                        },
                        icon: vm.loading
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.play_arrow),
                        label: Text(vm.loading ? 'جاري التصنيف...' : 'تصنيف الصورة'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (vm.error != null) ...[
              const SizedBox(height: 12),
              Text(vm.error!, style: TextStyle(color: cs.error)),
            ],
            if (vm.last != null) ...[
              const SizedBox(height: 16),
              _ResultCard(pred: vm.last!),
            ],
          ],
        ),
      ),
    );
  }
}

class _LiveDot extends StatelessWidget {
  final bool alive;
  const _LiveDot({required this.alive});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: alive ? AppColors.success.withValues(alpha: 0.12) : AppColors.lightError.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: alive ? AppColors.success : AppColors.lightError, width: 1.5),
      ),
      child: Text(
        alive ? 'LIVE' : 'OFFLINE',
        style: TextStyle(
          fontFamily: 'Fira Code',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: alive ? AppColors.success : AppColors.lightError,
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final dynamic pred;
  const _ResultCard({required this.pred});
  @override
  Widget build(BuildContext context) {
    final p = pred;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('النتيجة', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(p.predictedClass.toString().toUpperCase(), style: Theme.of(context).textTheme.headlineMedium),
                Text('${(p.confidence * 100).toStringAsFixed(2)}%', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontFamily: 'Fira Code')),
              ],
            ),
            const SizedBox(height: 12),
            ...((p.allProbabilities as Map<String, double>).entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
                .map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(e.key, style: Theme.of(context).textTheme.bodyMedium),
                              Text('${(e.value * 100).toStringAsFixed(2)}%', style: const TextStyle(fontFamily: 'Fira Code', fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: e.value.clamp(0.0, 1.0),
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    )),
          ],
        ),
      ),
    );
  }
}


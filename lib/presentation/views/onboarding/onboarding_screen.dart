import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pc = PageController();
  int _index = 0;
  final List<_Page> _pages = const [
    _Page('مرحباً بك في راصد', 'نظام مراقبة ذكي يعتمد على الذكاء الاصطناعي لتصنيف الصور.', Icons.visibility),
    _Page('تصنيف فوري', 'التقط صورة أو ارفعها واحصل على التصنيف فوراً.', Icons.camera_alt),
    _Page('سجل وتحليلات', 'احفظ التنبؤات وراجعها في أي وقت.', Icons.history),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _buildPage(_pages[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) => Container(
                margin: const EdgeInsets.all(4),
                width: _index == i ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _index == i ? const Color(0xFF00452A) : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(onPressed: () => context.go('/auth'), child: const Text('تخطي')),
                  ElevatedButton(
                    onPressed: () {
                      if (_index < _pages.length - 1) {
                        _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                      } else {
                        context.go('/auth');
                      }
                    },
                    child: Text(_index < _pages.length - 1 ? 'التالي' : 'ابدأ'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(_Page p) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(p.icon, size: 96, color: const Color(0xFF00452A)),
            const SizedBox(height: 32),
            Text(p.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Text(p.body, style: const TextStyle(fontSize: 16, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      );
}

class _Page {
  final String title, body;
  final IconData icon;
  const _Page(this.title, this.body, this.icon);
}

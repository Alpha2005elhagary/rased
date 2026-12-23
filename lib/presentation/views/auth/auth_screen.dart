import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _isSignup = false;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.visibility, size: 64, color: Color(0xFF00452A)),
              const SizedBox(height: 16),
              Text(_isSignup ? 'إنشاء حساب' : 'تسجيل الدخول', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              if (_isSignup) ...[
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'الاسم', border: OutlineInputBorder())),
                const SizedBox(height: 12),
              ],
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              if (vm.error != null) Text(vm.error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: vm.loading ? null : () async {
                    final ok = _isSignup
                        ? await vm.signup(_email.text.trim(), _password.text, _name.text.trim())
                        : await vm.login(_email.text.trim(), _password.text);
                    if (ok && mounted) {
                      // ignore: use_build_context_synchronously
                      context.go('/home');
                    }
                  },
                  child: vm.loading ? const CircularProgressIndicator() : Text(_isSignup ? 'إنشاء' : 'دخول'),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: vm.loading ? null : () => vm.loginWithGoogle(),
                icon: const Icon(Icons.g_mobiledata, size: 24),
                label: const Text('تسجيل الدخول بـ Google'),
              ),
              TextButton(
                onPressed: () => setState(() => _isSignup = !_isSignup),
                child: Text(_isSignup ? 'لديك حساب؟ سجل الدخول' : 'مستخدم جديد؟ أنشئ حساباً'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

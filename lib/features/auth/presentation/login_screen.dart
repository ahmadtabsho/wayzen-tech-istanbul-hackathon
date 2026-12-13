import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'register_screen.dart';
import '../providers.dart';
import '../data/auth_storage.dart';
import '../domain/user.dart';
import '../../home/presentation/home_screen.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _emailCtrl = TextEditingController();
    final _passwordCtrl = TextEditingController();

    Future<void> _login() async {
      final email = _emailCtrl.text.trim();
      final password = _passwordCtrl.text;
      if (email.isEmpty || password.isEmpty) return;
      try {
        final res = await ref
            .read(authServiceProvider)
            .login(email: email, password: password);
        bool isSuccess(dynamic v) {
          if (v is bool) return v;
          if (v is num) return v != 0;
          if (v is String) {
            final s = v.toLowerCase();
            return s == 'true' || s == '1';
          }
          return false;
        }

        final ok = isSuccess(res['success']);
        if (ok && res['user'] != null) {
          // Kullanıcı bilgilerini cache'e kaydet
          final userMap = res['user'] as Map<String, dynamic>;
          final user = AuthUser.fromMap(userMap);
          final userId = user.id;

          if (userId.isNotEmpty) {
            await AuthStorage.saveUserId(userId);
            await AuthStorage.saveUserData(user);
          }

          // Successful login — navigate to home screen
          if (!context.mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (r) => false,
          );
        } else {
          final msg = res['message']?.toString() ?? 'Login failed';
          if (context.mounted)
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(msg)));
        }
      } catch (e) {
        if (context.mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Login failed')));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Uygulama logosu
            const SizedBox(height: 40),
            Image.asset('assets/wayzen.png', height: 120, fit: BoxFit.contain),
            const SizedBox(height: 40),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _login, child: const Text('Login')),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}

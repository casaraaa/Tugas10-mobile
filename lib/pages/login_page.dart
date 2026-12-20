import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tugas10/theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = FirebaseAuth.instance;

  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Menjalankan aksi auth dan memetakan error ke pesan yang ramah.
  Future<void> _run(
    Future<UserCredential> Function() action, {
    required String Function(FirebaseAuthException e) onAuthError,
    required String fallback,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      _say(onAuthError(e));
    } catch (_) {
      _say(fallback);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _login() {
    return _run(
      () => _auth.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      ),
      onAuthError: (e) => switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Email dan Password Salah',
        _ => e.message ?? 'Login Gagal',
      },
      fallback: 'Terjadi kesalahan saat login',
    );
  }

  Future<void> _register() {
    return _run(
      () => _auth.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      ),
      onAuthError: (e) => switch (e.code) {
        'email-already-in-use' => 'Email sudah digunakan',
        'weak-password' => 'Password kurang dari 6 karakter',
        _ => e.message ?? 'Register Gagal',
      },
      fallback: 'Terjadi kesalahan saat register',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: AppColors.slate,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.checklist_rounded,
                      size: 44,
                      color: AppColors.amber,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Login / Register',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.key_outlined),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: _busy ? null : _login,
                          child: const Text('Login'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _busy ? null : _register,
                          child: const Text('Register'),
                        ),
                      ),
                    ],
                  ),
                  if (_busy) ...[
                    const SizedBox(height: 18),
                    const CircularProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

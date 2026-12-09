import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';

/// Placeholder login: belum ada autentikasi sungguhan.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Login belum terhubung ke backend.')),
    );
  }

  void _backToGuest() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.guestHome,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('NewsPortal')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Masuk', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Masuk untuk mengakses akun Anda.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _onLogin, child: const Text('Login')),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _backToGuest,
                    child: const Text('Kembali ke Guest Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _register = false, _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() { _busy = true; _error = null; });
    try {
      if (_register) {
        await Api.register(_name.text.trim(), _email.text.trim(), _pass.text);
      } else {
        await Api.login(_email.text.trim(), _pass.text);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 48),
            const Text('TRIO', style: TextStyle(color: C.gold, fontWeight: FontWeight.w700, letterSpacing: 2, fontSize: 13)),
            const SizedBox(height: 8),
            Text(_register ? 'Create your account' : 'Welcome back',
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
            const SizedBox(height: 28),
            if (_register) ...[
              TextField(controller: _name, decoration: const InputDecoration(hintText: 'Name')),
              const SizedBox(height: 12),
            ],
            TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'Email')),
            const SizedBox(height: 12),
            TextField(
                controller: _pass,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Password (8+ characters)')),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: const TextStyle(color: Color(0xFFFF9A9A)))),
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: C.gold, foregroundColor: C.bg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                onPressed: _busy ? null : _submit,
                child: Text(_register ? 'Sign up' : 'Log in', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _register = !_register),
              child: Text(_register ? 'Already have an account? Log in' : 'New here? Create an account',
                  style: const TextStyle(color: C.muted)),
            ),
          ]),
        ),
      );
}

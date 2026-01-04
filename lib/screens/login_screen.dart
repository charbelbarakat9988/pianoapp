import 'package:flutter/material.dart';
import '../services/api.dart';
import '../services/auth_store.dart';

class LoginScreen extends StatefulWidget {
  final Api api;
  final AuthStore auth;
  const LoginScreen({super.key, required this.api, required this.auth});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool loading = false;
  String err = '';

  Future<void> login() async {
    setState(() { loading = true; err = ''; });
    try {
      final data = await widget.api.post('/auth/login', {
        'email': email.text.trim(),
        'password': pass.text
      });
      await widget.auth.saveToken(data['token']);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/training');
    } catch (e) {
      setState(() => err = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> register() async {
    setState(() { loading = true; err = ''; });
    try {
      final data = await widget.api.post('/auth/register', {
        'email': email.text.trim(),
        'password': pass.text,
        'displayName': 'Student'
      });
      await widget.auth.saveToken(data['token']);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/training');
    } catch (e) {
      setState(() => err = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PianoApp - Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
          TextField(controller: pass, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
          const SizedBox(height: 12),
          if (err.isNotEmpty) Text(err, style: const TextStyle(color: Colors.red)),
          Row(children: [
            Expanded(child: ElevatedButton(onPressed: loading ? null : login, child: const Text('Sign In'))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton(onPressed: loading ? null : register, child: const Text('Register'))),
          ]),
        ]),
      ),
    );
  }
}

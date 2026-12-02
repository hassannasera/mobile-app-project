import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../design.dart';
import '../main.dart';
import '../user_session.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool busy = false, hidden = true;
  @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your email and password.'))); return; }
    setState(() => busy = true);
    try {
      final response = await http.post(Uri.parse(Config.login), headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.text.trim(), 'password': password.text})).timeout(const Duration(seconds: 20));
      final result = jsonDecode(response.body);
      if (!mounted) return;
      if (result is Map && result['status'] == 'success' && result['user'] is Map) {
        UserSession.login(Map<String, dynamic>.from(result['user']));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainNavigation()));
      } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${result is Map ? result['message'] ?? 'Login failed' : 'Login failed'}'))); }
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not sign in. Check your connection.'))); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(27), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: ShopStyle.ink, borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30)),
    const SizedBox(height: 20), const Text('NOVA', style: TextStyle(fontSize: 18, letterSpacing: 4, fontWeight: FontWeight.w900, color: ShopStyle.accent)),
    const SizedBox(height: 25), const Text('Welcome\nback.', style: TextStyle(fontSize: 42, height: 1.08, fontWeight: FontWeight.w900, color: ShopStyle.ink)),
    const SizedBox(height: 12), const Text('Your next favorite find is waiting for you.', style: TextStyle(color: ShopStyle.muted, fontSize: 15)),
    const SizedBox(height: 35), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline))),
    const SizedBox(height: 15), TextField(controller: password, obscureText: hidden, decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => hidden = !hidden), icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
    const SizedBox(height: 27), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: busy ? null : login, child: busy ? const SizedBox(height: 23, width: 23, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Sign in'))),
    const SizedBox(height: 24), Center(child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [const Text('New to NOVA? ', style: TextStyle(color: ShopStyle.muted)), TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())), child: const Text('Create an account'))])),
  ]))))));
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../design.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override State<SignupScreen> createState() => _SignupScreenState();
}
class _SignupScreenState extends State<SignupScreen> {
  final name = TextEditingController(), email = TextEditingController(), password = TextEditingController();
  bool busy = false, hidden = true;
  @override void dispose() { name.dispose(); email.dispose(); password.dispose(); super.dispose(); }
  Future<void> signup() async {
    if (name.text.trim().isEmpty || email.text.trim().isEmpty || password.text.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in all fields.'))); return; }
    setState(() => busy = true);
    try {
      final response = await http.post(Uri.parse(Config.register), headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name.text.trim(), 'email': email.text.trim(), 'password': password.text})).timeout(const Duration(seconds: 20));
      final result = jsonDecode(response.body);
      if (!mounted) return;
      if (result is Map && result['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created! Please sign in.')));
        Navigator.pop(context);
      } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${result is Map ? result['message'] ?? 'Sign up failed' : 'Sign up failed'}'))); }
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not create account. Check your connection.'))); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(), body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(27), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('JOIN NOVA', style: TextStyle(color: ShopStyle.accent, letterSpacing: 2, fontWeight: FontWeight.w900)),
    const SizedBox(height: 15), const Text('Create your\naccount.', style: TextStyle(fontSize: 39, height: 1.1, fontWeight: FontWeight.w900, color: ShopStyle.ink)),
    const SizedBox(height: 12), const Text('Great finds start here.', style: TextStyle(color: ShopStyle.muted)),
    const SizedBox(height: 30), TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline))),
    const SizedBox(height: 15), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline))),
    const SizedBox(height: 15), TextField(controller: password, obscureText: hidden, decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => hidden = !hidden), icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
    const SizedBox(height: 27), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: busy ? null : signup, child: busy ? const SizedBox(height: 23, width: 23, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Create account'))),
    const SizedBox(height: 20), Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Already have an account? Sign in'))),
  ]))))));
}

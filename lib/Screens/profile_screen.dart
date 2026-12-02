import 'package:flutter/material.dart';
import '../design.dart';
import '../user_session.dart';
import 'login_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override Widget build(BuildContext context) {
    final user = UserSession.currentUser;
    return Scaffold(appBar: AppBar(title: const Text('My account', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: const LinearGradient(colors: [ShopStyle.ink, Color(0xFF5651AD)]), borderRadius: BorderRadius.circular(23)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const CircleAvatar(radius: 30, backgroundColor: Colors.white24, child: Icon(Icons.person_outline, size: 34, color: Colors.white)),
            const SizedBox(height: 18), Text('${user?['name'] ?? 'Guest user'}', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6), Text('${user?['email'] ?? 'No email available'}', style: const TextStyle(color: Colors.white70)),
          ])),
        const SizedBox(height: 28), const SectionTitle('Your shopping'), const SizedBox(height: 14),
        _tile(context, Icons.receipt_long_outlined, 'Order history', 'Review your previous orders', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen()))),
        const SizedBox(height: 15), const SectionTitle('Account'), const SizedBox(height: 14),
        _tile(context, Icons.logout_rounded, 'Sign out', 'See you again soon', () {
          UserSession.logout();
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
        }, destructive: true),
      ]));
  }
  Widget _tile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap, {bool destructive = false}) => Container(
    margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: ShopStyle.line)),
    child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: destructive ? const Color(0xFFFFF0F0) : ShopStyle.pale, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: destructive ? Colors.redAccent : ShopStyle.accent)),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: destructive ? Colors.redAccent : ShopStyle.ink)),
      subtitle: Text(subtitle, style: const TextStyle(color: ShopStyle.muted, fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, color: ShopStyle.muted), onTap: onTap));
}

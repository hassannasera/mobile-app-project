import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../cart_provider.dart';
import '../config.dart';
import '../user_session.dart';
import '../design.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override State<CartScreen> createState() => _CartScreenState();
}
class _CartScreenState extends State<CartScreen> {
  bool processing = false;
  Future<void> checkout() async {
    final user = UserSession.currentUser;
    if (processing || CartProvider.cartItems.isEmpty) return;
    if (user == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please sign in first.'))); return; }
    setState(() => processing = true);
    try {
      // Keep the exact original PHP checkout payload.
      final response = await http.post(Uri.parse(Config.placeOrder), headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': user['id'], 'total_price': CartProvider.getTotal()})).timeout(const Duration(seconds: 20));
      final result = jsonDecode(response.body);
      if (!mounted) return;
      if (response.statusCode == 200 && result is Map && result['status'] == 'success') {
        CartProvider.clear();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed successfully!')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${result is Map ? result['message'] ?? 'Unable to place order' : 'Unable to place order'}')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checkout failed. Please check your connection.')));
    } finally { if (mounted) setState(() => processing = false); }
  }
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: CartProvider.changes,
    builder: (context, _) {
    final items = CartProvider.cartItems;
    return Scaffold(appBar: AppBar(title: const Text('Your bag', style: TextStyle(fontWeight: FontWeight.w900)), actions: [if (items.isNotEmpty) TextButton(onPressed: CartProvider.clear, child: const Text('Clear'))]),
      body: items.isEmpty ? const EmptyState(icon: Icons.shopping_bag_outlined, title: 'Your bag is empty', subtitle: 'Explore the collection and add something you love.')
      : Column(children: [Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
        Text('${items.length} selected items', style: const TextStyle(color: ShopStyle.muted, fontWeight: FontWeight.w700)), const SizedBox(height: 14),
        ...List.generate(items.length, (i) { final item = items[i]; return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: ShopStyle.line)),
          child: Row(children: [ClipRRect(borderRadius: BorderRadius.circular(13), child: SizedBox(width: 88, height: 88, child: ShopImage(url: '${item['image'] ?? ''}'))),
            const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${item['name'] ?? 'Product'}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: ShopStyle.ink)),
              const SizedBox(height: 9), Text(money(item['price']), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: ShopStyle.accent)),
            ])), IconButton(tooltip: 'Remove item', icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => CartProvider.removeAt(i)) ])); }),
      ])),
      Container(padding: const EdgeInsets.fromLTRB(22, 20, 22, 20), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SectionTitle('Order summary'), const SizedBox(height: 17), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Items', style: TextStyle(color: ShopStyle.muted)), Text('${items.length}')]),
          const SizedBox(height: 13), const Divider(color: ShopStyle.line), const SizedBox(height: 8), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), Text(money(CartProvider.getTotal()), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: ShopStyle.accent))]),
          const SizedBox(height: 19), SizedBox(width: double.infinity, child: ElevatedButton(onPressed: processing ? null : checkout, child: processing ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Place order'))),
        ]))),
      ]));
  });
}

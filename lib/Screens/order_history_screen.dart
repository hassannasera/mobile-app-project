import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../user_session.dart';
import '../design.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}
class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<dynamic> orders = [];
  bool loading = true;
  String? error;
  @override void initState() { super.initState(); fetchOrders(); }
  Future<void> fetchOrders() async {
    final user = UserSession.currentUser;
    if (user == null) { setState(() { loading = false; error = 'Please sign in to view your orders.'; }); return; }
    setState(() { loading = true; error = null; });
    try {
      final uri = Uri.parse(Config.getOrders).replace(queryParameters: {'user_id': '${user['id']}'});
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) throw Exception('Server error');
      final data = jsonDecode(response.body);
      if (data is! List) throw Exception('Unexpected response');
      if (mounted) setState(() { orders = data; loading = false; });
    } catch (_) { if (mounted) setState(() { loading = false; error = 'Unable to load your orders. Try again.'; }); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Order history', style: TextStyle(fontWeight: FontWeight.w900))),
    body: loading ? const Center(child: CircularProgressIndicator())
      : error != null ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [EmptyState(icon: Icons.wifi_off_outlined, title: 'Orders unavailable', subtitle: error!), TextButton(onPressed: fetchOrders, child: const Text('Retry'))])
      : orders.isEmpty ? const EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', subtitle: 'Your purchases will appear here.')
      : RefreshIndicator(onRefresh: fetchOrders, child: ListView(padding: const EdgeInsets.all(20), children: [
          Text('${orders.length} orders', style: const TextStyle(color: ShopStyle.muted, fontWeight: FontWeight.w700)), const SizedBox(height: 14),
          ...orders.whereType<Map>().map((o) => Container(margin: const EdgeInsets.only(bottom: 13), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: ShopStyle.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Text('Order #${o['id'] ?? '-'}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: ShopStyle.ink))),
                Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: ShopStyle.pale, borderRadius: BorderRadius.circular(20)),
                  child: Text('${o['status'] ?? 'Pending'}'.toUpperCase(), style: const TextStyle(color: ShopStyle.accent, fontSize: 10, fontWeight: FontWeight.w900)))]),
              const SizedBox(height: 16), const Divider(color: ShopStyle.line), const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Date', style: TextStyle(color: ShopStyle.muted)), Text('${o['order_date'] ?? '-'}'.split(' ').first)]),
              const SizedBox(height: 12), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total', style: TextStyle(color: ShopStyle.muted)), Text(money(o['total_price']), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: ShopStyle.accent))]),
            ]))),
        ])));
}

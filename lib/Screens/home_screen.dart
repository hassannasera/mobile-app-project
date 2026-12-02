import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../design.dart';
import '../cart_provider.dart';
import '../wishlist_provider.dart';
import 'product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> products = [], categories = [];
  String query = '', category = 'All';
  bool loading = true;
  String? error;
  @override void initState() { super.initState(); fetchData(); }
  Future<void> fetchData() async {
    setState(() { loading = true; error = null; });
    try {
      final responses = await Future.wait([
        http.get(Uri.parse(Config.getProducts)).timeout(const Duration(seconds: 18)),
        http.get(Uri.parse(Config.getCategories)).timeout(const Duration(seconds: 18)),
      ]);
      if (responses.any((r) => r.statusCode != 200)) throw Exception('Server unavailable');
      final p = jsonDecode(responses[0].body), c = jsonDecode(responses[1].body);
      if (p is! List || c is! List) throw Exception('Unexpected response');
      if (!mounted) return;
      setState(() { products = p; categories = c; loading = false; });
    } catch (_) {
      if (mounted) setState(() { loading = false; error = 'Unable to load products. Please check your internet connection.'; });
    }
  }
  @override Widget build(BuildContext context) {
    final visible = products.where((p) {
      if (p is! Map) return false;
      final name = '${p['name'] ?? ''}'.toLowerCase();
      final cat = '${p['category_name'] ?? ''}';
      return name.contains(query.toLowerCase()) && (category == 'All' || cat == category);
    }).toList();
    return Scaffold(body: SafeArea(child: RefreshIndicator(onRefresh: fetchData, child: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        NovaEntrance(child: Row(children: [Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF17132F), Color(0xFF7659ED)]), borderRadius: BorderRadius.circular(17)),
          child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 26)),
          const SizedBox(width: 12), const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('NOVA', style: TextStyle(fontSize: 26, letterSpacing: 4, fontWeight: FontWeight.w900, color: ShopStyle.ink)),
            Text('THE FUTURE OF SHOPPING', style: TextStyle(fontSize: 9, letterSpacing: 1.5, color: ShopStyle.muted))]),
          const Spacer(), IconButton(onPressed: fetchData, icon: const Icon(Icons.refresh_rounded), tooltip: 'Refresh products')])),
        const SizedBox(height: 28),
        NovaEntrance(delayMs: 100, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('DISCOVER / 2026', style: TextStyle(color: ShopStyle.accent, fontSize: 11, letterSpacing: 3, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10), const Text('Extraordinary starts\nhere.', style: TextStyle(fontSize: 40, height: 1.06, fontWeight: FontWeight.w900, color: ShopStyle.ink)),
          const SizedBox(height: 12), const Text('A curated universe of things you will love.', style: TextStyle(color: ShopStyle.muted, fontSize: 14))])),
        const SizedBox(height: 24),
        NovaEntrance(delayMs: 180, child: TextField(onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(hintText: 'What are you looking for?', prefixIcon: Icon(Icons.search_rounded), suffixIcon: Icon(Icons.tune_rounded)))),
        const SizedBox(height: 22),
        NovaEntrance(delayMs: 260, child: Container(width: double.infinity, height: 225, clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF17132F), Color(0xFF43318D), Color(0xFF9C76FF)]),
            boxShadow: const [BoxShadow(color: Color(0x337659ED), blurRadius: 26, offset: Offset(0, 14))]),
          child: Stack(children: [
            const Positioned(right: -60, top: -85, child: CircleAvatar(radius: 155, backgroundColor: Color(0x227F74FF))),
            const Positioned(right: -20, bottom: -95, child: CircleAvatar(radius: 120, backgroundColor: Color(0x22FFFFFF))),
            const Positioned(right: 22, top: 60, child: Icon(Icons.diamond_outlined, size: 110, color: Color(0x99FFFFFF))),
            Padding(padding: const EdgeInsets.all(25), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('✦  THE NOVA COLLECTION', style: TextStyle(color: Color(0xFFE0D6FF), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900)),
              const SizedBox(height: 17), const Text('Not ordinary.\nNever boring.', style: TextStyle(color: Colors.white, fontSize: 28, height: 1.13, fontWeight: FontWeight.w900)),
              const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                child: const Text('EXPLORE THE EDIT  ↗', style: TextStyle(color: ShopStyle.ink, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w900)))
            ]))
          ]))),
        const SizedBox(height: 25), const SectionTitle('Shop by category'), const SizedBox(height: 13),
        SizedBox(height: 44, child: ListView(scrollDirection: Axis.horizontal, children: [_chip('All'), ...categories.whereType<Map>().map((c) => _chip('${c['name'] ?? ''}'))])),
        const SizedBox(height: 26), SectionTitle('Handpicked for you', trailing: '${visible.length} items'), const SizedBox(height: 14),
      ]))),
      if (loading) SliverPadding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), sliver: SliverLayoutBuilder(builder: (context, constraints) => SliverGrid(gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: constraints.crossAxisExtent > 650 ? 3 : 2, childAspectRatio: .67, crossAxisSpacing: 13, mainAxisSpacing: 13), delegate: SliverChildBuilderDelegate((context, i) => const NovaProductSkeleton(), childCount: 6))))
      else if (error != null) SliverFillRemaining(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [EmptyState(icon: Icons.wifi_off_rounded, title: 'Connection interrupted', subtitle: error!), TextButton(onPressed: fetchData, child: const Text('Try again'))]))
      else if (visible.isEmpty) const SliverFillRemaining(child: EmptyState(icon: Icons.search_off_rounded, title: 'Nothing found', subtitle: 'Try a different search or category.'))
      else SliverPadding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), sliver: SliverLayoutBuilder(builder: (context, constraints) => SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: constraints.crossAxisExtent > 650 ? 3 : 2, childAspectRatio: .67, crossAxisSpacing: 13, mainAxisSpacing: 13),
        delegate: SliverChildBuilderDelegate((context, i) => NovaEntrance(delayMs: (i % 8) * 65, child: _productCard(visible[i] as Map)), childCount: visible.length)))),
    ]))));
  }
  Widget _chip(String name) => Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
    label: Text(name), selected: category == name, onSelected: (_) => setState(() => category = name),
    selectedColor: ShopStyle.ink, backgroundColor: Colors.white, side: BorderSide(color: category == name ? ShopStyle.ink : ShopStyle.line),
    labelStyle: TextStyle(color: category == name ? Colors.white : ShopStyle.ink, fontWeight: FontWeight.w700)));
  Widget _productCard(Map p) {
    return InkWell(borderRadius: BorderRadius.circular(24), onTap: () => Navigator.push(context, PageRouteBuilder(pageBuilder: (_, animation, __) => ProductDetailsScreen(product: p), transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child), transitionDuration: const Duration(milliseconds: 350))),
      child: Container(clipBehavior: Clip.antiAlias, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: ShopStyle.line), boxShadow: const [BoxShadow(color: Color(0x0D17132F), blurRadius: 18, offset: Offset(0, 8))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Stack(fit: StackFit.expand, children: [Hero(tag: 'nova-product-${p['id']}', child: ShopImage(url: '${p['image'] ?? ''}')),
            Positioned(top: 8, right: 8, child: CircleAvatar(radius: 18, backgroundColor: Colors.white,
              child: IconButton(padding: EdgeInsets.zero, iconSize: 18,
                icon: AnimatedBuilder(animation: WishlistProvider.changes, builder: (context, _) => Icon(WishlistProvider.contains(p) ? Icons.favorite : Icons.favorite_border, color: WishlistProvider.contains(p) ? Colors.redAccent : ShopStyle.ink)),
                onPressed: () => WishlistProvider.toggle(p)))) ])),
          Padding(padding: const EdgeInsets.all(11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${p['category_name'] ?? 'COLLECTION'}'.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: ShopStyle.accent, fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5), Text('${p['name'] ?? 'Product'}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: ShopStyle.ink)),
            const SizedBox(height: 7), Row(children: [Expanded(child: Text(money(p['price']), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: ShopStyle.ink))),
              InkWell(onTap: () { CartProvider.addToCart(p); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to your bag'))); },
                child: Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: ShopStyle.ink, borderRadius: BorderRadius.circular(9)), child: const Icon(Icons.add, size: 18, color: Colors.white)))])
          ]))
        ])));
  }
}

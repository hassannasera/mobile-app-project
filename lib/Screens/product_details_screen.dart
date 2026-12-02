import 'package:flutter/material.dart';
import '../cart_provider.dart';
import '../wishlist_provider.dart';
import '../design.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Map product;
  const ProductDetailsScreen({super.key, required this.product});
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Product details', style: TextStyle(fontWeight: FontWeight.w800)),
      actions: [
        AnimatedBuilder(
          animation: WishlistProvider.changes,
          builder: (context, _) => IconButton(
            tooltip: WishlistProvider.contains(product) ? 'Remove from wishlist' : 'Save to wishlist',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 230),
              child: Icon(
                WishlistProvider.contains(product) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(WishlistProvider.contains(product)),
                color: WishlistProvider.contains(product) ? Colors.redAccent : ShopStyle.ink,
              ),
            ),
            onPressed: () => WishlistProvider.toggle(product),
          ),
        ),
      ],
    ),
    body: Column(children: [Expanded(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(height: 330, width: double.infinity, child: Hero(tag: 'nova-product-${product['id']}', child: ShopImage(url: '${product['image'] ?? ''}'))),
      Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${product['category_name'] ?? 'THE COLLECTION'}'.toUpperCase(), style: const TextStyle(color: ShopStyle.accent, letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12), NovaEntrance(child: Text('${product['name'] ?? 'Product'}', style: const TextStyle(fontSize: 29, height: 1.15, fontWeight: FontWeight.w900, color: ShopStyle.ink))),
        const SizedBox(height: 12), Text(money(product['price']), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: ShopStyle.accent)),
        const SizedBox(height: 25), const Text('About this product', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: ShopStyle.ink)),
        const SizedBox(height: 10), Text('${product['description'] ?? 'No description available for this product.'}', style: const TextStyle(fontSize: 15, height: 1.7, color: ShopStyle.muted)),
        const SizedBox(height: 22), Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: const Row(children: [Icon(Icons.verified_outlined, color: ShopStyle.accent), SizedBox(width: 12), Expanded(child: Text('Carefully selected for your collection', style: TextStyle(fontWeight: FontWeight.w600)))])),
      ])),
    ]))),
    Container(padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), color: Colors.white, child: SafeArea(top: false, child: SizedBox(width: double.infinity, child: ElevatedButton.icon(
      icon: const Icon(Icons.shopping_bag_outlined), label: const Text('Add to bag'), onPressed: () {
        CartProvider.addToCart(product);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product['name']} added to bag')));
      },
    )))),
  ]));
}

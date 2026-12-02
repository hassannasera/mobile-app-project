import 'package:flutter/material.dart';
import '../design.dart';
import '../cart_provider.dart';
import '../wishlist_provider.dart';
import 'product_details_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: WishlistProvider.changes,
    builder: (context, _) {
      final products = WishlistProvider.items;
      return Scaffold(
        appBar: AppBar(
          title: const Text('My wishlist', style: TextStyle(fontWeight: FontWeight.w900)),
          actions: [
            if (products.isNotEmpty)
              TextButton(onPressed: WishlistProvider.clear, child: const Text('Clear all')),
          ],
        ),
        body: products.isEmpty
            ? const EmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'Your wishlist is waiting',
                subtitle: 'Tap the heart on a product to save it here.',
              )
            : LayoutBuilder(builder: (context, constraints) {
                final columns = constraints.maxWidth > 650 ? 3 : 2;
                return GridView.builder(
                  padding: const EdgeInsets.all(18),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    childAspectRatio: .67,
                    mainAxisSpacing: 13,
                    crossAxisSpacing: 13,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    return NovaEntrance(
                      key: ValueKey('wish-${WishlistProvider.keyFor(p)}'),
                      delayMs: (i % 6) * 55,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => ProductDetailsScreen(product: p),
                        )),
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: ShopStyle.line),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: Stack(fit: StackFit.expand, children: [
                                ShopImage(url: '${p['image'] ?? ''}'),
                                Positioned(top: 8, right: 8, child: CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: IconButton(
                                    tooltip: 'Remove from wishlist',
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.favorite, color: Colors.redAccent),
                                    onPressed: () => WishlistProvider.toggle(p),
                                  ),
                                )),
                              ])),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${p['name'] ?? 'Product'}', maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w800, color: ShopStyle.ink)),
                                    const SizedBox(height: 9),
                                    Row(children: [
                                      Expanded(child: Text(money(p['price']),
                                        style: const TextStyle(fontWeight: FontWeight.w900, color: ShopStyle.accent))),
                                      IconButton(
                                        tooltip: 'Add to bag',
                                        icon: const Icon(Icons.add_shopping_cart_rounded),
                                        onPressed: () {
                                          CartProvider.addToCart(p);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Added to your bag')),
                                          );
                                        },
                                      ),
                                    ]),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
      );
    },
  );
}

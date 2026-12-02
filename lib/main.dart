import 'package:flutter/material.dart';
import 'design.dart';
import 'Screens/home_screen.dart';
import 'Screens/profile_screen.dart';
import 'Screens/login_screen.dart';
import 'Screens/cart_screen.dart';
import 'cart_provider.dart';
import 'wishlist_provider.dart';
import 'Screens/wishlist_screen.dart';

void main() => runApp(const PremiumEcommerceApp());

class PremiumEcommerceApp extends StatelessWidget {
  const PremiumEcommerceApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'NOVA | Premium Shop', theme: ShopStyle.theme,
    debugShowCheckedModeBanner: false, home: const LoginScreen(),
  );
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override State<MainNavigation> createState() => _MainNavigationState();
}
class _MainNavigationState extends State<MainNavigation> {
  int index = 0;
  final pages = const [HomeScreen(), WishlistScreen(), CartScreen(), ProfileScreen()];
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([CartProvider.changes, WishlistProvider.changes]),
    builder: (context, _) => Scaffold(
    body: IndexedStack(index: index, children: pages),
    bottomNavigationBar: SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 13),
      child: Container(padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(color: ShopStyle.ink, borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: Color(0x33111327), blurRadius: 24, offset: Offset(0, 8))]),
        child: Row(children: [
          _nav(0, Icons.storefront_outlined, Icons.storefront, 'Explore'),
          _nav(1, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
          _nav(2, Icons.shopping_bag_outlined, Icons.shopping_bag, 'Bag'),
          _nav(3, Icons.person_outline, Icons.person, 'Account'),
        ]))),
    ),
  ));
  Widget _nav(int target, IconData inactive, IconData active, String label) => Expanded(
    child: InkWell(borderRadius: BorderRadius.circular(22), onTap: () => setState(() => index = target),
      child: AnimatedContainer(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(color: index == target ? const Color(0xFF7659ED) : Colors.transparent,
          borderRadius: BorderRadius.circular(22)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(index == target ? active : inactive, size: 20, color: index == target ? Colors.white : const Color(0xFFACA8C5)),
          if (index == target) ...[const SizedBox(width: 7), Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12))],
          if (target == 2 && CartProvider.cartItems.isNotEmpty) ...[const SizedBox(width: 4),
            Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Text('${CartProvider.cartItems.length}', style: const TextStyle(color: ShopStyle.ink, fontSize: 10, fontWeight: FontWeight.w900)))],
        ]))),
  );
}

import 'package:flutter/foundation.dart';

class CartProvider {
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);
  static final List<dynamic> cartItems = <dynamic>[];

  static void _notify() => changes.value++;

  static void addToCart(Map product) {
    cartItems.add(Map<dynamic, dynamic>.from(product));
    _notify();
  }

  static void removeAt(int index) {
    if (index < 0 || index >= cartItems.length) return;
    cartItems.removeAt(index);
    _notify();
  }

  static void clear() {
    cartItems.clear();
    _notify();
  }

  static double getTotal() {
    double total = 0;
    for (final item in cartItems) {
      total += double.tryParse('${item['price']}') ?? 0;
    }
    return total;
  }
}

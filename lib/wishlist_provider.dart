import 'package:flutter/foundation.dart';

/// In-memory favorites. No database or extra packages required.
class WishlistProvider {
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);
  static final Map<String, Map<dynamic, dynamic>> _items = {};

  static String keyFor(Map product) => '${product['id']}';
  static bool contains(Map product) => _items.containsKey(keyFor(product));
  static List<Map<dynamic, dynamic>> get items => List.unmodifiable(_items.values);

  static void toggle(Map product) {
    final key = keyFor(product);
    if (_items.containsKey(key)) {
      _items.remove(key);
    } else {
      _items[key] = Map<dynamic, dynamic>.from(product);
    }
    changes.value++;
  }

  static void clear() {
    _items.clear();
    changes.value++;
  }
}

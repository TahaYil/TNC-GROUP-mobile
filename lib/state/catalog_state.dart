import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// Represents a product and its chosen quantity in the shopping cart.
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  double get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Lightweight application state for favorites and shopping cart updates.
class CatalogState extends ChangeNotifier {
  final Set<int> _favoriteIds = <int>{};
  final Map<int, CartItem> _cartItems = <int, CartItem>{};

  Set<int> get favoriteIds => Set<int>.unmodifiable(_favoriteIds);

  List<CartItem> get cartItems => List<CartItem>.unmodifiable(_cartItems.values);

  int get totalCartCount => _cartItems.values.fold<int>(
        0,
        (sum, item) => sum + item.quantity,
      );

  double get totalCartPrice => _cartItems.values.fold<double>(
        0.0,
        (sum, item) => sum + item.subtotal,
      );

  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  void toggleFavorite(int productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }

  void addToCart(Product product, {int quantity = 1}) {
    if (quantity <= 0) return;
    final existing = _cartItems[product.id];
    if (existing != null) {
      _cartItems[product.id] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _cartItems[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void updateCartQuantity(int productId, int newQuantity) {
    if (newQuantity <= 0) {
      _cartItems.remove(productId);
    } else {
      final existing = _cartItems[productId];
      if (existing != null) {
        _cartItems[productId] = existing.copyWith(quantity: newQuantity);
      }
    }
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _cartItems.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}

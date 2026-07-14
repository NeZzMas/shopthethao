import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartViewModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items {
    return List<CartItem>.unmodifiable(_items);
  }

  int get totalQuantity {
    int total = 0;

    for (final CartItem item in _items) {
      total += item.quantity;
    }

    return total;
  }

  double get totalPrice {
    double total = 0;

    for (final CartItem item in _items) {
      total += item.totalPrice;
    }

    return total;
  }

  bool get isEmpty => _items.isEmpty;

  void addToCart({
    required Product product,
    required int quantity,
    String? selectedSize,
    String? selectedColor,
  }) {
    if (quantity <= 0 || product.stock <= 0) {
      return;
    }

    final int existingIndex = _items.indexWhere(
          (item) =>
      item.product.id == product.id &&
          item.selectedSize == selectedSize &&
          item.selectedColor == selectedColor,
    );

    if (existingIndex >= 0) {
      final CartItem oldItem = _items[existingIndex];

      int newQuantity = oldItem.quantity + quantity;

      if (newQuantity > product.stock) {
        newQuantity = product.stock;
      }

      _items[existingIndex] = oldItem.copyWith(
        quantity: newQuantity,
      );
    } else {
      int validQuantity = quantity;

      if (validQuantity > product.stock) {
        validQuantity = product.stock;
      }

      _items.add(
        CartItem(
          product: product,
          quantity: validQuantity,
          selectedSize: selectedSize,
          selectedColor: selectedColor,
        ),
      );
    }

    notifyListeners();
  }

  void increaseQuantity(CartItem item) {
    final int index = _findItemIndex(item);

    if (index == -1) {
      return;
    }

    final CartItem currentItem = _items[index];

    if (currentItem.quantity >= currentItem.product.stock) {
      return;
    }

    _items[index] = currentItem.copyWith(
      quantity: currentItem.quantity + 1,
    );

    notifyListeners();
  }

  void decreaseQuantity(CartItem item) {
    final int index = _findItemIndex(item);

    if (index == -1) {
      return;
    }

    final CartItem currentItem = _items[index];

    if (currentItem.quantity <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = currentItem.copyWith(
        quantity: currentItem.quantity - 1,
      );
    }

    notifyListeners();
  }

  void removeItem(CartItem item) {
    final int index = _findItemIndex(item);

    if (index == -1) {
      return;
    }

    _items.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  int _findItemIndex(CartItem item) {
    return _items.indexWhere(
          (currentItem) =>
      currentItem.product.id == item.product.id &&
          currentItem.selectedSize == item.selectedSize &&
          currentItem.selectedColor == item.selectedColor,
    );
  }
}
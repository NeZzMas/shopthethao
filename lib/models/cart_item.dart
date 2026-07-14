import 'product.dart';

class CartItem {
  final Product product;
  final String? selectedSize;
  final String? selectedColor;
  final int quantity;

  const CartItem({
    required this.product,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
  });

  double get totalPrice {
    return product.price * quantity;
  }

  CartItem copyWith({
    Product? product,
    String? selectedSize,
    String? selectedColor,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
      quantity: quantity ?? this.quantity,
    );
  }
}
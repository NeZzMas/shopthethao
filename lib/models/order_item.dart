import 'cart_item.dart';

class OrderItem {
  final String productId;
  final String productName;
  final String category;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final String? selectedSize;
  final String? selectedColor;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.category,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    this.selectedSize,
    this.selectedColor,
  });

  double get totalPrice {
    return unitPrice * quantity;
  }

  factory OrderItem.fromCartItem(CartItem cartItem) {
    return OrderItem(
      productId: cartItem.product.id,
      productName: cartItem.product.name,
      category: cartItem.product.category,
      imageUrl: cartItem.product.imageUrl,
      unitPrice: cartItem.product.price,
      quantity: cartItem.quantity,
      selectedSize: cartItem.selectedSize,
      selectedColor: cartItem.selectedColor,
    );
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId']?.toString() ?? '',
      productName: map['productName']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      selectedSize: map['selectedSize']?.toString(),
      selectedColor: map['selectedColor']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'category': category,
      'imageUrl': imageUrl,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'selectedSize': selectedSize,
      'selectedColor': selectedColor,
    };
  }
}
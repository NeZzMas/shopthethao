import 'package:flutter/material.dart';

import '../models/product.dart';
import '../viewmodels/cart_view_model.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    required this.product,
    this.cartViewModel,
    super.key,
  });

  final Product product;
  final CartViewModel? cartViewModel;

  @override
  State<ProductDetailScreen> createState() {
    return _ProductDetailScreenState();
  }
}

class _ProductDetailScreenState
    extends State<ProductDetailScreen> {
  String? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;

  Product get product => widget.product;

  @override
  void initState() {
    super.initState();

    if (product.sizes.isNotEmpty) {
      _selectedSize = product.sizes.first;
    }

    if (product.colors.isNotEmpty) {
      _selectedColor = product.colors.first;
    }
  }

  String _formatPrice(double price) {
    final String number = price.toStringAsFixed(0);
    final String reversed =
        number.split('').reversed.join();

    final List<String> groups = [];

    for (
      int index = 0;
      index < reversed.length;
      index += 3
    ) {
      final int end = index + 3 < reversed.length
          ? index + 3
          : reversed.length;

      groups.add(
        reversed.substring(index, end),
      );
    }

    final String result = groups
        .map(
          (group) =>
              group.split('').reversed.join(),
        )
        .toList()
        .reversed
        .join('.');

    return '$result đ';
  }

  IconData _getProductIcon(String category) {
    switch (category) {
      case 'Bóng đá':
        return Icons.sports_soccer;

      case 'Bóng rổ':
        return Icons.sports_basketball;

      case 'Cầu lông':
        return Icons.sports_tennis;

      case 'Chạy bộ':
        return Icons.directions_run;

      case 'Gym':
        return Icons.fitness_center;

      case 'Quần áo':
        return Icons.checkroom;

      case 'Bơi lội':
        return Icons.pool;

      case 'Giày thể thao':
        return Icons.hiking;

      default:
        return Icons.sports;
    }
  }

  void _increaseQuantity() {
    if (_quantity >= product.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Số lượng đã đạt giới hạn tồn kho',
          ),
        ),
      );

      return;
    }

    setState(() {
      _quantity++;
    });
  }

  void _decreaseQuantity() {
    if (_quantity <= 1) {
      return;
    }

    setState(() {
      _quantity--;
    });
  }

  void _addToCart() {
    final CartViewModel? cartViewModel =
        widget.cartViewModel;

    if (cartViewModel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Giỏ hàng chưa được kết nối',
          ),
        ),
      );

      return;
    }

    cartViewModel.addToCart(
      product: product,
      quantity: _quantity,
      selectedSize: _selectedSize,
      selectedColor: _selectedColor,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã thêm $_quantity ${product.name} vào giỏ hàng',
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    final String imageUrl =
        product.imageUrl.trim();

    if (imageUrl.isEmpty) {
      return _buildFallbackImage();
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? loadingProgress,
      ) {
        if (loadingProgress == null) {
          return child;
        }

        final int? totalBytes =
            loadingProgress.expectedTotalBytes;

        final double? progress = totalBytes == null
            ? null
            : loadingProgress
                    .cumulativeBytesLoaded /
                totalBytes;

        return Container(
          color: Theme.of(context)
              .colorScheme
              .primaryContainer,
          alignment: Alignment.center,
          child: CircularProgressIndicator(
            value: progress,
          ),
        );
      },
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) {
        return _buildFallbackImage();
      },
    );
  }

  Widget _buildFallbackImage() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Theme.of(context)
          .colorScheme
          .primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        _getProductIcon(product.category),
        size: 120,
        color: Theme.of(context)
            .colorScheme
            .primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chi tiết sản phẩm',
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 700,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 320,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildProductImage(),
                ),
                const SizedBox(height: 24),

                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Text(
                    product.category,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context)
                          .colorScheme
                          .primary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  _formatPrice(product.price),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context)
                        .colorScheme
                        .primary,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Icon(
                      product.isInStock
                          ? Icons
                              .check_circle_outline
                          : Icons.cancel_outlined,
                      color: product.isInStock
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 8),

                    Text(
                      product.isInStock
                          ? 'Còn ${product.stock} sản phẩm'
                          : 'Sản phẩm đã hết hàng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: product.isInStock
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                const Text(
                  'Mô tả sản phẩm',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  product.description.isNotEmpty
                      ? product.description
                      : 'Chưa có mô tả cho sản phẩm này.',
                      style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),

                if (product.sizes.isNotEmpty) ...[
                  const SizedBox(height: 24),

                  const Text(
                    'Kích thước',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        product.sizes.map((size) {
                      return ChoiceChip(
                        label: Text(size),
                        selected:
                            _selectedSize == size,
                        onSelected: (selected) {
                          if (!selected) {
                            return;
                          }

                          setState(() {
                            _selectedSize = size;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],

                if (product.colors.isNotEmpty) ...[
                  const SizedBox(height: 24),

                  const Text(
                    'Màu sắc',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        product.colors.map((color) {
                      return ChoiceChip(
                        label: Text(color),
                        selected:
                            _selectedColor == color,
                        onSelected: (selected) {
                          if (!selected) {
                            return;
                          }

                          setState(() {
                            _selectedColor = color;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 24),

                const Text(
                  'Số lượng',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: product.isInStock
                          ? _decreaseQuantity
                          : null,
                      icon: const Icon(
                        Icons.remove,
                      ),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      child: Text(
                        '$_quantity',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: product.isInStock
                          ? _increaseQuantity
                          : null,
                      icon: const Icon(
                        Icons.add,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: product.isInStock
                        ? _addToCart
                        : null,
                    icon: const Icon(
                      Icons.add_shopping_cart,
                    ),
                    label: Text(
                      product.isInStock
                          ? 'THÊM VÀO GIỎ HÀNG'
                          : 'SẢN PHẨM ĐÃ HẾT HÀNG',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
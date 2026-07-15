import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/order_view_model.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    required this.viewModel,
    required this.orderViewModel,
    required this.userId,
    super.key,
  });

  final CartViewModel viewModel;
  final OrderViewModel orderViewModel;
  final String userId;

  String _formatPrice(double price) {
    final String number = price.toStringAsFixed(0);
    final StringBuffer result = StringBuffer();

    for (int index = 0; index < number.length; index++) {
      final int positionFromEnd = number.length - index;

      result.write(number[index]);

      if (positionFromEnd > 1 &&
          positionFromEnd % 3 == 1) {
        result.write('.');
      }
    }

    return '${result.toString()} đ';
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

      case 'Bơi lội':
        return Icons.pool;

      case 'Quần áo':
        return Icons.checkroom;

      case 'Giày thể thao':
        return Icons.hiking;

      default:
        return Icons.sports;
    }
  }

  Future<void> _confirmRemoveItem(
    BuildContext context,
    CartItem item,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa sản phẩm'),
          content: Text(
            'Bạn có chắc chắn muốn xóa '
            '"${item.product.name}" khỏi giỏ hàng không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Không'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      viewModel.removeItem(item);
    }
  }

  Future<void> _confirmClearCart(
    BuildContext context,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa toàn bộ giỏ hàng'),
          content: const Text(
            'Bạn có chắc chắn muốn xóa tất cả sản phẩm '
            'trong giỏ hàng không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Không'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Xóa tất cả'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      viewModel.clearCart();
    }
  }

  void _openCheckout(BuildContext context) {
    if (viewModel.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Giỏ hàng đang trống'),
        ),
      );

      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return CheckoutScreen(
            cartViewModel: viewModel,
            orderViewModel: orderViewModel,
            userId: userId,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        if (viewModel.items.isEmpty) {
          return _buildEmptyCart(context);
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 900,
            ),
            child: Column(
              children: [
                _buildCartHeader(context),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      16,
                    ),
                    itemCount: viewModel.items.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 10);
                    },
                    itemBuilder: (context, index) {
                      final CartItem item =
                          viewModel.items[index];

                      return _buildCartItem(
                        context,
                        item,
                      );
                    },
                  ),
                ),

                _buildOrderSummary(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.remove_shopping_cart_outlined,
              size: 100,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 20),

            const Text(
              'Giỏ hàng đang trống',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy thêm sản phẩm vào giỏ hàng để tiếp tục mua sắm.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        14,
        16,
        6,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${viewModel.totalQuantity} sản phẩm trong giỏ',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          TextButton.icon(
            onPressed: () {
              _confirmClearCart(context);
            },
            icon: const Icon(
              Icons.delete_sweep_outlined,
              color: Colors.red,
            ),
            label: const Text(
              'Xóa tất cả',
              style: TextStyle(
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(
    BuildContext context,
    CartItem item,
  ) {
    final List<String> options = [];

    if (item.selectedSize != null &&
        item.selectedSize!.isNotEmpty) {
      options.add(
        'Kích thước: ${item.selectedSize}',
      );
    }

    if (item.selectedColor != null &&
        item.selectedColor!.isNotEmpty) {
      options.add(
        'Màu: ${item.selectedColor}',
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(
              context,
              item.product,
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.product.name,
                          maxLines: 2,
                          overflow:
                              TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),

                      IconButton(
                        tooltip: 'Xóa sản phẩm',
                        onPressed: () {
                          _confirmRemoveItem(
                            context,
                            item,
                          );
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),

                  Text(
                    item.product.category,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),

                  if (options.isNotEmpty) ...[
                    const SizedBox(height: 5),

                    Text(
                      options.join(' • '),
                      style: TextStyle(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 14,
                    runSpacing: 10,
                    crossAxisAlignment:
                        WrapCrossAlignment.center,
                    children: [
                      Text(
                        _formatPrice(
                          item.totalPrice,
                        ),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                      ),

                      _buildQuantityControl(item),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(
    BuildContext context,
    Product product,
  ) {
    final String imageUrl =
        product.imageUrl.trim();

    return Container(
      width: 105,
      height: 105,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.isEmpty
          ? _buildFallbackImage(
              context,
              product,
            )
          : Image.network(
              imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (
                BuildContext context,
                Widget child,
                ImageChunkEvent? loadingProgress,
              ) {
                if (loadingProgress == null) {
                  return child;
                }

                final int? totalBytes =
                    loadingProgress
                        .expectedTotalBytes;

                final double? progress =
                    totalBytes == null
                        ? null
                        : loadingProgress
                                .cumulativeBytesLoaded /
                            totalBytes;

                return Center(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2,
                  ),
                );
              },
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return _buildFallbackImage(
                  context,
                  product,
                );
              },
            ),
    );
  }

  Widget _buildFallbackImage(
    BuildContext context,
    Product product,
  ) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Theme.of(context)
          .colorScheme
          .primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        _getProductIcon(
          product.category,
        ),
        size: 45,
        color: Theme.of(context)
            .colorScheme
            .primary,
      ),
    );
  }

  Widget _buildQuantityControl(CartItem item) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.grey.shade400,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Giảm số lượng',
            visualDensity: VisualDensity.compact,
            onPressed: () {
              viewModel.decreaseQuantity(item);
            },
            icon: const Icon(
              Icons.remove,
              size: 19,
            ),
          ),

          SizedBox(
            width: 30,
            child: Text(
              '${item.quantity}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          IconButton(
            tooltip: 'Tăng số lượng',
            visualDensity: VisualDensity.compact,
            onPressed:
                item.quantity >= item.product.stock
                    ? null
                    : () {
                        viewModel.increaseQuantity(
                          item,
                        );
                      },
            icon: const Icon(
              Icons.add,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context) {
    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            18,
            16,
            18,
            16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Tổng số lượng',
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    '${viewModel.totalQuantity}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Tổng thanh toán',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    _formatPrice(
                      viewModel.totalPrice,
                    ),
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context)
                          .colorScheme
                          .primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () {
                    _openCheckout(context);
                  },
                  icon: const Icon(
                    Icons.payment_outlined,
                  ),
                  label: const Text(
                    'TIẾN HÀNH THANH TOÁN',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
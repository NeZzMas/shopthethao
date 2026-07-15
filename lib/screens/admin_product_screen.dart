import 'package:flutter/material.dart';

import '../models/product.dart';
import '../viewmodels/product_view_model.dart';
import 'product_form_screen.dart';

class AdminProductScreen extends StatefulWidget {
  const AdminProductScreen({
    required this.viewModel,
    super.key,
  });

  final ProductViewModel viewModel;

  @override
  State<AdminProductScreen> createState() {
    return _AdminProductScreenState();
  }
}

class _AdminProductScreenState
    extends State<AdminProductScreen> {
  @override
  void initState() {
    super.initState();

    if (widget.viewModel.products.isEmpty) {
      widget.viewModel.loadProducts();
    }
  }

  String _formatPrice(double price) {
    final String value = price.toStringAsFixed(0);
    final StringBuffer result = StringBuffer();

    for (int index = 0; index < value.length; index++) {
      final int positionFromEnd = value.length - index;

      result.write(value[index]);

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

  Future<void> _openAddProduct() async {
    final bool? saved =
        await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) {
          return ProductFormScreen(
            viewModel: widget.viewModel,
          );
        },
      ),
    );

    if (!mounted) {
      return;
    }

    if (saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã thêm sản phẩm thành công',
          ),
        ),
      );
    }
  }

  Future<void> _openEditProduct(
    Product product,
  ) async {
    final bool? saved =
        await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) {
          return ProductFormScreen(
            viewModel: widget.viewModel,
            product: product,
          );
        },
      ),
    );

    if (!mounted) {
      return;
    }

    if (saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã cập nhật sản phẩm',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDeleteProduct(
    Product product,
  ) async {
    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Xóa sản phẩm',
          ),
          content: Text(
            'Bạn có chắc chắn muốn xóa '
            '"${product.name}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Không',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Xóa',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final bool success =
        await widget.viewModel.deleteProduct(
      product.id,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã xóa sản phẩm',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể xóa sản phẩm',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Quản lý sản phẩm',
            ),
            centerTitle: true,
          ),
          floatingActionButton:
              FloatingActionButton.extended(
            onPressed: widget.viewModel.isLoading
                ? null
                : _openAddProduct,
            icon: const Icon(
              Icons.add,
            ),
            label: const Text(
              'Thêm sản phẩm',
            ),
          ),
          body: _buildBody(),
        );
      },
    );
  }

  Widget _buildBody() {
    if (widget.viewModel.isLoading &&
        widget.viewModel.products.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (widget.viewModel.errorMessage != null &&
        widget.viewModel.products.isEmpty) {
      return _buildErrorState();
    }

    final List<Product> products =
        widget.viewModel.products;

    if (products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 90,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Chưa có sản phẩm',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                ),
            ),
            SizedBox(height: 8),
            Text(
              'Nhấn nút Thêm sản phẩm để bắt đầu',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.viewModel.loadProducts,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          100,
        ),
        itemCount: products.length,
        separatorBuilder: (context, index) {
          return const SizedBox(height: 12);
        },
        itemBuilder: (context, index) {
          final Product product =
              products[index];

          return _buildProductCard(product);
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            _buildProductImage(product),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    'Danh mục: ${product.category}',
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  Text(
                    'Giá: ${_formatPrice(product.price)}',
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),

                  Text(
                    'Tồn kho: ${product.stock}',
                  ),
                  const SizedBox(height: 8),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: product.isActive
                          ? Colors.green.shade100
                          : Colors.grey.shade300,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.isActive
                          ? 'Đang hiển thị'
                          : 'Đang ẩn',
                      style: TextStyle(
                        color: product.isActive
                            ? Colors.green.shade900
                            : Colors.grey.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Column(
              children: [
                IconButton(
                  tooltip: 'Sửa sản phẩm',
                  onPressed:
                      widget.viewModel.isLoading
                          ? null
                          : () {
                              _openEditProduct(
                                product,
                              );
                            },
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.blue,
                  ),
                ),
                IconButton(
                  tooltip: 'Xóa sản phẩm',
                  onPressed:
                      widget.viewModel.isLoading
                          ? null
                          : () {
                              _confirmDeleteProduct(
                                product,
                              );
                            },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    final String imageUrl =
        product.imageUrl.trim();

    return Container(
      width: 95,
      height: 110,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.isEmpty
          ? _buildFallbackImage(product)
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
                  child:
                  CircularProgressIndicator(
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
                  product,
                );
              },
            ),
    );
  }

  Widget _buildFallbackImage(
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 70,
              color: Colors.red,
            ),
            const SizedBox(height: 16),

            Text(
              widget.viewModel.errorMessage ??
                  'Không thể tải sản phẩm',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed:
                  widget.viewModel.loadProducts,
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                'Thử lại',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
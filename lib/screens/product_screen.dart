import 'package:flutter/material.dart';

import '../models/product.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/product_view_model.dart';
import 'product_detail_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({
    required this.productViewModel,
    required this.cartViewModel,
    super.key,
  });

  final ProductViewModel productViewModel;
  final CartViewModel cartViewModel;

  @override
  State<ProductScreen> createState() {
    return _ProductScreenState();
  }
}

class _ProductScreenState extends State<ProductScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.productViewModel.products.isEmpty) {
      widget.productViewModel.loadProducts();
    }

    _searchController.text =
        widget.productViewModel.searchKeyword;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  void _openProductDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return ProductDetailScreen(
            product: product,
            cartViewModel: widget.cartViewModel,
          );
        },
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();
    widget.productViewModel.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.productViewModel,
      builder: (context, child) {
        return _buildBody();
      },
    );
  }

  Widget _buildBody() {
    final ProductViewModel viewModel =
        widget.productViewModel;

    if (viewModel.isLoading &&
        viewModel.products.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null &&
        viewModel.products.isEmpty) {
      return _buildErrorState(viewModel);
    }

    final List<Product> products =
        viewModel.filteredProducts;

    return Column(
      children: [
        _buildSearchSection(viewModel),
        Expanded(
          child: products.isEmpty
              ? _buildEmptyState(viewModel)
              : _buildProductGrid(
            products,
            viewModel,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchSection(
      ProductViewModel viewModel,
      ) {
    final List<String> categories =
        viewModel.categories;

    final bool hasFilter =
        viewModel.searchKeyword.isNotEmpty ||
            viewModel.selectedCategory != null;

    return Material(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          16,
          14,
          16,
          12,
        ),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: viewModel.searchProducts,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm...',
                prefixIcon: const Icon(
                  Icons.search,
                ),
                suffixIcon:
                viewModel.searchKeyword.isNotEmpty
                    ? IconButton(
                  tooltip: 'Xóa từ khóa',
                  onPressed: () {
                    _searchController.clear();
                    viewModel.searchProducts('');
                  },
                  icon: const Icon(
                    Icons.close,
                  ),
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding:
                    const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Tất cả'),
                      selected:
                      viewModel.selectedCategory ==
                          null,
                      onSelected: (selected) {
                        if (selected) {
                          viewModel.filterByCategory(
                            null,
                          );
                        }
                      },
                    ),
                  ),

                  ...categories.map((category) {
                    final bool isSelected =
                        viewModel.selectedCategory ==
                            category;

                    return Padding(
                      padding:
                      const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            viewModel.filterByCategory(
                              category,
                            );
                          } else {
                            viewModel.filterByCategory(
                              null,
                            );
                          }
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

            if (hasFilter) ...[
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${viewModel.filteredProducts.length} sản phẩm phù hợp',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(
                      Icons.filter_alt_off_outlined,
                    ),
                    label: const Text(
                      'Xóa bộ lọc',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(
      List<Product> products,
      ProductViewModel viewModel,
      ) {
    return RefreshIndicator(
      onRefresh: viewModel.loadProducts,
      child: LayoutBuilder(
        builder: (context, constraints) {
          int columnCount = 2;

          if (constraints.maxWidth >= 1100) {
            columnCount = 5;
          } else if (constraints.maxWidth >= 850) {
            columnCount = 4;
          } else if (constraints.maxWidth >= 600) {
            columnCount = 3;
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            physics:
            const AlwaysScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate:
            SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columnCount,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (context, index) {
              return _buildProductCard(
                products[index],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final bool isInStock = product.stock > 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          _openProductDetail(product);
        },
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: product.imageUrl.isEmpty
                          ? Center(
                        child: Icon(
                          _getProductIcon(
                            product.category,
                          ),
                          size: 70,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                      )
                          : Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return Center(
                            child: Icon(
                              _getProductIcon(
                                product.category,
                              ),
                              size: 70,
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary,
                            ),
                          );
                        },
                      ),
                    ),

                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(
                            0.65,
                          ),
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),

                    if (!isInStock)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(
                            0.45,
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'HẾT HÀNG',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    _formatPrice(product.price),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context)
                          .colorScheme
                          .primary,
                    ),
                  ),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Icon(
                        isInStock
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 17,
                        color: isInStock
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          isInStock
                              ? 'Còn ${product.stock} sản phẩm'
                              : 'Đã hết hàng',
                          maxLines: 1,
                          overflow:
                          TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: isInStock
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ),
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

  Widget _buildEmptyState(
      ProductViewModel viewModel,
      ) {
    final bool hasFilter =
        viewModel.searchKeyword.isNotEmpty ||
            viewModel.selectedCategory != null;

    return RefreshIndicator(
      onRefresh: viewModel.loadProducts,
      child: ListView(
        physics:
        const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 80),

          Icon(
            hasFilter
                ? Icons.search_off
                : Icons.inventory_2_outlined,
            size: 90,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),

          Text(
            hasFilter
                ? 'Không tìm thấy sản phẩm'
                : 'Chưa có sản phẩm',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            hasFilter
                ? 'Hãy thử từ khóa hoặc danh mục khác.'
                : 'Các sản phẩm đang hoạt động sẽ xuất hiện tại đây.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),

          if (hasFilter) ...[
            const SizedBox(height: 18),

            Center(
              child: OutlinedButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(
                  Icons.filter_alt_off_outlined,
                ),
                label: const Text(
                  'Xóa bộ lọc',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorState(
      ProductViewModel viewModel,
      ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 75,
              color: Colors.red,
            ),
            const SizedBox(height: 16),

            Text(
              viewModel.errorMessage ??
                  'Không thể tải sản phẩm',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: viewModel.loadProducts,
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
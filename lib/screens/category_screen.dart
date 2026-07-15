import 'package:flutter/material.dart';

import '../models/product.dart';
import '../viewmodels/product_view_model.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({
    required this.productViewModel,
    required this.onCategorySelected,
    super.key,
  });

  final ProductViewModel productViewModel;
  final ValueChanged<String> onCategorySelected;

  static const List<_CategoryData> _categories = [
    _CategoryData(
      name: 'Bóng đá',
      icon: Icons.sports_soccer,
    ),
    _CategoryData(
      name: 'Bóng rổ',
      icon: Icons.sports_basketball,
    ),
    _CategoryData(
      name: 'Cầu lông',
      icon: Icons.sports_tennis,
    ),
    _CategoryData(
      name: 'Chạy bộ',
      icon: Icons.directions_run,
    ),
    _CategoryData(
      name: 'Gym',
      icon: Icons.fitness_center,
    ),
    _CategoryData(
      name: 'Bơi lội',
      icon: Icons.pool,
    ),
    _CategoryData(
      name: 'Quần áo',
      icon: Icons.checkroom,
    ),
    _CategoryData(
      name: 'Giày thể thao',
      icon: Icons.hiking,
    ),
  ];

  int _countProducts(String category) {
    int count = 0;

    for (final Product product
        in productViewModel.products) {
      if (product.category == category &&
          product.isActive) {
        count++;
      }
    }

    return count;
  }

  String? _getCategoryImageUrl(String category) {
    for (final Product product
        in productViewModel.products) {
      final bool isCorrectCategory =
          product.category == category;

      final bool hasImage =
          product.imageUrl.trim().isNotEmpty;

      if (isCorrectCategory &&
          product.isActive &&
          hasImage) {
        return product.imageUrl.trim();
      }
    }

    return null;
  }

  void _selectCategory(String category) {
    productViewModel.filterByCategory(category);
    onCategorySelected(category);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: productViewModel,
      builder: (context, child) {
        if (productViewModel.isLoading &&
            productViewModel.products.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (productViewModel.errorMessage != null &&
            productViewModel.products.isEmpty) {
          return _buildErrorState();
        }

        return RefreshIndicator(
          onRefresh: productViewModel.loadProducts,
          child: LayoutBuilder(
            builder: (context, constraints) {
              int columnCount = 2;
              double cardHeight = 220;

              if (constraints.maxWidth >= 1100) {
                columnCount = 5;
                cardHeight = 230;
              } else if (constraints.maxWidth >= 850) {
                columnCount = 4;
                cardHeight = 225;
              } else if (constraints.maxWidth >= 600) {
                columnCount = 3;
                cardHeight = 220;
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                physics:
                    const AlwaysScrollableScrollPhysics(),
                itemCount: _categories.length,
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columnCount,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  mainAxisExtent: cardHeight,
                ),
                itemBuilder: (context, index) {
                  final _CategoryData category =
                      _categories[index];

                  final int productCount =
                      _countProducts(category.name);

                  final String? imageUrl =
                      _getCategoryImageUrl(
                    category.name,
                  );

                  return _buildCategoryCard(
                    context: context,
                    category: category,
                    productCount: productCount,
                    imageUrl: imageUrl,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCategoryCard({
    required BuildContext context,
    required _CategoryData category,
    required int productCount,
    required String? imageUrl,
  }) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: () {
          _selectCategory(category.name);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildCategoryImage(
                    context: context,
                    category: category,
                    imageUrl: imageUrl,
                  ),

                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(
                          0.6,
                        ),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        category.icon,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 15,
                        color: Colors.grey.shade700,
                      ),
                      const SizedBox(width: 5),

                      Expanded(
                        child: Text(
                          productCount > 0
                              ? '$productCount sản phẩm'
                              : 'Chưa có sản phẩm',
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: productCount > 0
                                ? Colors.grey.shade700
                                : Colors.grey,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.chevron_right,
                        size: 20,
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

  Widget _buildCategoryImage({
    required BuildContext context,
    required _CategoryData category,
    required String? imageUrl,
  }) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return _buildFallbackImage(
        context: context,
        category: category,
      );
    }

    return Image.network(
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
            loadingProgress.expectedTotalBytes;

        final double? progress = totalBytes == null
            ? null
            : loadingProgress.cumulativeBytesLoaded /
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
        return _buildFallbackImage(
          context: context,
          category: category,
        );
      },
    );
  }

  Widget _buildFallbackImage({
    required BuildContext context,
    required _CategoryData category,
  }) {
    return Container(
      color: Theme.of(context)
          .colorScheme
          .primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        category.icon,
        size: 65,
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
              size: 75,
              color: Colors.red,
            ),
            const SizedBox(height: 16),

            Text(
              productViewModel.errorMessage ??
                  'Không thể tải danh mục',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed:
                  productViewModel.loadProducts,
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

class _CategoryData {
  const _CategoryData({
    required this.name,
    required this.icon,
  });

  final String name;
  final IconData icon;
}
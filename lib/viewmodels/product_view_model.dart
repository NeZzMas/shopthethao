import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../repositories/product_repository.dart';

class ProductViewModel extends ChangeNotifier {
  ProductViewModel(this._productRepository);

  final ProductRepository _productRepository;

  List<Product> _products = [];

  bool _isLoading = false;
  String? _errorMessage;

  String _searchKeyword = '';
  String? _selectedCategory;

  List<Product> get products {
    return List<Product>.unmodifiable(_products);
  }

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isEmpty => _products.isEmpty;

  String get searchKeyword => _searchKeyword;

  String? get selectedCategory => _selectedCategory;

  /// Danh sách sản phẩm dành cho khách hàng.
  ///
  /// Chỉ hiển thị sản phẩm đang hoạt động và phù hợp
  /// với từ khóa tìm kiếm hoặc danh mục đã chọn.
  List<Product> get filteredProducts {
    final String keyword =
    _searchKeyword.trim().toLowerCase();

    return _products.where((product) {
      if (!product.isActive) {
        return false;
      }

      final bool matchesCategory =
          _selectedCategory == null ||
              _selectedCategory!.isEmpty ||
              product.category == _selectedCategory;

      final bool matchesKeyword =
          keyword.isEmpty ||
              product.name.toLowerCase().contains(keyword) ||
              product.description
                  .toLowerCase()
                  .contains(keyword) ||
              product.category
                  .toLowerCase()
                  .contains(keyword);

      return matchesCategory && matchesKeyword;
    }).toList();
  }

  /// Lấy danh sách danh mục hiện có.
  List<String> get categories {
    final Set<String> categorySet = {};

    for (final Product product in _products) {
      if (product.category.trim().isNotEmpty) {
        categorySet.add(product.category);
      }
    }

    final List<String> result = categorySet.toList();

    result.sort();

    return result;
  }

  Future<void> loadProducts() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _products =
      await _productRepository.getProducts();
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addProduct(Product product) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _productRepository.addProduct(product);

      _products =
      await _productRepository.getProducts();

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProduct(
      Product product,
      ) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _productRepository.updateProduct(product);

      _products =
      await _productRepository.getProducts();

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteProduct(
      String productId,
      ) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _productRepository.deleteProduct(
        productId,
      );

      _products =
      await _productRepository.getProducts();

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  void searchProducts(String keyword) {
    _searchKeyword = keyword;
    notifyListeners();
  }

  void filterByCategory(String? category) {
    if (category == null ||
        category.trim().isEmpty ||
        category == 'Tất cả') {
      _selectedCategory = null;
    } else {
      _selectedCategory = category;
    }

    notifyListeners();
  }

  void clearFilters() {
    _searchKeyword = '';
    _selectedCategory = null;

    notifyListeners();
  }

  Product? findProductById(String productId) {
    for (final Product product in _products) {
      if (product.id == productId) {
        return product;
      }
    }

    return null;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _getErrorMessage(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '');
  }
}
import '../models/product.dart';
import 'product_repository.dart';

class MockProductRepository implements ProductRepository {
  // static giúp mọi MockProductRepository sử dụng chung một danh sách.
  // Sản phẩm sẽ không mất khi đăng xuất rồi đăng nhập tài khoản khác.
  static final List<Product> _sharedProducts = [
    const Product(
      id: 'product-001',
      name: 'Quả bóng đá Pro',
      description:
      'Quả bóng đá chất lượng cao, phù hợp tập luyện và thi đấu.',
      price: 350000,
      stock: 20,
      category: 'Bóng đá',
      imageUrl: '',
      sizes: [],
      colors: [
        'Trắng',
        'Đen',
      ],
      isActive: true,
    ),
    const Product(
      id: 'product-002',
      name: 'Giày chạy bộ Sport Run',
      description:
      'Giày chạy bộ nhẹ, êm chân và phù hợp sử dụng hằng ngày.',
      price: 1250000,
      stock: 15,
      category: 'Giày thể thao',
      imageUrl: '',
      sizes: [
        '38',
        '39',
        '40',
        '41',
        '42',
      ],
      colors: [
        'Đen',
        'Trắng',
        'Xanh',
      ],
      isActive: true,
    ),
    const Product(
      id: 'product-003',
      name: 'Vợt cầu lông Power',
      description:
      'Vợt cầu lông trọng lượng nhẹ, phù hợp với người mới tập.',
      price: 680000,
      stock: 12,
      category: 'Cầu lông',
      imageUrl: '',
      sizes: [],
      colors: [
        'Đỏ',
        'Xanh',
      ],
      isActive: true,
    ),
    const Product(
      id: 'product-004',
      name: 'Áo thể thao thoáng khí',
      description:
      'Áo thể thao co giãn, thấm hút mồ hôi và thoáng khí.',
      price: 290000,
      stock: 30,
      category: 'Quần áo',
      imageUrl: '',
      sizes: [
        'S',
        'M',
        'L',
        'XL',
      ],
      colors: [
        'Đen',
        'Trắng',
        'Xám',
      ],
      isActive: true,
    ),
  ];

  @override
  Future<List<Product>> getProducts() async {
    await Future<void>.delayed(
      const Duration(milliseconds: 500),
    );

    return List<Product>.unmodifiable(
      _sharedProducts,
    );
  }

  @override
  Future<void> addProduct(Product product) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 400),
    );

    final bool productExists = _sharedProducts.any(
          (item) => item.id == product.id,
    );

    if (productExists) {
      throw Exception(
        'Mã sản phẩm đã tồn tại',
      );
    }

    _sharedProducts.add(product);
  }

  @override
  Future<void> updateProduct(Product product) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 400),
    );

    final int index = _sharedProducts.indexWhere(
          (item) => item.id == product.id,
    );

    if (index == -1) {
      throw Exception(
        'Không tìm thấy sản phẩm',
      );
    }

    _sharedProducts[index] = product;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 400),
    );

    final int index = _sharedProducts.indexWhere(
          (item) => item.id == productId,
    );

    if (index == -1) {
      throw Exception(
        'Không tìm thấy sản phẩm',
      );
    }

    _sharedProducts.removeAt(index);
  }
}
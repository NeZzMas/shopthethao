// lib/scripts/import_data.dart - BẢN ĐƠN GIẢN KHÔNG CẦN AUTH
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';

Future<void> main() async {
  try {
    // Khởi tạo Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized');

    final firestore = FirebaseFirestore.instance;
    final productsRef = firestore.collection('products');

    print('🚀 BẮT ĐẦU IMPORT DỮ LIỆU...');
    print('═══════════════════════════════════════════');

    final products = [
      {
        'id': 'product-001',
        'name': 'Quả bóng đá Pro',
        'description': 'Quả bóng đá chất lượng cao, phù hợp tập luyện và thi đấu.',
        'price': 350000,
        'stock': 20,
        'category': 'Bóng đá',
        'imageUrl': '',
        'sizes': [],
        'colors': ['Trắng', 'Đen'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'product-002',
        'name': 'Giày chạy bộ Sport Run',
        'description': 'Giày chạy bộ nhẹ, êm chân và phù hợp sử dụng hằng ngày.',
        'price': 1250000,
        'stock': 15,
        'category': 'Giày thể thao',
        'imageUrl': '',
        'sizes': ['38', '39', '40', '41', '42'],
        'colors': ['Đen', 'Trắng', 'Xanh'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'product-003',
        'name': 'Vợt cầu lông Power',
        'description': 'Vợt cầu lông trọng lượng nhẹ, phù hợp với người mới tập.',
        'price': 680000,
        'stock': 12,
        'category': 'Cầu lông',
        'imageUrl': '',
        'sizes': [],
        'colors': ['Đỏ', 'Xanh'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'product-004',
        'name': 'Áo thể thao thoáng khí',
        'description': 'Áo thể thao co giãn, thấm hút mồ hôi và thoáng khí.',
        'price': 290000,
        'stock': 30,
        'category': 'Quần áo',
        'imageUrl': '',
        'sizes': ['S', 'M', 'L', 'XL'],
        'colors': ['Đen', 'Trắng', 'Xám'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      // 👇 SẢN PHẨM QUẦN VÀ GIÀY
      {
        'id': 'product-005',
        'name': 'Quần thể thao lửng Sport',
        'description': 'Quần thể thao chất liệu cotton, thoáng mát, phù hợp tập gym và chạy bộ.',
        'price': 320000,
        'stock': 25,
        'category': 'Quần áo',
        'imageUrl': '',
        'sizes': ['S', 'M', 'L', 'XL'],
        'colors': ['Đen', 'Xám', 'Xanh Navy'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'product-006',
        'name': 'Giày thể thao đa năng Active',
        'description': 'Giày thể thao phong cách, êm ái, phù hợp nhiều hoạt động.',
        'price': 980000,
        'stock': 18,
        'category': 'Giày thể thao',
        'imageUrl': '',
        'sizes': ['39', '40', '41', '42', '43'],
        'colors': ['Trắng', 'Đen', 'Xám'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'product-007',
        'name': 'Áo khoác thể thao chống gió',
        'description': 'Áo khoác nhẹ, chống gió, phù hợp đi bộ và chạy bộ ngoài trời.',
        'price': 450000,
        'stock': 10,
        'category': 'Quần áo',
        'imageUrl': '',
        'sizes': ['M', 'L', 'XL'],
        'colors': ['Đen', 'Xanh đậm', 'Đỏ'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'product-008',
        'name': 'Giày chạy bộ cao cấp Pro Run',
        'description': 'Giày chạy bộ với công nghệ đệm khí, hỗ trợ tối ưu cho chạy đường dài.',
        'price': 2200000,
        'stock': 8,
        'category': 'Giày thể thao',
        'imageUrl': '',
        'sizes': ['40', '41', '42', '43', '44'],
        'colors': ['Trắng', 'Xanh', 'Đen'],
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    ];

    int successCount = 0;
    int errorCount = 0;

    for (var product in products) {
      try {
        final id = product['id'] as String;
        await productsRef.doc(id).set(product);
        print('✅ Đã import: ${product['name']} (${product['category']})');
        successCount++;
      } catch (e) {
        print('❌ Lỗi khi import ${product['name']}: $e');
        errorCount++;
      }
    }

    print('\n📊 === KẾT QUẢ IMPORT ===');
    print('✅ Thành công: $successCount sản phẩm');
    if (errorCount > 0) {
      print('❌ Thất bại: $errorCount sản phẩm');
    }
    print('📂 Tổng sản phẩm: ${products.length}');
    print('✅ Hoàn tất import!');

  } catch (e) {
    print('❌ Lỗi hệ thống: $e');
  }
}
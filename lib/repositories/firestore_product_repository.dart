import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';
import 'product_repository.dart';

class FirestoreProductRepository implements ProductRepository {
  FirestoreProductRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _productsCollection =>
      _firestore.collection('products');

  @override
  Future<List<Product>> getProducts() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _productsCollection.orderBy('name').get();

      return snapshot.docs
          .map((doc) => Product.fromMap(doc.id, doc.data()))
          .toList();
    } on FirebaseException catch (error) {
      throw Exception(
        error.message ?? 'Không thể tải danh sách sản phẩm',
      );
    }
  }

  @override
  Future<void> addProduct(Product product) async {
    try {
      if (product.id.isEmpty) {
        // Để Firestore tự sinh id.
        await _productsCollection.add(product.toMap());
      } else {
        // Dùng id có sẵn (ví dụ tự sinh từ phía app).
        await _productsCollection.doc(product.id).set(product.toMap());
      }
    } on FirebaseException catch (error) {
      throw Exception(
        error.message ?? 'Không thể thêm sản phẩm',
      );
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    try {
      await _productsCollection
          .doc(product.id)
          .set(product.toMap(), SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw Exception(
        error.message ?? 'Không thể cập nhật sản phẩm',
      );
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    try {
      await _productsCollection.doc(productId).delete();
    } on FirebaseException catch (error) {
      throw Exception(
        error.message ?? 'Không thể xóa sản phẩm',
      );
    }
  }
}
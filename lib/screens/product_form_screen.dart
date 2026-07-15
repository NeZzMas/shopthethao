import 'package:flutter/material.dart';

import '../models/product.dart';
import '../viewmodels/product_view_model.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({
    required this.viewModel,
    this.product,
    super.key,
  });

  final ProductViewModel viewModel;
  final Product? product;

  bool get isEditing => product != null;

  @override
  State<ProductFormScreen> createState() {
    return _ProductFormScreenState();
  }
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _sizesController;
  late final TextEditingController _colorsController;
  late final TextEditingController _imageUrlController;

  String _selectedCategory = 'Bóng đá';
  bool _isActive = true;

  static const List<String> _categories = [
    'Bóng đá',
    'Bóng rổ',
    'Cầu lông',
    'Chạy bộ',
    'Gym',
    'Bơi lội',
    'Quần áo',
    'Giày thể thao',
  ];

  @override
  void initState() {
    super.initState();

    final Product? product = widget.product;

    _nameController = TextEditingController(
      text: product?.name ?? '',
    );

    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );

    _priceController = TextEditingController(
      text: product == null
          ? ''
          : product.price.toStringAsFixed(0),
    );

    _stockController = TextEditingController(
      text: product?.stock.toString() ?? '',
    );

    _sizesController = TextEditingController(
      text: product?.sizes.join(', ') ?? '',
    );

    _colorsController = TextEditingController(
      text: product?.colors.join(', ') ?? '',
    );

    _imageUrlController = TextEditingController(
      text: product?.imageUrl ?? '',
    );

    _selectedCategory =
        product?.category ?? _categories.first;

    _isActive = product?.isActive ?? true;
  }

  List<String> _splitValues(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  String? _validateRequired(
      String? value,
      String fieldName,
      ) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập $fieldName';
    }

    return null;
  }

  String? _validatePrice(String? value) {
    final double? price = double.tryParse(
      value?.trim() ?? '',
    );

    if (price == null || price <= 0) {
      return 'Giá sản phẩm phải lớn hơn 0';
    }

    return null;
  }

  String? _validateStock(String? value) {
    final int? stock = int.tryParse(
      value?.trim() ?? '',
    );

    if (stock == null || stock < 0) {
      return 'Số lượng tồn kho không hợp lệ';
    }

    return null;
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final Product product = Product(
      id: widget.product?.id ??
          'product_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      category: _selectedCategory,
      imageUrl: _imageUrlController.text.trim(),
      sizes: _splitValues(_sizesController.text),
      colors: _splitValues(_colorsController.text),
      isActive: _isActive,
    );

    final bool success;

    if (widget.isEditing) {
      success = await widget.viewModel.updateProduct(product);
    } else {
      success = await widget.viewModel.addProduct(product);
    }

    if (!mounted) {
      return;
    }

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể lưu sản phẩm',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _sizesController.dispose();
    _colorsController.dispose();
    _imageUrlController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.isEditing
                  ? 'Sửa sản phẩm'
                  : 'Thêm sản phẩm',
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 650,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        validator: (value) {
                          return _validateRequired(
                            value,
                            'tên sản phẩm',
                          );
                        },
                        decoration: const InputDecoration(
                          labelText: 'Tên sản phẩm',
                          prefixIcon: Icon(
                            Icons.shopping_bag_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        validator: (value) {
                          return _validateRequired(
                            value,
                            'mô tả sản phẩm',
                          );
                        },
                        decoration: const InputDecoration(
                          labelText: 'Mô tả',
                          prefixIcon: Icon(
                            Icons.description_outlined,
                          ),
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        validator: _validatePrice,
                        decoration: const InputDecoration(
                          labelText: 'Giá bán',
                          prefixIcon: Icon(
                            Icons.payments_outlined,
                          ),
                          suffixText: 'đ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        validator: _validateStock,
                        decoration: const InputDecoration(
                          labelText: 'Số lượng tồn kho',
                          prefixIcon: Icon(
                            Icons.inventory_2_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Danh mục',
                          prefixIcon: Icon(
                            Icons.category_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }

                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _imageUrlController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Link ảnh sản phẩm',
                          hintText: 'https://...',
                          prefixIcon: Icon(
                            Icons.image_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _sizesController,
                        decoration: const InputDecoration(
                          labelText: 'Kích thước',
                          hintText: 'Ví dụ: S, M, L, XL',
                          prefixIcon: Icon(
                            Icons.straighten_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _colorsController,
                        decoration: const InputDecoration(
                          labelText: 'Màu sắc',
                          hintText: 'Ví dụ: Đen, Trắng, Xanh',
                          prefixIcon: Icon(
                            Icons.palette_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      SwitchListTile(
                        value: _isActive,
                        title: const Text(
                          'Cho phép hiển thị sản phẩm',
                        ),
                        subtitle: Text(
                          _isActive
                              ? 'Sản phẩm đang hoạt động'
                              : 'Sản phẩm đang bị ẩn',
                        ),
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: widget.viewModel.isLoading
                              ? null
                              : _saveProduct,
                          icon: widget.viewModel.isLoading
                              ? const SizedBox(
                            width: 22,
                            height: 22,
                            child:
                            CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            widget.viewModel.isLoading
                                ? 'ĐANG LƯU...'
                                : widget.isEditing
                                ? 'CẬP NHẬT SẢN PHẨM'
                                : 'THÊM SẢN PHẨM',
                            style: const TextStyle(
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
          ),
        );
      },
    );
  }
}
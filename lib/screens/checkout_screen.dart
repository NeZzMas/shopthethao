import 'package:flutter/material.dart';

import '../models/order_item.dart';
import '../models/order_model.dart';
import '../viewmodels/cart_view_model.dart';
import '../viewmodels/order_view_model.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    required this.cartViewModel,
    required this.orderViewModel,
    required this.userId,
    super.key,
  });

  final CartViewModel cartViewModel;
  final OrderViewModel orderViewModel;
  final String userId;

  @override
  State<CheckoutScreen> createState() {
    return _CheckoutScreenState();
  }
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _receiverNameController =
  TextEditingController();

  final TextEditingController _phoneController =
  TextEditingController();

  final TextEditingController _addressController =
  TextEditingController();

  final TextEditingController _noteController =
  TextEditingController();

  late PaymentMethod _selectedPaymentMethod;

  @override
  void initState() {
    super.initState();

    _selectedPaymentMethod = PaymentMethod.values.first;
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

  String _getPaymentMethodName(
      PaymentMethod method,
      ) {
    switch (method.name) {
      case 'cashOnDelivery':
      case 'cod':
        return 'Thanh toán khi nhận hàng';

      case 'bankTransfer':
      case 'transfer':
        return 'Chuyển khoản ngân hàng';

      default:
        return method.name;
    }
  }

  IconData _getPaymentMethodIcon(
      PaymentMethod method,
      ) {
    switch (method.name) {
      case 'bankTransfer':
      case 'transfer':
        return Icons.account_balance_outlined;

      default:
        return Icons.payments_outlined;
    }
  }

  String? _validateReceiverName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập tên người nhận';
    }

    if (value.trim().length < 2) {
      return 'Tên người nhận không hợp lệ';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập số điện thoại';
    }

    final String phone = value.trim();

    final RegExp phoneRegex = RegExp(
      r'^(0|\+84)[0-9]{9,10}$',
    );

    if (!phoneRegex.hasMatch(phone)) {
      return 'Số điện thoại không hợp lệ';
    }

    return null;
  }

  String? _validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập địa chỉ nhận hàng';
    }

    if (value.trim().length < 5) {
      return 'Địa chỉ nhận hàng quá ngắn';
    }

    return null;
  }

  Future<void> _placeOrder() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.cartViewModel.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Giỏ hàng đang trống'),
        ),
      );

      return;
    }

    final DateTime now = DateTime.now();

    final List<OrderItem> orderItems =
    widget.cartViewModel.items.map((cartItem) {
      return OrderItem.fromCartItem(cartItem);
    }).toList();

    final OrderModel order = OrderModel(
      id: 'order_${now.millisecondsSinceEpoch}',
      userId: widget.userId,
      receiverName: _receiverNameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      note: _noteController.text.trim(),
      items: orderItems,
      totalAmount: widget.cartViewModel.totalPrice,
      paymentMethod: _selectedPaymentMethod,
      status: OrderStatus.pending,
      createdAt: now,
    );

    final bool success =
    await widget.orderViewModel.createOrder(order);

    if (!mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.orderViewModel.errorMessage ??
                'Không thể tạo đơn hàng',
          ),
        ),
      );

      return;
    }

    widget.cartViewModel.clearCart();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            size: 70,
            color: Colors.green,
          ),
          title: const Text(
            'Đặt hàng thành công',
            textAlign: TextAlign.center,
          ),
          content: Text(
            'Mã đơn hàng:\n${order.id}',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Hoàn thành'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _receiverNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _noteController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.cartViewModel,
        widget.orderViewModel,
      ]),
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Thanh toán'),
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
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin nhận hàng',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller:
                        _receiverNameController,
                        validator: _validateReceiverName,
                        textInputAction:
                        TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Tên người nhận',
                          prefixIcon: Icon(
                            Icons.person_outline,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _phoneController,
                        validator: _validatePhone,
                        keyboardType: TextInputType.phone,
                        textInputAction:
                        TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _addressController,
                        validator: _validateAddress,
                        maxLines: 3,
                        textInputAction:
                        TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Địa chỉ nhận hàng',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                          ),
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Ghi chú',
                          hintText:
                          'Ví dụ: Giao hàng vào buổi chiều',
                          prefixIcon: Icon(
                            Icons.note_alt_outlined,
                          ),
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 28),

                      const Text(
                        'Phương thức thanh toán',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Card(
                        child: Column(
                          children:
                          PaymentMethod.values.map(
                                (method) {
                              return RadioListTile<
                                  PaymentMethod>(
                                value: method,
                                groupValue:
                                _selectedPaymentMethod,
                                secondary: Icon(
                                  _getPaymentMethodIcon(
                                    method,
                                  ),
                                ),
                                title: Text(
                                  _getPaymentMethodName(
                                    method,
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value == null) {
                                    return;
                                  }

                                  setState(() {
                                    _selectedPaymentMethod =
                                        value;
                                  });
                                },
                              );
                            },
                          ).toList(),
                        ),
                      ),
                      const SizedBox(height: 28),

                      const Text(
                        'Thông tin đơn hàng',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildSummaryRow(
                                title: 'Số lượng sản phẩm',
                                value:
                                '${widget.cartViewModel.totalQuantity}',
                              ),
                              const SizedBox(height: 12),

                              _buildSummaryRow(
                                title: 'Tiền sản phẩm',
                                value: _formatPrice(
                                  widget
                                      .cartViewModel
                                      .totalPrice,
                                ),
                              ),
                              const SizedBox(height: 12),

                              const Divider(),
                              const SizedBox(height: 12),

                              _buildSummaryRow(
                                title: 'Tổng thanh toán',
                                value: _formatPrice(
                                  widget
                                      .cartViewModel
                                      .totalPrice,
                                ),
                                isTotal: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton.icon(
                          onPressed:
                          widget.orderViewModel.isLoading
                              ? null
                              : _placeOrder,
                          icon: widget
                              .orderViewModel.isLoading
                              ? const SizedBox(
                            width: 22,
                            height: 22,
                            child:
                            CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                              : const Icon(
                            Icons.shopping_bag_outlined,
                          ),
                          label: Text(
                            widget.orderViewModel.isLoading
                                ? 'ĐANG XỬ LÝ...'
                                : 'XÁC NHẬN ĐẶT HÀNG',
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

  Widget _buildSummaryRow({
    required String title,
    required String value,
    bool isTotal = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTotal ? 18 : 15,
              fontWeight:
              isTotal ? FontWeight.bold : null,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal
                ? Theme.of(context).colorScheme.primary
                : null,
          ),
        ),
      ],
    );
  }
}
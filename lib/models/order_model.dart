import 'order_item.dart';

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  shipping,
  completed,
  cancelled,
}

enum PaymentMethod {
  cashOnDelivery,
  bankTransfer,
}

class OrderModel {
  final String id;
  final String userId;
  final String receiverName;
  final String phone;
  final String address;
  final String note;
  final List<OrderItem> items;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.receiverName,
    required this.phone,
    required this.address,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.note = '',
  });

  int get totalQuantity {
    int total = 0;

    for (final item in items) {
      total += item.quantity;
    }

    return total;
  }

  String get statusName {
    switch (status) {
      case OrderStatus.pending:
        return 'Chờ xác nhận';

      case OrderStatus.confirmed:
        return 'Đã xác nhận';

      case OrderStatus.preparing:
        return 'Đang chuẩn bị hàng';

      case OrderStatus.shipping:
        return 'Đang giao hàng';

      case OrderStatus.completed:
        return 'Đã giao hàng';

      case OrderStatus.cancelled:
        return 'Đã hủy';
    }
  }

  String get paymentMethodName {
    switch (paymentMethod) {
      case PaymentMethod.cashOnDelivery:
        return 'Thanh toán khi nhận hàng';

      case PaymentMethod.bankTransfer:
        return 'Chuyển khoản ngân hàng';
    }
  }

  bool get canCancel {
    return status == OrderStatus.pending ||
        status == OrderStatus.confirmed;
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    String? receiverName,
    String? phone,
    String? address,
    String? note,
    List<OrderItem>? items,
    double? totalAmount,
    PaymentMethod? paymentMethod,
    OrderStatus? status,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      receiverName: receiverName ?? this.receiverName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      note: note ?? this.note,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory OrderModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    final rawItems = map['items'] as List<dynamic>? ?? [];

    return OrderModel(
      id: id,
      userId: map['userId']?.toString() ?? '',
      receiverName: map['receiverName']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      note: map['note']?.toString() ?? '',
      items: rawItems
          .map(
            (item) => OrderItem.fromMap(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList(),
      totalAmount:
      (map['totalAmount'] as num?)?.toDouble() ?? 0,
      paymentMethod: _paymentMethodFromString(
        map['paymentMethod']?.toString(),
      ),
      status: _statusFromString(
        map['status']?.toString(),
      ),
      createdAt: DateTime.tryParse(
        map['createdAt']?.toString() ?? '',
      ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'receiverName': receiverName,
      'phone': phone,
      'address': address,
      'note': note,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static OrderStatus _statusFromString(String? value) {
    return OrderStatus.values.firstWhere(
          (status) => status.name == value,
      orElse: () => OrderStatus.pending,
    );
  }

  static PaymentMethod _paymentMethodFromString(
      String? value,
      ) {
    return PaymentMethod.values.firstWhere(
          (method) => method.name == value,
      orElse: () => PaymentMethod.cashOnDelivery,
    );
  }
}
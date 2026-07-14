import '../models/order_model.dart';
import 'order_repository.dart';

class MockOrderRepository implements OrderRepository {
  // static giúp tất cả MockOrderRepository dùng chung danh sách đơn hàng.
  // Vì vậy đăng xuất rồi đăng nhập tài khoản khác vẫn còn dữ liệu.
  static final List<OrderModel> _sharedOrders = [];

  @override
  Future<List<OrderModel>> getOrders({
    required String userId,
  }) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 500),
    );

    final List<OrderModel> userOrders = _sharedOrders
        .where(
          (order) => order.userId == userId,
    )
        .toList();

    userOrders.sort(
          (first, second) {
        return second.createdAt.compareTo(
          first.createdAt,
        );
      },
    );

    return List<OrderModel>.unmodifiable(
      userOrders,
    );
  }

  @override
  Future<List<OrderModel>> getAllOrders() async {
    await Future<void>.delayed(
      const Duration(milliseconds: 500),
    );

    final List<OrderModel> allOrders =
    List<OrderModel>.from(_sharedOrders);

    allOrders.sort(
          (first, second) {
        return second.createdAt.compareTo(
          first.createdAt,
        );
      },
    );

    return List<OrderModel>.unmodifiable(
      allOrders,
    );
  }

  @override
  Future<void> createOrder(
      OrderModel order,
      ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 500),
    );

    final bool orderExists = _sharedOrders.any(
          (item) => item.id == order.id,
    );

    if (orderExists) {
      throw Exception(
        'Mã đơn hàng đã tồn tại',
      );
    }

    _sharedOrders.add(order);
  }

  @override
  Future<void> updateOrder(
      OrderModel order,
      ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 400),
    );

    final int index = _sharedOrders.indexWhere(
          (item) => item.id == order.id,
    );

    if (index == -1) {
      throw Exception(
        'Không tìm thấy đơn hàng',
      );
    }

    _sharedOrders[index] = order;
  }

  @override
  Future<void> cancelOrder(
      String orderId,
      ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 400),
    );

    final int index = _sharedOrders.indexWhere(
          (order) => order.id == orderId,
    );

    if (index == -1) {
      throw Exception(
        'Không tìm thấy đơn hàng',
      );
    }

    final OrderModel order = _sharedOrders[index];

    if (!order.canCancel) {
      throw Exception(
        'Đơn hàng này không thể hủy',
      );
    }

    _sharedOrders[index] = order.copyWith(
      status: OrderStatus.cancelled,
    );
  }
}
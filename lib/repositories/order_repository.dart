import '../models/order_model.dart';

abstract class OrderRepository {
  // Khách hàng xem đơn hàng của mình.
  Future<List<OrderModel>> getOrders({
    required String userId,
  });

  // Quản trị viên xem toàn bộ đơn hàng.
  Future<List<OrderModel>> getAllOrders();

  // Tạo đơn hàng.
  Future<void> createOrder(OrderModel order);

  // Cập nhật thông tin hoặc trạng thái đơn hàng.
  Future<void> updateOrder(OrderModel order);

  // Khách hàng hủy đơn hàng.
  Future<void> cancelOrder(String orderId);
}
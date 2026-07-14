import 'package:flutter/foundation.dart';

import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class OrderViewModel extends ChangeNotifier {
  OrderViewModel(this._orderRepository);

  final OrderRepository _orderRepository;

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders {
    return List.unmodifiable(_orders);
  }

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isEmpty => _orders.isEmpty;

  // Khách hàng lấy đơn hàng của mình.
  Future<void> loadOrders({
    required String userId,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _orders = await _orderRepository.getOrders(
        userId: userId,
      );
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
    } finally {
      _setLoading(false);
    }
  }

  // Quản trị viên lấy toàn bộ đơn hàng.
  Future<void> loadAllOrders() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _orders = await _orderRepository.getAllOrders();
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createOrder(
      OrderModel order,
      ) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _orderRepository.createOrder(order);

      _orders = await _orderRepository.getOrders(
        userId: order.userId,
      );

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateOrder(
      OrderModel order,
      ) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _orderRepository.updateOrder(order);

      final int index = _orders.indexWhere(
            (item) => item.id == order.id,
      );

      if (index >= 0) {
        _orders[index] = order;
      }

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateOrderStatus({
    required OrderModel order,
    required OrderStatus status,
  }) async {
    final OrderModel updatedOrder = order.copyWith(
      status: status,
    );

    return updateOrder(updatedOrder);
  }

  Future<bool> cancelOrder({
    required String orderId,
    required String userId,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _orderRepository.cancelOrder(orderId);

      _orders = await _orderRepository.getOrders(
        userId: userId,
      );

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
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
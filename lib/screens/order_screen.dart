import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../viewmodels/order_view_model.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({
    required this.viewModel,
    required this.userId,
    super.key,
  });

  final OrderViewModel viewModel;
  final String userId;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  @override
  void initState() {
    super.initState();

    widget.viewModel.loadOrders(
      userId: widget.userId,
    );
  }

  String _formatPrice(double price) {
    final String number = price.toStringAsFixed(0);
    final String reversed = number.split('').reversed.join();

    final List<String> groups = [];

    for (int index = 0; index < reversed.length; index += 3) {
      final int end = index + 3 < reversed.length
          ? index + 3
          : reversed.length;

      groups.add(
        reversed.substring(index, end),
      );
    }

    final String result = groups
        .map(
          (group) => group.split('').reversed.join(),
    )
        .toList()
        .reversed
        .join('.');

    return '$result đ';
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String hour = date.hour.toString().padLeft(2, '0');
    final String minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} - $hour:$minute';
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;

      case OrderStatus.confirmed:
        return Colors.blue;

      case OrderStatus.preparing:
        return Colors.deepPurple;

      case OrderStatus.shipping:
        return Colors.indigo;

      case OrderStatus.completed:
        return Colors.green;

      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  Future<void> _confirmCancelOrder(
      OrderModel order,
      ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hủy đơn hàng'),
          content: const Text(
            'Bạn có chắc chắn muốn hủy đơn hàng này không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Không'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Hủy đơn'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final bool success = await widget.viewModel.cancelOrder(
      orderId: order.id,
      userId: widget.userId,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã hủy đơn hàng'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể hủy đơn hàng',
          ),
        ),
      );
    }
  }

  void _showOrderDetail(OrderModel order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (bottomSheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Chi tiết đơn hàng',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                Text('Mã đơn: ${order.id}'),
                const SizedBox(height: 8),

                Text(
                  'Ngày đặt: ${_formatDate(order.createdAt)}',
                ),
                const SizedBox(height: 8),

                Text('Người nhận: ${order.receiverName}'),
                const SizedBox(height: 8),

                Text('Số điện thoại: ${order.phone}'),
                const SizedBox(height: 8),

                Text('Địa chỉ: ${order.address}'),
                const SizedBox(height: 8),

                Text(
                  'Thanh toán: ${order.paymentMethodName}',
                ),

                if (order.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Ghi chú: ${order.note}'),
                ],

                const Divider(height: 32),

                const Text(
                  'Sản phẩm',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                ...order.items.map((item) {
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.sports),
                      ),
                      title: Text(item.productName),
                      subtitle: Text(
                        'Số lượng: ${item.quantity}'
                            '${item.selectedSize != null ? '\nKích thước: ${item.selectedSize}' : ''}'
                            '${item.selectedColor != null ? '\nMàu sắc: ${item.selectedColor}' : ''}',
                      ),
                      trailing: Text(
                        _formatPrice(item.totalPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tổng thanh toán',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _formatPrice(order.totalAmount),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) {
        if (widget.viewModel.isLoading &&
            widget.viewModel.orders.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (widget.viewModel.errorMessage != null &&
            widget.viewModel.orders.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 70,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.viewModel.errorMessage!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      widget.viewModel.loadOrders(
                        userId: widget.userId,
                      );
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        if (widget.viewModel.orders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 90,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'Chưa có đơn hàng',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Các đơn hàng đã đặt sẽ hiển thị tại đây',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          );
        }

        final List<OrderModel> orders =
            widget.viewModel.orders;

        return RefreshIndicator(
          onRefresh: () {
            return widget.viewModel.loadOrders(
              userId: widget.userId,
            );
          },
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (context, index) {
              return const SizedBox(height: 12);
            },
            itemBuilder: (context, index) {
              final OrderModel order = orders[index];
              final Color statusColor =
              _getStatusColor(order.status);

              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    _showOrderDetail(order);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                order.id,
                                maxLines: 1,
                                overflow:
                                TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding:
                              const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius:
                                BorderRadius.circular(20),
                              ),
                              child: Text(
                                order.statusName,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        Text(
                          'Ngày đặt: ${_formatDate(order.createdAt)}',
                        ),
                        const SizedBox(height: 6),

                        Text(
                          '${order.totalQuantity} sản phẩm',
                        ),
                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Tổng tiền',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _formatPrice(
                                order.totalAmount,
                              ),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                FontWeight.bold,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary,
                              ),
                            ),
                          ],
                        ),

                        if (order.canCancel) ...[
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed:
                              widget.viewModel.isLoading
                                  ? null
                                  : () {
                                _confirmCancelOrder(
                                  order,
                                );
                              },
                              icon: const Icon(
                                Icons.cancel_outlined,
                              ),
                              label: const Text(
                                'Hủy đơn hàng',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
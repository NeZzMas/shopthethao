import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../viewmodels/order_view_model.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({
    required this.viewModel,
    super.key,
  });

  final OrderViewModel viewModel;

  @override
  State<AdminOrderScreen> createState() {
    return _AdminOrderScreenState();
  }
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  @override
  void initState() {
    super.initState();

    widget.viewModel.loadAllOrders();
  }

  String _formatPrice(double price) {
    final String number = price.toStringAsFixed(0);
    final String reversed = number.split('').reversed.join();

    final List<String> groups = [];

    for (int index = 0; index < reversed.length; index += 3) {
      final int end = index + 3 < reversed.length
          ? index + 3
          : reversed.length;

      groups.add(reversed.substring(index, end));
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

  String _getStatusName(OrderStatus status) {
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

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;

      case OrderStatus.confirmed:
        return Colors.blue;

      case OrderStatus.preparing:
        return Colors.purple;

      case OrderStatus.shipping:
        return Colors.indigo;

      case OrderStatus.completed:
        return Colors.green;

      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  Future<void> _changeOrderStatus(
      OrderModel order,
      OrderStatus newStatus,
      ) async {
    if (order.status == newStatus) {
      return;
    }

    final bool success =
    await widget.viewModel.updateOrderStatus(
      order: order,
      status: newStatus,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã cập nhật thành '
                '${_getStatusName(newStatus)}',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể cập nhật đơn hàng',
          ),
        ),
      );
    }
  }

  Future<void> _showStatusDialog(
      OrderModel order,
      ) async {
    OrderStatus selectedStatus = order.status;

    final OrderStatus? result =
    await showDialog<OrderStatus>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Cập nhật trạng thái',
              ),
              content: DropdownButtonFormField<OrderStatus>(
                value: selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Trạng thái đơn hàng',
                  border: OutlineInputBorder(),
                ),
                items: OrderStatus.values.map((status) {
                  return DropdownMenuItem<OrderStatus>(
                    value: status,
                    child: Text(
                      _getStatusName(status),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setDialogState(() {
                    selectedStatus = value;
                  });
                },
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(
                      selectedStatus,
                    );
                  },
                  child: const Text('Cập nhật'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) {
      return;
    }

    await _changeOrderStatus(
      order,
      result,
    );
  }

  void _showOrderDetail(OrderModel order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (bottomSheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          minChildSize: 0.5,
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
                const SizedBox(height: 18),

                Text(
                  'Mã đơn: ${order.id}',
                ),
                const SizedBox(height: 8),

                Text(
                  'Mã khách hàng: ${order.userId}',
                ),
                const SizedBox(height: 8),

                Text(
                  'Ngày đặt: ${_formatDate(order.createdAt)}',
                ),
                const SizedBox(height: 8),

                Text(
                  'Người nhận: ${order.receiverName}',
                ),
                const SizedBox(height: 8),

                Text(
                  'Số điện thoại: ${order.phone}',
                ),
                const SizedBox(height: 8),

                Text(
                  'Địa chỉ: ${order.address}',
                ),
                const SizedBox(height: 8),

                Text(
                  'Thanh toán: ${order.paymentMethodName}',
                ),

                if (order.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Ghi chú: ${order.note}',
                  ),
                ],

                const Divider(height: 32),

                const Text(
                  'Danh sách sản phẩm',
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
                        child: Icon(
                          Icons.sports,
                        ),
                      ),
                      title: Text(
                        item.productName,
                      ),
                      subtitle: Text(
                        'Số lượng: ${item.quantity}'
                            '${item.selectedSize != null ? '\nKích thước: ${item.selectedSize}' : ''}'
                            '${item.selectedColor != null ? '\nMàu sắc: ${item.selectedColor}' : ''}',
                      ),
                      trailing: Text(
                        _formatPrice(
                          item.totalPrice,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 18),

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
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(
                        bottomSheetContext,
                      ).pop();

                      _showStatusDialog(order);
                    },
                    icon: const Icon(
                      Icons.edit_outlined,
                    ),
                    label: const Text(
                      'CẬP NHẬT TRẠNG THÁI',
                    ),
                  ),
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
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Quản lý đơn hàng',
            ),
            centerTitle: true,
          ),
          body: _buildBody(),
        );
      },
    );
  }

  Widget _buildBody() {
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
                onPressed:
                widget.viewModel.loadAllOrders,
                child: const Text(
                  'Thử lại',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final List<OrderModel> orders =
        widget.viewModel.orders;

    if (orders.isEmpty) {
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
              'Đơn hàng của khách hàng sẽ xuất hiện tại đây',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.viewModel.loadAllOrders,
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
                            color: statusColor.withOpacity(
                              0.12,
                            ),
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getStatusName(
                              order.status,
                            ),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(
                      'Khách hàng: ${order.receiverName}',
                    ),
                    const SizedBox(height: 5),

                    Text(
                      'Số điện thoại: ${order.phone}',
                    ),
                    const SizedBox(height: 5),

                    Text(
                      'Ngày đặt: ${_formatDate(order.createdAt)}',
                    ),
                    const SizedBox(height: 5),

                    Text(
                      '${order.totalQuantity} sản phẩm',
                    ),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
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
                        OutlinedButton.icon(
                          onPressed:
                          widget.viewModel.isLoading
                              ? null
                              : () {
                            _showStatusDialog(
                              order,
                            );
                          },
                          icon: const Icon(
                            Icons.edit_outlined,
                          ),
                          label: const Text(
                            'Cập nhật',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
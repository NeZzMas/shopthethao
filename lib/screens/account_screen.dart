import 'package:flutter/material.dart';

import '../models/app_user.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    required this.user,
    required this.onLogout,
    required this.onEditProfile,
    required this.onChangePassword,
    this.onOpenProductManagement,
    this.onOpenOrderManagement,
    super.key,
  });

  final AppUser user;

  final VoidCallback onLogout;
  final VoidCallback onEditProfile;
  final VoidCallback onChangePassword;

  final VoidCallback? onOpenProductManagement;
  final VoidCallback? onOpenOrderManagement;

  Future<void> _confirmLogout(
      BuildContext context,
      ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Đăng xuất'),
          content: const Text(
            'Bạn có chắc chắn muốn đăng xuất không?',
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
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 550,
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                child: Icon(
                  user.isAdmin
                      ? Icons.admin_panel_settings
                      : Icons.person,
                  size: 65,
                  color: Theme.of(context)
                      .colorScheme
                      .primary,
                ),
              ),
              const SizedBox(height: 16),

              Text(
                user.fullName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              Text(
                user.email,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: user.isAdmin
                      ? Colors.orange.shade100
                      : Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.isAdmin
                      ? 'Quản trị viên'
                      : 'Khách hàng',
                  style: TextStyle(
                    color: user.isAdmin
                        ? Colors.orange.shade900
                        : Colors.blue.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.phone_outlined,
                      ),
                      title: const Text(
                        'Số điện thoại',
                      ),
                      subtitle: Text(
                        user.phone.isEmpty
                            ? 'Chưa cập nhật'
                            : user.phone,
                      ),
                    ),
                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(
                        Icons.location_on_outlined,
                      ),
                      title: const Text('Địa chỉ'),
                      subtitle: Text(
                        user.address.isEmpty
                            ? 'Chưa cập nhật'
                            : user.address,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (user.isAdmin) ...[
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.inventory_2_outlined,
                          color: Colors.orange,
                        ),
                        title: const Text(
                          'Quản lý sản phẩm',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text(
                          'Thêm, sửa và xóa sản phẩm',
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                        ),
                        onTap: onOpenProductManagement,
                      ),
                      const Divider(height: 1),

                      ListTile(
                        leading: const Icon(
                          Icons.receipt_long_outlined,
                          color: Colors.orange,
                        ),
                        title: const Text(
                          'Quản lý đơn hàng',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text(
                          'Xem và cập nhật trạng thái đơn hàng',
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                        ),
                        onTap: onOpenOrderManagement,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.edit_outlined,
                      ),
                      title: const Text(
                        'Chỉnh sửa thông tin',
                      ),
                      subtitle: const Text(
                        'Cập nhật họ tên, số điện thoại và địa chỉ',
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                      onTap: onEditProfile,
                    ),
                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(
                        Icons.lock_outline,
                      ),
                      title: const Text(
                        'Đổi mật khẩu',
                      ),
                      subtitle: const Text(
                        'Thay đổi mật khẩu đăng nhập',
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                      onTap: onChangePassword,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _confirmLogout(context);
                  },
                  icon: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  label: const Text(
                    'ĐĂNG XUẤT',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
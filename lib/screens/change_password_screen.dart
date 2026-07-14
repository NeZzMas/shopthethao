import 'package:flutter/material.dart';

import '../viewmodels/auth_view_model.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({
    required this.viewModel,
    super.key,
  });

  final AuthViewModel viewModel;

  @override
  State<ChangePasswordScreen> createState() {
    return _ChangePasswordScreenState();
  }
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final TextEditingController _currentPasswordController =
  TextEditingController();

  final TextEditingController _newPasswordController =
  TextEditingController();

  final TextEditingController _confirmPasswordController =
  TextEditingController();

  bool _hideCurrentPassword = true;
  bool _hideNewPassword = true;
  bool _hideConfirmPassword = true;

  String? _validateCurrentPassword(String? value) {
    final String password = value?.trim() ?? '';

    if (password.isEmpty) {
      return 'Vui lòng nhập mật khẩu hiện tại';
    }

    return null;
  }

  String? _validateNewPassword(String? value) {
    final String password = value?.trim() ?? '';

    if (password.isEmpty) {
      return 'Vui lòng nhập mật khẩu mới';
    }

    if (password.length < 6) {
      return 'Mật khẩu mới phải có ít nhất 6 ký tự';
    }

    if (password ==
        _currentPasswordController.text.trim()) {
      return 'Mật khẩu mới phải khác mật khẩu hiện tại';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final String confirmPassword =
        value?.trim() ?? '';

    if (confirmPassword.isEmpty) {
      return 'Vui lòng xác nhận mật khẩu mới';
    }

    if (confirmPassword !=
        _newPasswordController.text.trim()) {
      return 'Mật khẩu xác nhận không khớp';
    }

    return null;
  }

  Future<void> _changePassword() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final bool success =
    await widget.viewModel.changePassword(
      currentPassword:
      _currentPasswordController.text.trim(),
      newPassword:
      _newPasswordController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể đổi mật khẩu',
          ),
        ),
      );

      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            size: 65,
            color: Colors.green,
          ),
          title: const Text(
            'Đổi mật khẩu thành công',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Bạn có thể sử dụng mật khẩu mới '
                'cho lần đăng nhập tiếp theo.',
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
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Đổi mật khẩu'),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 600,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 52,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        child: Icon(
                          Icons.lock_reset,
                          size: 58,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Thay đổi mật khẩu',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      const Text(
                        'Mật khẩu mới phải có ít nhất 6 ký tự.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 28),

                      TextFormField(
                        controller:
                        _currentPasswordController,
                        obscureText:
                        _hideCurrentPassword,
                        validator:
                        _validateCurrentPassword,
                        textInputAction:
                        TextInputAction.next,
                        decoration: InputDecoration(
                          labelText:
                          'Mật khẩu hiện tại',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                          ),
                          suffixIcon: IconButton(
                            tooltip:
                            _hideCurrentPassword
                                ? 'Hiện mật khẩu'
                                : 'Ẩn mật khẩu',
                            onPressed: () {
                              setState(() {
                                _hideCurrentPassword =
                                !_hideCurrentPassword;
                              });
                            },
                            icon: Icon(
                              _hideCurrentPassword
                                  ? Icons.visibility_outlined
                                  : Icons
                                  .visibility_off_outlined,
                            ),
                          ),
                          border:
                          const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller:
                        _newPasswordController,
                        obscureText: _hideNewPassword,
                        validator: _validateNewPassword,
                        textInputAction:
                        TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu mới',
                          prefixIcon: const Icon(
                            Icons.password_outlined,
                          ),
                          suffixIcon: IconButton(
                            tooltip: _hideNewPassword
                                ? 'Hiện mật khẩu'
                                : 'Ẩn mật khẩu',
                            onPressed: () {
                              setState(() {
                                _hideNewPassword =
                                !_hideNewPassword;
                              });
                            },
                            icon: Icon(
                              _hideNewPassword
                                  ? Icons.visibility_outlined
                                  : Icons
                                  .visibility_off_outlined,
                            ),
                          ),
                          border:
                          const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller:
                        _confirmPasswordController,
                        obscureText:
                        _hideConfirmPassword,
                        validator:
                        _validateConfirmPassword,
                        textInputAction:
                        TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (!widget
                              .viewModel.isLoading) {
                            _changePassword();
                          }
                        },
                        decoration: InputDecoration(
                          labelText:
                          'Xác nhận mật khẩu mới',
                          prefixIcon: const Icon(
                            Icons.verified_user_outlined,
                          ),
                          suffixIcon: IconButton(
                            tooltip:
                            _hideConfirmPassword
                                ? 'Hiện mật khẩu'
                                : 'Ẩn mật khẩu',
                            onPressed: () {
                              setState(() {
                                _hideConfirmPassword =
                                !_hideConfirmPassword;
                              });
                            },
                            icon: Icon(
                              _hideConfirmPassword
                                  ? Icons.visibility_outlined
                                  : Icons
                                  .visibility_off_outlined,
                            ),
                          ),
                          border:
                          const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed:
                          widget.viewModel.isLoading
                              ? null
                              : _changePassword,
                          icon: widget
                              .viewModel.isLoading
                              ? const SizedBox(
                            width: 22,
                            height: 22,
                            child:
                            CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                              : const Icon(
                            Icons.save_outlined,
                          ),
                          label: Text(
                            widget.viewModel.isLoading
                                ? 'ĐANG CẬP NHẬT...'
                                : 'ĐỔI MẬT KHẨU',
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
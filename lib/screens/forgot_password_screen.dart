import 'package:flutter/material.dart';

import '../viewmodels/auth_view_model.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    required this.viewModel,
    super.key,
  });

  final AuthViewModel viewModel;

  @override
  State<ForgotPasswordScreen> createState() {
    return _ForgotPasswordScreenState();
  }
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final TextEditingController _emailController =
  TextEditingController();

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Vui lòng nhập email';
    }

    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Email không hợp lệ';
    }

    return null;
  }

  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final bool success =
    await widget.viewModel.forgotPassword(
      email: _emailController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể đặt lại mật khẩu',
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
            Icons.mark_email_read_outlined,
            size: 65,
            color: Colors.green,
          ),
          title: const Text(
            'Đặt lại mật khẩu thành công',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Trong bản Mock, mật khẩu của tài khoản '
                'đã được đặt lại thành:\n\n'
                '123456',
            textAlign: TextAlign.center,
          ),
          actionsAlignment:
          MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                'Quay lại đăng nhập',
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop(
      _emailController.text.trim(),
    );
  }

  void _fillCustomerEmail() {
    setState(() {
      _emailController.text =
      'customer@sportshop.vn';
    });
  }

  void _fillAdminEmail() {
    setState(() {
      _emailController.text =
      'admin@sportshop.vn';
    });
  }

  @override
  void dispose() {
    _emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Quên mật khẩu',
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 550,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 58,
                          backgroundColor:
                          Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          child: Icon(
                            Icons.lock_reset,
                            size: 68,
                            color: Theme.of(context)
                                .colorScheme
                                .primary,
                          ),
                        ),
                        const SizedBox(height: 22),

                        const Text(
                          'Khôi phục mật khẩu',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),

                        const Text(
                          'Nhập email đã đăng ký để đặt lại mật khẩu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 30),

                        TextFormField(
                          controller:
                          _emailController,
                          validator: _validateEmail,
                          enabled: !widget
                              .viewModel.isLoading,
                          keyboardType:
                          TextInputType
                              .emailAddress,
                          textInputAction:
                          TextInputAction.done,
                          autocorrect: false,
                          onFieldSubmitted: (_) {
                            if (!widget
                                .viewModel.isLoading) {
                              _resetPassword();
                            }
                          },
                          decoration:
                          const InputDecoration(
                            labelText: 'Email',
                            hintText:
                            'Nhập email của bạn',
                            prefixIcon: Icon(
                              Icons.email_outlined,
                            ),
                            border:
                            OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 22),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton.icon(
                            onPressed: widget
                                .viewModel.isLoading
                                ? null
                                : _resetPassword,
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
                              Icons
                                  .send_outlined,
                            ),
                            label: Text(
                              widget.viewModel.isLoading
                                  ? 'ĐANG XỬ LÝ...'
                                  : 'ĐẶT LẠI MẬT KHẨU',
                              style: const TextStyle(
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        TextButton.icon(
                          onPressed: widget
                              .viewModel.isLoading
                              ? null
                              : () {
                            Navigator.of(context)
                                .pop();
                          },
                          icon: const Icon(
                            Icons.arrow_back,
                          ),
                          label: const Text(
                            'Quay lại đăng nhập',
                          ),
                        ),
                        const SizedBox(height: 28),

                        const Row(
                          children: [
                            Expanded(
                              child: Divider(),
                            ),
                            Padding(
                              padding:
                              EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'Email dùng thử',
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading:
                                const CircleAvatar(
                                  child: Icon(
                                    Icons
                                        .person_outline,
                                  ),
                                ),
                                title: const Text(
                                  'Khách hàng',
                                ),
                                subtitle: const Text(
                                  'customer@sportshop.vn',
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                ),
                                onTap: widget
                                    .viewModel
                                    .isLoading
                                    ? null
                                    : _fillCustomerEmail,
                              ),
                              const Divider(height: 1),

                              ListTile(
                                leading:
                                const CircleAvatar(
                                  child: Icon(
                                    Icons
                                        .admin_panel_settings_outlined,
                                  ),
                                ),
                                title: const Text(
                                  'Quản trị viên',
                                ),
                                subtitle: const Text(
                                  'admin@sportshop.vn',
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                ),
                                onTap: widget
                                    .viewModel
                                    .isLoading
                                    ? null
                                    : _fillAdminEmail,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        Container(
                          width: double.infinity,
                          padding:
                          const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors
                                .orange.shade50,
                            borderRadius:
                            BorderRadius.circular(
                              12,
                            ),
                            border: Border.all(
                              color: Colors
                                  .orange.shade200,
                            ),
                          ),
                          child: const Row(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.orange,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Bản Mock không gửi email thật. '
                                      'Sau khi khôi phục, mật khẩu '
                                      'sẽ trở về 123456.',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
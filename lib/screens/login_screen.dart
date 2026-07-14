import 'package:flutter/material.dart';

import '../viewmodels/auth_view_model.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.viewModel,
    super.key,
  });

  final AuthViewModel viewModel;

  @override
  State<LoginScreen> createState() {
    return _LoginScreenState();
  }
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  bool _hidePassword = true;
  bool _rememberAccount = false;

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

  String? _validatePassword(String? value) {
    final String password = value ?? '';

    if (password.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }

    if (password.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }

    return null;
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final bool success = await widget.viewModel.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể đăng nhập',
          ),
        ),
      );
    }

    // Khi đăng nhập thành công, app.dart tự chuyển
    // từ LoginScreen sang MainLayout.
  }

  Future<void> _openRegisterScreen() async {
    widget.viewModel.clearError();

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) {
          return RegisterScreen(
            viewModel: widget.viewModel,
          );
        },
      ),
    );
  }

  Future<void> _openForgotPasswordScreen() async {
    widget.viewModel.clearError();

    final String? resetEmail =
    await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (context) {
          return ForgotPasswordScreen(
            viewModel: widget.viewModel,
          );
        },
      ),
    );

    if (!mounted || resetEmail == null) {
      return;
    }

    setState(() {
      _emailController.text = resetEmail;
      _passwordController.text = '123456';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Mật khẩu đã được đặt lại thành 123456',
        ),
      ),
    );
  }

  void _useCustomerAccount() {
    setState(() {
      _emailController.text =
      'customer@sportshop.vn';

      _passwordController.text = '123456';
    });
  }

  void _useAdminAccount() {
    setState(() {
      _emailController.text =
      'admin@sportshop.vn';

      _passwordController.text = '123456';
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) {
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 500,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          child: Icon(
                            Icons.sports_basketball,
                            size: 70,
                            color: Theme.of(context)
                                .colorScheme
                                .primary,
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          'SPORT SHOP',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),

                        const Text(
                          'Đăng nhập để tiếp tục mua sắm',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 32),

                        TextFormField(
                          controller: _emailController,
                          validator: _validateEmail,
                          enabled:
                          !widget.viewModel.isLoading,
                          keyboardType:
                          TextInputType.emailAddress,
                          textInputAction:
                          TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [
                            AutofillHints.email,
                          ],
                          decoration:
                          const InputDecoration(
                            labelText: 'Email',
                            hintText: 'Nhập email của bạn',
                            prefixIcon: Icon(
                              Icons.email_outlined,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller:
                          _passwordController,
                          validator: _validatePassword,
                          enabled:
                          !widget.viewModel.isLoading,
                          obscureText: _hidePassword,
                          textInputAction:
                          TextInputAction.done,
                          autofillHints: const [
                            AutofillHints.password,
                          ],
                          onFieldSubmitted: (_) {
                            if (!widget
                                .viewModel.isLoading) {
                              _login();
                            }
                          },
                          decoration: InputDecoration(
                            labelText: 'Mật khẩu',
                            hintText:
                            'Nhập mật khẩu của bạn',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                            ),
                            suffixIcon: IconButton(
                              tooltip: _hidePassword
                                  ? 'Hiện mật khẩu'
                                  : 'Ẩn mật khẩu',
                              onPressed: () {
                                setState(() {
                                  _hidePassword =
                                  !_hidePassword;
                                });
                              },
                              icon: Icon(
                                _hidePassword
                                    ? Icons
                                    .visibility_outlined
                                    : Icons
                                    .visibility_off_outlined,
                              ),
                            ),
                            border:
                            const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 6),

                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding:
                                EdgeInsets.zero,
                                dense: true,
                                controlAffinity:
                                ListTileControlAffinity
                                    .leading,
                                value: _rememberAccount,
                                title: const Text(
                                  'Ghi nhớ tài khoản',
                                ),
                                onChanged: widget
                                    .viewModel.isLoading
                                    ? null
                                    : (value) {
                                  setState(() {
                                    _rememberAccount =
                                        value ??
                                            false;
                                  });
                                },
                              ),
                            ),

                            TextButton(
                              onPressed: widget
                                  .viewModel.isLoading
                                  ? null
                                  : _openForgotPasswordScreen,
                              child: const Text(
                                'Quên mật khẩu?',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton.icon(
                            onPressed: widget
                                .viewModel.isLoading
                                ? null
                                : _login,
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
                              Icons.login,
                            ),
                            label: Text(
                              widget.viewModel.isLoading
                                  ? 'ĐANG ĐĂNG NHẬP...'
                                  : 'ĐĂNG NHẬP',
                              style: const TextStyle(
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: widget
                                .viewModel.isLoading
                                ? null
                                : _openRegisterScreen,
                            icon: const Icon(
                              Icons.person_add_outlined,
                            ),
                            label: const Text(
                              'ĐĂNG KÝ TÀI KHOẢN',
                              style: TextStyle(
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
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
                                'Tài khoản dùng thử',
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
                        const SizedBox(height: 16),

                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading:
                                const CircleAvatar(
                                  child: Icon(
                                    Icons.person_outline,
                                  ),
                                ),
                                title: const Text(
                                  'Tài khoản khách hàng',
                                ),
                                subtitle: const Text(
                                  'customer@sportshop.vn\n'
                                      'Mật khẩu: 123456',
                                ),
                                isThreeLine: true,
                                trailing: const Icon(
                                  Icons.chevron_right,
                                ),
                                onTap: widget
                                    .viewModel.isLoading
                                    ? null
                                    : _useCustomerAccount,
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
                                  'Tài khoản quản trị',
                                ),
                                subtitle: const Text(
                                  'admin@sportshop.vn\n'
                                      'Mật khẩu: 123456',
                                ),
                                isThreeLine: true,
                                trailing: const Icon(
                                  Icons.chevron_right,
                                ),
                                onTap: widget
                                    .viewModel.isLoading
                                    ? null
                                    : _useAdminAccount,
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
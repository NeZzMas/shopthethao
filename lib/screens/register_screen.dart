import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../viewmodels/auth_view_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    required this.viewModel,
    super.key,
  });

  final AuthViewModel viewModel;

  @override
  State<RegisterScreen> createState() {
    return _RegisterScreenState();
  }
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  final TextEditingController _fullNameController =
  TextEditingController();

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _phoneController =
  TextEditingController();

  final TextEditingController _addressController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  final TextEditingController _confirmPasswordController =
  TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _acceptTerms = false;

  String? _validateFullName(String? value) {
    final String fullName = value?.trim() ?? '';

    if (fullName.isEmpty) {
      return 'Vui lòng nhập họ và tên';
    }

    if (fullName.length < 2) {
      return 'Họ và tên không hợp lệ';
    }

    return null;
  }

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

  String? _validatePhone(String? value) {
    final String phone = value?.trim() ?? '';

    // Số điện thoại không bắt buộc.
    if (phone.isEmpty) {
      return null;
    }

    final RegExp phoneRegex = RegExp(
      r'^0[0-9]{9}$',
    );

    if (!phoneRegex.hasMatch(phone)) {
      return 'Số điện thoại phải gồm 10 chữ số';
    }

    return null;
  }

  String? _validateAddress(String? value) {
    final String address = value?.trim() ?? '';

    // Địa chỉ không bắt buộc.
    if (address.isEmpty) {
      return null;
    }

    if (address.length < 5) {
      return 'Địa chỉ quá ngắn';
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

  String? _validateConfirmPassword(String? value) {
    final String confirmPassword = value ?? '';

    if (confirmPassword.isEmpty) {
      return 'Vui lòng xác nhận mật khẩu';
    }

    if (confirmPassword != _passwordController.text) {
      return 'Mật khẩu xác nhận không khớp';
    }

    return null;
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bạn cần đồng ý với điều khoản sử dụng',
          ),
        ),
      );

      return;
    }

    final bool success =
    await widget.viewModel.register(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.viewModel.errorMessage ??
                'Không thể đăng ký tài khoản',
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
            'Đăng ký thành công',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Tài khoản đã được tạo thành công.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Tiếp tục'),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }

    // Trở về màn hình chính sau khi đăng ký.
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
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
            title: const Text('Đăng ký tài khoản'),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 620,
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
                          Icons.person_add_alt_1,
                          size: 55,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                        ),
                      ),
                      const SizedBox(height: 18),

                      const Text(
                        'Tạo tài khoản mới',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      const Text(
                        'Đăng ký để mua sắm và theo dõi đơn hàng.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 28),

                      TextFormField(
                        controller: _fullNameController,
                        validator: _validateFullName,
                        textCapitalization:
                        TextCapitalization.words,
                        textInputAction:
                        TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          prefixIcon: Icon(
                            Icons.person_outline,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _emailController,
                        validator: _validateEmail,
                        keyboardType:
                        TextInputType.emailAddress,
                        textInputAction:
                        TextInputAction.next,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(
                            Icons.email_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _phoneController,
                        validator: _validatePhone,
                        keyboardType: TextInputType.phone,
                        textInputAction:
                        TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter
                              .digitsOnly,
                          LengthLimitingTextInputFormatter(
                            10,
                          ),
                        ],
                        decoration: const InputDecoration(
                          labelText:
                          'Số điện thoại (không bắt buộc)',
                          hintText: 'Ví dụ: 0912345678',
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _addressController,
                        validator: _validateAddress,
                        maxLines: 3,
                        textCapitalization:
                        TextCapitalization.sentences,
                        textInputAction:
                        TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText:
                          'Địa chỉ (không bắt buộc)',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                          ),
                          border: OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _passwordController,
                        validator: _validatePassword,
                        obscureText: _hidePassword,
                        textInputAction:
                        TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Mật khẩu',
                          helperText:
                          'Mật khẩu có ít nhất 6 ký tự',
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
                        validator:
                        _validateConfirmPassword,
                        obscureText:
                        _hideConfirmPassword,
                        textInputAction:
                        TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (!widget
                              .viewModel.isLoading) {
                            _register();
                          }
                        },
                        decoration: InputDecoration(
                          labelText:
                          'Xác nhận mật khẩu',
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
                      const SizedBox(height: 10),

                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _acceptTerms,
                        controlAffinity:
                        ListTileControlAffinity.leading,
                        title: const Text(
                          'Tôi đồng ý với điều khoản sử dụng '
                              'và chính sách bảo mật.',
                        ),
                        onChanged: (value) {
                          setState(() {
                            _acceptTerms = value ?? false;
                          });
                        },
                      ),
                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed:
                          widget.viewModel.isLoading
                              ? null
                              : _register,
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
                            Icons.person_add_outlined,
                          ),
                          label: Text(
                            widget.viewModel.isLoading
                                ? 'ĐANG ĐĂNG KÝ...'
                                : 'ĐĂNG KÝ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextButton(
                        onPressed:
                        widget.viewModel.isLoading
                            ? null
                            : () {
                          Navigator.of(context)
                              .pop();
                        },
                        child: const Text(
                          'Đã có tài khoản? Đăng nhập',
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
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_user.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    required this.user,
    super.key,
  });

  final AppUser user;

  @override
  State<EditProfileScreen> createState() {
    return _EditProfileScreenState();
  }
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();

    _fullNameController = TextEditingController(
      text: widget.user.fullName,
    );

    _phoneController = TextEditingController(
      text: widget.user.phone,
    );

    _addressController = TextEditingController(
      text: widget.user.address,
    );
  }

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

  String? _validatePhone(String? value) {
    final String phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Vui lòng nhập số điện thoại';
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

    if (address.isEmpty) {
      return 'Vui lòng nhập địa chỉ';
    }

    if (address.length < 5) {
      return 'Địa chỉ quá ngắn';
    }

    return null;
  }

  void _saveProfile() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final AppUser updatedUser = widget.user.copyWith(
      fullName: _fullNameController.text.trim(),
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
    );

    Navigator.of(context).pop(updatedUser);
  }

  Future<bool> _confirmExit() async {
    final bool hasChanged =
        _fullNameController.text.trim() !=
            widget.user.fullName ||
            _phoneController.text.trim() !=
                widget.user.phone ||
            _addressController.text.trim() !=
                widget.user.address;

    if (!hasChanged) {
      return true;
    }

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hủy chỉnh sửa'),
          content: const Text(
            'Thông tin chưa được lưu. Bạn có muốn thoát không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Ở lại'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Thoát'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _handleBack() async {
    final bool canExit = await _confirmExit();

    if (!mounted || !canExit) {
      return;
    }

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (
          bool didPop,
          Object? result,
          ) async {
        if (!didPop) {
          await _handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chỉnh sửa thông tin'),
          centerTitle: true,
          leading: IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back),
          ),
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
                      radius: 55,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      child: Icon(
                        Icons.person,
                        size: 65,
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                    ),
                    const SizedBox(height: 28),

                    TextFormField(
                      controller: _fullNameController,
                      validator: _validateFullName,
                      textInputAction: TextInputAction.next,
                      textCapitalization:
                      TextCapitalization.words,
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
                      initialValue: widget.user.email,
                      enabled: false,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(
                          Icons.email_outlined,
                        ),
                        border: OutlineInputBorder(),
                        helperText:
                        'Email đăng nhập không thể thay đổi',
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _phoneController,
                      validator: _validatePhone,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Số điện thoại',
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
                      decoration: const InputDecoration(
                        labelText: 'Địa chỉ',
                        prefixIcon: Icon(
                          Icons.location_on_outlined,
                        ),
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _saveProfile,
                        icon: const Icon(
                          Icons.save_outlined,
                        ),
                        label: const Text(
                          'LƯU THÔNG TIN',
                          style: TextStyle(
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
      ),
    );
  }
}
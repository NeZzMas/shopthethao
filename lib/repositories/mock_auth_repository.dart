import '../models/app_user.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  static const String customerEmail =
      'customer@sportshop.vn';

  static const String adminEmail =
      'admin@sportshop.vn';

  static const String demoPassword = '123456';
  static const String defaultPassword = demoPassword;

  static const AppUser _defaultCustomer = AppUser(
    id: 'customer-001',
    fullName: 'Khách hàng Sport Shop',
    email: customerEmail,
    phone: '0912345678',
    address: 'Thành phố Hồ Chí Minh',
    role: UserRole.customer,
  );

  static const AppUser _defaultAdmin = AppUser(
    id: 'admin-001',
    fullName: 'Quản trị viên Sport Shop',
    email: adminEmail,
    phone: '0987654321',
    address: 'Thành phố Hồ Chí Minh',
    role: UserRole.admin,
  );

  // Dùng static để dữ liệu được giữ lại khi đăng xuất
  // rồi đăng nhập lại trong cùng một phiên chạy ứng dụng.
  static final Map<String, AppUser> _users = {
    _defaultCustomer.id: _defaultCustomer,
    _defaultAdmin.id: _defaultAdmin,
  };

  static final Map<String, String> _passwords = {
    _defaultCustomer.id: defaultPassword,
    _defaultAdmin.id: defaultPassword,
  };

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 700),
    );

    final String normalizedEmail =
    email.trim().toLowerCase();

    final AppUser? selectedUser =
    _findUserByEmail(normalizedEmail);

    if (selectedUser == null) {
      throw Exception(
        'Email hoặc mật khẩu không đúng',
      );
    }

    final String? savedPassword =
    _passwords[selectedUser.id];

    if (savedPassword != password) {
      throw Exception(
        'Email hoặc mật khẩu không đúng',
      );
    }

    _currentUser = selectedUser;

    return selectedUser;
  }

  @override
  Future<AppUser> signUp({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 800),
    );

    final String normalizedName = fullName.trim();
    final String normalizedEmail =
    email.trim().toLowerCase();
    final String normalizedPhone = phone.trim();
    final String normalizedAddress = address.trim();

    if (normalizedName.length < 2) {
      throw Exception(
        'Họ và tên không hợp lệ',
      );
    }

    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(normalizedEmail)) {
      throw Exception(
        'Email không hợp lệ',
      );
    }

    if (password.length < 6) {
      throw Exception(
        'Mật khẩu phải có ít nhất 6 ký tự',
      );
    }

    if (normalizedPhone.isNotEmpty) {
      final RegExp phoneRegex = RegExp(
        r'^0[0-9]{9}$',
      );

      if (!phoneRegex.hasMatch(normalizedPhone)) {
        throw Exception(
          'Số điện thoại phải gồm 10 chữ số',
        );
      }
    }

    final AppUser? existingUser =
    _findUserByEmail(normalizedEmail);

    if (existingUser != null) {
      throw Exception(
        'Email này đã được sử dụng',
      );
    }

    final String userId =
        'customer_${DateTime.now().millisecondsSinceEpoch}';

    final AppUser newUser = AppUser(
      id: userId,
      fullName: normalizedName,
      email: normalizedEmail,
      phone: normalizedPhone,
      address: normalizedAddress,
      role: UserRole.customer,
    );

    _users[userId] = newUser;
    _passwords[userId] = password;
    _currentUser = newUser;

    return newUser;
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(
      const Duration(milliseconds: 300),
    );

    _currentUser = null;
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 600),
    );

    final String? savedPassword =
    _passwords[userId];

    if (savedPassword == null) {
      throw Exception(
        'Không tìm thấy tài khoản',
      );
    }

    if (currentPassword != savedPassword) {
      throw Exception(
        'Mật khẩu hiện tại không đúng',
      );
    }

    if (newPassword.length < 6) {
      throw Exception(
        'Mật khẩu mới phải có ít nhất 6 ký tự',
      );
    }

    if (newPassword == currentPassword) {
      throw Exception(
        'Mật khẩu mới phải khác mật khẩu hiện tại',
      );
    }

    _passwords[userId] = newPassword;
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 800),
    );

    final String normalizedEmail =
    email.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      throw Exception(
        'Vui lòng nhập email',
      );
    }

    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(normalizedEmail)) {
      throw Exception(
        'Email không hợp lệ',
      );
    }

    final AppUser? user =
    _findUserByEmail(normalizedEmail);

    if (user == null) {
      throw Exception(
        'Không tìm thấy tài khoản sử dụng email này',
      );
    }

    // Bản Mock không gửi email thật.
    // Mật khẩu được đặt lại thành 123456.
    _passwords[user.id] = defaultPassword;
  }

  @override
  Future<AppUser> updateProfile({
    required AppUser user,
  }) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 600),
    );

    final AppUser? existingUser = _users[user.id];

    if (existingUser == null) {
      throw Exception(
        'Không tìm thấy tài khoản',
      );
    }

    final String normalizedName =
    user.fullName.trim();

    final String normalizedPhone =
    user.phone.trim();

    final String normalizedAddress =
    user.address.trim();

    if (normalizedName.length < 2) {
      throw Exception(
        'Họ và tên không hợp lệ',
      );
    }

    if (normalizedPhone.isNotEmpty) {
      final RegExp phoneRegex = RegExp(
        r'^0[0-9]{9}$',
      );

      if (!phoneRegex.hasMatch(normalizedPhone)) {
        throw Exception(
          'Số điện thoại phải gồm 10 chữ số',
        );
      }
    }

    if (normalizedAddress.isNotEmpty &&
        normalizedAddress.length < 5) {
      throw Exception(
        'Địa chỉ quá ngắn',
      );
    }

    // Chỉ cho thay đổi tên, số điện thoại và địa chỉ.
    // Mã, email và vai trò được giữ nguyên.
    final AppUser updatedUser = existingUser.copyWith(
      fullName: normalizedName,
      phone: normalizedPhone,
      address: normalizedAddress,
    );

    _users[updatedUser.id] = updatedUser;

    if (_currentUser?.id == updatedUser.id) {
      _currentUser = updatedUser;
    }

    return updatedUser;
  }

  AppUser? _findUserByEmail(String email) {
    for (final AppUser user in _users.values) {
      if (user.email.trim().toLowerCase() == email) {
        return user;
      }
    }

    return null;
  }
}
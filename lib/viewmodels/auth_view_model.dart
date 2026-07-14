import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._authRepository);

  final AuthRepository _authRepository;

  // Tham chiếu tới collection 'users' trên Cloud Firestore
  final CollectionReference<Map<String, dynamic>> _usersCollection =
      FirebaseFirestore.instance.collection('users');

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin => _currentUser?.isAdmin ?? false;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authRepository.signIn(
        email: email,
        password: password,
      );

      // Đồng bộ lại dữ liệu mới nhất từ Firestore (nếu có)
      await _syncUserFromFirestore();

      return true;
    } catch (error) {
      _currentUser = null;
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authRepository.signUp(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        address: address,
      );

      // Tạo document tương ứng trong Firestore cho user vừa đăng ký
      await _saveUserToFirestore(_currentUser!);

      return true;
    } catch (error) {
      _currentUser = null;
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _authRepository.signOut();
      _currentUser = null;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final AppUser? user = _currentUser;

    if (user == null) {
      _errorMessage = 'Bạn cần đăng nhập để đổi mật khẩu';
      notifyListeners();

      return false;
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      await _authRepository.changePassword(
        userId: user.id,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> forgotPassword({
    required String email,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _authRepository.sendPasswordResetEmail(
        email: email,
      );

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    required AppUser user,
  }) async {
    final AppUser? currentUser = _currentUser;

    if (currentUser == null) {
      _errorMessage =
      'Bạn cần đăng nhập để cập nhật thông tin';
      notifyListeners();

      return false;
    }

    if (currentUser.id != user.id) {
      _errorMessage =
      'Không thể cập nhật thông tin tài khoản này';
      notifyListeners();

      return false;
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authRepository.updateProfile(
        user: user,
      );

      // Cập nhật lại thông tin trên Firestore
      await _saveUserToFirestore(_currentUser!, merge: true);

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);

      return false;
    } finally {
      _setLoading(false);
    }
  }

  void updateCurrentUser(AppUser user) {
    _currentUser = user;
    notifyListeners();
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
    if (error is FirebaseException) {
      return error.message ?? 'Đã xảy ra lỗi Firestore';
    }

    return error
        .toString()
        .replaceFirst('Exception: ', '');
  }

  /// Ghi (tạo mới hoặc cập nhật) document user lên Firestore.
  /// [merge] = true sẽ chỉ cập nhật các field thay đổi, không ghi đè toàn bộ.
  Future<void> _saveUserToFirestore(
    AppUser user, {
    bool merge = false,
  }) async {
    try {
      await _usersCollection.doc(user.id).set(
            user.toMap(),
            SetOptions(merge: merge),
          );
    } on FirebaseException catch (error) {
      _errorMessage = error.message ?? 'Không thể lưu dữ liệu người dùng';
      notifyListeners();
      rethrow;
    }
  }

  /// Lấy dữ liệu user mới nhất từ Firestore và đồng bộ vào state hiện tại.
  Future<void> _syncUserFromFirestore() async {
    final AppUser? user = _currentUser;
    if (user == null) return;

    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await _usersCollection.doc(user.id).get();

      if (snapshot.exists && snapshot.data() != null) {
        _currentUser = AppUser.fromMap(snapshot.id, snapshot.data()!);
      }
    } on FirebaseException catch (error) {
      // Không chặn luồng đăng nhập nếu đồng bộ Firestore thất bại,
      // chỉ ghi nhận lỗi để hiển thị nếu cần.
      _errorMessage = error.message ?? 'Không thể đồng bộ dữ liệu người dùng';
    }
  }
}
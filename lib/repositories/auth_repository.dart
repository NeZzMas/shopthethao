import '../models/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  Future<AppUser> signUp({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  });

  Future<void> signOut();

  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });

  Future<void> sendPasswordResetEmail({
    required String email,
  });

  // Cập nhật và lưu thông tin cá nhân.
  Future<AppUser> updateProfile({
    required AppUser user,
  });
}
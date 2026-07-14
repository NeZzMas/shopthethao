import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import '../models/app_user.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final fb_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final fb_auth.UserCredential credential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final String uid = credential.user!.uid;
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await _usersCollection.doc(uid).get();

      if (!doc.exists || doc.data() == null) {
        throw Exception('Không tìm thấy thông tin tài khoản');
      }

      return AppUser.fromMap(uid, doc.data()!);
    } on fb_auth.FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error));
    }
  }

  @override
  Future<AppUser> signUp({
    required String fullName,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    try {
      final fb_auth.UserCredential credential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final String uid = credential.user!.uid;

      final AppUser newUser = AppUser(
        id: uid,
        fullName: fullName,
        email: email,
        phone: phone,
        address: address,
        role: UserRole.customer,
      );

      await _usersCollection.doc(uid).set(newUser.toMap());

      return newUser;
    } on fb_auth.FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error));
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final fb_auth.User? user = _firebaseAuth.currentUser;

      if (user == null || user.uid != userId) {
        throw Exception('Bạn cần đăng nhập để đổi mật khẩu');
      }

      final fb_auth.AuthCredential credential =
          fb_auth.EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      // Firestore/Firebase yêu cầu xác thực lại trước khi đổi mật khẩu.
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on fb_auth.FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error));
    }
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on fb_auth.FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error));
    }
  }

  @override
  Future<AppUser> updateProfile({
    required AppUser user,
  }) async {
    try {
      await _usersCollection
          .doc(user.id)
          .set(user.toMap(), SetOptions(merge: true));

      return user;
    } on FirebaseException catch (error) {
      throw Exception(
        error.message ?? 'Không thể cập nhật thông tin tài khoản',
      );
    }
  }

  /// Chuyển mã lỗi của FirebaseAuth sang thông báo tiếng Việt dễ hiểu.
  String _mapAuthError(fb_auth.FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Email không hợp lệ';
      case 'user-disabled':
        return 'Tài khoản đã bị vô hiệu hóa';
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với email này';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Sai email hoặc mật khẩu';
      case 'email-already-in-use':
        return 'Email này đã được sử dụng';
      case 'weak-password':
        return 'Mật khẩu quá yếu, vui lòng chọn mật khẩu khác';
      case 'requires-recent-login':
        return 'Vui lòng đăng nhập lại trước khi thực hiện thao tác này';
      default:
        return error.message ?? 'Đã xảy ra lỗi xác thực';
    }
  }
}
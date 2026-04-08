import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_final_app/core/errors/exceptions.dart';
import 'package:flutter_final_app/data/models/user_model.dart';

abstract class FirebaseAuthDataSource {
  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
  });

  Future<UserModel> login({required String email, required String password});

  Future<void> logout();

  Future<void> sendEmailVerification();

  Future<UserModel> getCurrentUser();

  Future<void> resetPassword({required String email});

  Future<UserModel> updateDisplayName({required String displayName});
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthDataSourceImpl({required FirebaseAuth firebaseAuth})
    : _firebaseAuth = firebaseAuth;

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user!.updateDisplayName(displayName);
      // Перезагружаем данные пользователя, чтобы displayName применился
      await userCredential.user!.reload();

      final updatedUser = _firebaseAuth.currentUser;

      // Создаём документ пользователя в Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'displayName': displayName,
            'email': email,
            'uid': userCredential.user!.uid,
            'createdAt': FieldValue.serverTimestamp(),
          });

      return UserModel(
        uid: updatedUser!.uid,
        email: updatedUser.email!,
        displayName: updatedUser.displayName ?? displayName,
        emailVerified: updatedUser.emailVerified,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _handleAuthException(e));
    }
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return UserModel(
        uid: userCredential.user!.uid,
        email: userCredential.user!.email!,
        displayName: userCredential.user!.displayName,
        emailVerified: userCredential.user!.emailVerified,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _handleAuthException(e));
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _handleAuthException(e));
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _handleAuthException(e));
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw AuthException(message: 'Пользователь не авторизован');
      }

      // Перезагружаем данные, чтобы получить актуальный displayName
      await user.reload();
      final refreshedUser = _firebaseAuth.currentUser;

      return UserModel(
        uid: refreshedUser!.uid,
        email: refreshedUser.email ?? user.email!,
        displayName: refreshedUser.displayName ?? user.displayName,
        emailVerified: refreshedUser.emailVerified,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _handleAuthException(e));
    }
  }

  @override
  Future<void> resetPassword({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _handleAuthException(e));
    }
  }

  @override
  Future<UserModel> updateDisplayName({required String displayName}) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw AuthException(message: 'Пользователь не авторизован');
      }

      await user.updateDisplayName(displayName);
      await user.reload();

      // Обновляем в Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
            'displayName': displayName,
          }, SetOptions(merge: true));

      final updatedUser = _firebaseAuth.currentUser;
      return UserModel(
        uid: updatedUser!.uid,
        email: updatedUser.email!,
        displayName: updatedUser.displayName,
        emailVerified: updatedUser.emailVerified,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _handleAuthException(e));
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email уже зарегистрирован';
      case 'weak-password':
        return 'Пароль должен быть не менее 8 символов';
      case 'user-not-found':
        return 'Пользователь не найден';
      case 'wrong-password':
        return 'Неверный пароль';
      case 'invalid-email':
        return 'Некорректный email';
      case 'operation-not-allowed':
        return 'Операция не разрешена';
      case 'account-exists-with-different-credential':
        return 'Аккаунт существует с другим методом авторизации';
      case 'too-many-requests':
        return 'Слишком много попыток. Попробуйте позже';
      default:
        return 'Ошибка авторизации: ${e.message}';
    }
  }
}

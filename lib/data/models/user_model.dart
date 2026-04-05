import 'package:flutter_final_app/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required String uid,
    required String email,
    String? displayName,
    required bool emailVerified,
  }) : super(
    uid: uid,
    email: email,
    displayName: displayName,
    emailVerified: emailVerified,
  );

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      email: entity.email,
      displayName: entity.displayName,
      emailVerified: entity.emailVerified,
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      uid: uid,
      email: email,
      displayName: displayName,
      emailVerified: emailVerified,
    );
  }
}

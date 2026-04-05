import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class ResetPasswordUseCase {
  final AuthRepository repository;

  ResetPasswordUseCase({required this.repository});

  Future<Either<Failure, void>> call({required String email}) async {
    return await repository.resetPassword(email: email);
  }
}

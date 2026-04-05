import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class SendEmailVerificationUseCase {
  final AuthRepository repository;

  SendEmailVerificationUseCase({required this.repository});

  Future<Either<Failure, void>> call() async {
    return await repository.sendEmailVerification();
  }
}

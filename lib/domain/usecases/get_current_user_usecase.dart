import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/user_entity.dart';
import 'package:flutter_final_app/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;

  GetCurrentUserUseCase({required this.repository});

  Future<Either<Failure, UserEntity>> call() async {
    return await repository.getCurrentUser();
  }
}

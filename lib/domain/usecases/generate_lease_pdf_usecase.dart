import 'package:dartz/dartz.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/lease_pdf_data.dart';
import 'package:flutter_final_app/domain/repositories/lease_pdf_repository.dart';

class GenerateLeasePdfUseCase {
  final LeasePdfRepository repository;

  GenerateLeasePdfUseCase(this.repository);

  Future<Either<Failure, Unit>> call(LeasePdfData data) {
    return repository.generateAndSaveLeasePdf(data);
  }
}

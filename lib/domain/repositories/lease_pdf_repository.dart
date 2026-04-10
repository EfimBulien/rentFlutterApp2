import 'package:dartz/dartz.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/lease_pdf_data.dart';

abstract class LeasePdfRepository {
  Future<Either<Failure, Unit>> generateAndSaveLeasePdf(LeasePdfData data);
}

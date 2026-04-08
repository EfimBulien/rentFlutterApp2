import 'package:dartz/dartz.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/lease_pdf_data.dart';
import 'package:flutter_final_app/domain/repositories/lease_pdf_repository.dart';
import 'package:flutter_final_app/data/services/lease_pdf_generator.dart';
import 'package:printing/printing.dart';

class LeasePdfRepositoryImpl implements LeasePdfRepository {
  final LeasePdfGenerator pdfGenerator;

  LeasePdfRepositoryImpl(this.pdfGenerator);

  @override
  Future<Either<Failure, Unit>> generateAndSaveLeasePdf(LeasePdfData data) async {
    try {
      // Генерируем PDF (сервис сам загружает данные из Firestore)
      final pdfBytes = await pdfGenerator.generateLeasePdf(
        lease: data.lease,
      );

      // Создаём имя файла
      final fileName = 'lease_${data.lease.id}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      // Открываем диалог печати/сохранения
      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
        name: fileName,
      );

      return const Right(unit);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}

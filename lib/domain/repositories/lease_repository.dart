import 'package:dartz/dartz.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/lease_entity.dart';

abstract class LeaseRepository {
  /// Создать новый договор аренды (статус: pending)
  /// [totalPrice] - общая цена за весь период
  /// [endDate] - дата окончания (обязателен!)
  Future<Either<Failure, LeaseEntity>> createLease(
    String propertyId,
    String tenantId,
    String ownerId,
    DateTime startDate,
    DateTime endDate,
    double totalPrice,
    String? notes,
  );

  /// Получить договор по ID
  Future<Either<Failure, LeaseEntity>> getLeaseById(String leaseId);

  /// Получить все договоры аренданта
  Future<Either<Failure, List<LeaseEntity>>> getLeasesByTenantId(
    String tenantId,
  );

  /// Получить все договоры владельца
  Future<Either<Failure, List<LeaseEntity>>> getLeasesByOwnerId(String ownerId);

  /// Получить pending договоры владельца (требуют подтверждения)
  Future<Either<Failure, List<LeaseEntity>>> getPendingLeasesByOwnerId(
    String ownerId,
  );

  /// Получить активный договор по ID собственности
  Future<Either<Failure, LeaseEntity?>> getLeaseByPropertyId(String propertyId);

  /// Принять договор (изменить статус на accepted, деактивировать property)
  Future<Either<Failure, void>> acceptLease(String leaseId);

  /// Отклонить договор (изменить статус на rejected)
  Future<Either<Failure, void>> rejectLease(String leaseId);

  /// Завершить договор (изменить статус на terminated, вернуть property в active)
  Future<Either<Failure, void>> terminateLease(String leaseId);
}

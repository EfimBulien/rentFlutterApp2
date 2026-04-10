import 'package:dartz/dartz.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/lease_entity.dart';

abstract class LeaseRepository {
  Future<Either<Failure, LeaseEntity>> createLease(
    String propertyId,
    String tenantId,
    String ownerId,
    DateTime startDate,
    DateTime endDate,
    double totalPrice,
    String? notes,
  );

  Future<Either<Failure, LeaseEntity>> getLeaseById(String leaseId);

  Future<Either<Failure, List<LeaseEntity>>> getLeasesByTenantId(
    String tenantId,
  );

  Future<Either<Failure, List<LeaseEntity>>> getLeasesByOwnerId(String ownerId);

  Future<Either<Failure, List<LeaseEntity>>> getPendingLeasesByOwnerId(
    String ownerId,
  );

  Future<Either<Failure, LeaseEntity?>> getLeaseByPropertyId(String propertyId);

  Future<Either<Failure, void>> acceptLease(String leaseId);

  Future<Either<Failure, void>> rejectLease(String leaseId);

  Future<Either<Failure, void>> terminateLease(String leaseId);
}

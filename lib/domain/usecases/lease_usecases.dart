import 'package:dartz/dartz.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/lease_entity.dart';
import 'package:flutter_final_app/domain/repositories/lease_repository.dart';

class CreateLeaseUseCase {
  final LeaseRepository repository;

  CreateLeaseUseCase({required this.repository});

  Future<Either<Failure, LeaseEntity>> call({
    required String propertyId,
    required String tenantId,
    required String ownerId,
    required DateTime startDate,
    required DateTime endDate,
    required double totalPrice,
    String? notes,
  }) {
    return repository.createLease(
      propertyId,
      tenantId,
      ownerId,
      startDate,
      endDate,
      totalPrice,
      notes,
    );
  }
}

class GetLeaseByIdUseCase {
  final LeaseRepository repository;

  GetLeaseByIdUseCase({required this.repository});

  Future<Either<Failure, LeaseEntity>> call(String leaseId) {
    return repository.getLeaseById(leaseId);
  }
}

class GetTenantLeasesUseCase {
  final LeaseRepository repository;

  GetTenantLeasesUseCase({required this.repository});

  Future<Either<Failure, List<LeaseEntity>>> call(String tenantId) {
    return repository.getLeasesByTenantId(tenantId);
  }
}

class GetOwnerLeasesUseCase {
  final LeaseRepository repository;

  GetOwnerLeasesUseCase({required this.repository});

  Future<Either<Failure, List<LeaseEntity>>> call(String ownerId) {
    return repository.getLeasesByOwnerId(ownerId);
  }
}

class GetPendingLeasesUseCase {
  final LeaseRepository repository;

  GetPendingLeasesUseCase({required this.repository});

  Future<Either<Failure, List<LeaseEntity>>> call(String ownerId) {
    return repository.getPendingLeasesByOwnerId(ownerId);
  }
}

class GetLeaseByPropertyIdUseCase {
  final LeaseRepository repository;

  GetLeaseByPropertyIdUseCase({required this.repository});

  Future<Either<Failure, LeaseEntity?>> call(String propertyId) {
    return repository.getLeaseByPropertyId(propertyId);
  }
}

class AcceptLeaseUseCase {
  final LeaseRepository repository;

  AcceptLeaseUseCase({required this.repository});

  Future<Either<Failure, void>> call(String leaseId) {
    return repository.acceptLease(leaseId);
  }
}

class RejectLeaseUseCase {
  final LeaseRepository repository;

  RejectLeaseUseCase({required this.repository});

  Future<Either<Failure, void>> call(String leaseId) {
    return repository.rejectLease(leaseId);
  }
}

class TerminateLeaseUseCase {
  final LeaseRepository repository;

  TerminateLeaseUseCase({required this.repository});

  Future<Either<Failure, void>> call(String leaseId) {
    return repository.terminateLease(leaseId);
  }
}

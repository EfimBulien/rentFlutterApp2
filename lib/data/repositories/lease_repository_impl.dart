import 'package:dartz/dartz.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_final_app/core/errors/exceptions.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/data/datasources/firestore_lease_datasource.dart';
import 'package:flutter_final_app/data/datasources/firestore_property_datasource.dart';
import 'package:flutter_final_app/data/models/lease_model.dart';
import 'package:flutter_final_app/domain/entities/lease_entity.dart';
import 'package:flutter_final_app/domain/repositories/lease_repository.dart';

class LeaseRepositoryImpl implements LeaseRepository {
  final FirestoreLeaseDataSource leaseDataSource;
  final FirestorePropertyDataSource propertyDataSource;

  LeaseRepositoryImpl({
    required this.leaseDataSource,
    required this.propertyDataSource,
  });

  @override
  Future<Either<Failure, LeaseEntity>> createLease(
    String propertyId,
    String tenantId,
    String ownerId,
    DateTime startDate,
    DateTime endDate,
    double totalPrice,
    String? notes,
  ) async {
    try {
      final now = DateTime.now();

      // Получаем displayName арендатора (текущий пользователь)
      final user = FirebaseAuth.instance.currentUser;
      final tenantDisplayName = user?.displayName ?? user?.email ?? 'Арендатор';

      // Если tenantId == ownerId (пользователь арендует у себя), используем то же имя
      // Иначе загружаем displayName арендодателя из Firestore
      String ownerDisplayName;
      if (tenantId == ownerId) {
        ownerDisplayName = tenantDisplayName;
      } else {
        try {
          final ownerDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(ownerId)
              .get();
          if (ownerDoc.exists && ownerDoc.data() != null) {
            final data = ownerDoc.data()!;
            ownerDisplayName = (data['displayName'] as String?) ??
                               (data['email'] as String?) ??
                               'Арендодатель';
          } else {
            // Если документа нет, попробуем получить из Firebase Auth
            ownerDisplayName = 'Арендодатель';
          }
        } catch (e) {
          ownerDisplayName = 'Арендодатель';
        }
      }

      // Договор создается с статусом "pending" (ожидание подтверждения)
      final lease = LeaseModel(
        id: '', // Будет сгенерирован Firestore
        propertyId: propertyId,
        tenantId: tenantId,
        ownerId: ownerId,
        tenantDisplayName: tenantDisplayName,
        ownerDisplayName: ownerDisplayName,
        startDate: startDate,
        endDate: endDate,
        totalPrice: totalPrice,
        status: 'pending', // Ожидание подтверждения от owner
        notes: notes,
        createdAt: now,
        updatedAt: null,
      );

      final createdLease = await leaseDataSource.createLease(lease);
      return Right(createdLease);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка создания договора: $e'));
    }
  }

  @override
  Future<Either<Failure, LeaseEntity>> getLeaseById(String leaseId) async {
    try {
      final lease = await leaseDataSource.getLeaseById(leaseId);
      return Right(lease);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка получения договора: $e'));
    }
  }

  @override
  Future<Either<Failure, List<LeaseEntity>>> getLeasesByTenantId(
    String tenantId,
  ) async {
    try {
      final leases = await leaseDataSource.getLeasesByTenantId(tenantId);
      return Right(leases);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка получения договоров: $e'));
    }
  }

  @override
  Future<Either<Failure, List<LeaseEntity>>> getLeasesByOwnerId(
    String ownerId,
  ) async {
    try {
      final leases = await leaseDataSource.getLeasesByOwnerId(ownerId);
      return Right(leases);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка получения договоров: $e'));
    }
  }

  @override
  Future<Either<Failure, LeaseEntity?>> getLeaseByPropertyId(
    String propertyId,
  ) async {
    try {
      final lease = await leaseDataSource.getLeaseByPropertyId(propertyId);
      return Right(lease);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка получения договора: $e'));
    }
  }

  @override
  Future<Either<Failure, List<LeaseEntity>>> getPendingLeasesByOwnerId(
    String ownerId,
  ) async {
    try {
      final leases = await leaseDataSource.getPendingLeasesByOwnerId(ownerId);
      return Right(leases);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(
        ServerFailure(message: 'Ошибка получения согласованных договоров: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> acceptLease(String leaseId) async {
    try {
      // Получаем договор
      final lease = await leaseDataSource.getLeaseById(leaseId);

      // Проверяем, нет ли других принятых договоров с пересекающимися датами
      final existingLeases = await leaseDataSource
          .getLeaseByPropertyIdWithStatus(lease.propertyId, 'accepted');

      // Проверяем пересечение дат
      for (final existingLease in existingLeases ?? []) {
        // Если даты пересекаются, отклоняем
        if ((lease.startDate.isBefore(existingLease.endDate) ||
                lease.startDate.isAtSameMomentAs(existingLease.endDate)) &&
            (lease.endDate.isAfter(existingLease.startDate) ||
                lease.endDate.isAtSameMomentAs(existingLease.startDate))) {
          return Left(
            ServerFailure(message: 'На эту дату уже есть принятый договор'),
          );
        }
      }

      // Изменяем статус на 'accepted'
      await leaseDataSource.updateLeaseStatus(leaseId, 'accepted');

      // Деактивируем объявление
      await propertyDataSource.updatePropertyFields(lease.propertyId, {
        'isActive': false,
      });

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка принятия договора: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> rejectLease(String leaseId) async {
    try {
      // Изменяем статус на 'rejected'
      await leaseDataSource.updateLeaseStatus(leaseId, 'rejected');
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка отклонения договора: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> terminateLease(String leaseId) async {
    try {
      // Получаем договор для получения propertyId
      final lease = await leaseDataSource.getLeaseById(leaseId);

      // Меняем статус на 'terminated'
      await leaseDataSource.updateLeaseStatus(leaseId, 'terminated');

      // Активируем объявление снова (если оно был принят и деактивирован)
      if (lease.status == 'accepted') {
        await propertyDataSource.updatePropertyFields(lease.propertyId, {
          'isActive': true,
        });
      }

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: 'Ошибка завершения договора: $e'));
    }
  }
}

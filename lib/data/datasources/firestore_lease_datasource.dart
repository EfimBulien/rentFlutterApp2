import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_final_app/data/models/lease_model.dart';
import 'package:flutter_final_app/core/errors/exceptions.dart';

abstract class FirestoreLeaseDataSource {
  /// Создать новый договор аренды
  Future<LeaseModel> createLease(LeaseModel lease);

  /// Получить договор по ID
  Future<LeaseModel> getLeaseById(String leaseId);

  /// Получить все договоры аренданта
  Future<List<LeaseModel>> getLeasesByTenantId(String tenantId);

  /// Получить все договоры владельца (все статусы)
  Future<List<LeaseModel>> getLeasesByOwnerId(String ownerId);

  /// Получить pending договоры владельца (требуют подтверждения)
  Future<List<LeaseModel>> getPendingLeasesByOwnerId(String ownerId);

  /// Получить договор по ID собственности с определенным статусом
  Future<LeaseModel?> getLeaseByPropertyId(String propertyId);

  /// Получить договоры по ID собственности с определенным статусом
  Future<List<LeaseModel>?> getLeaseByPropertyIdWithStatus(
    String propertyId,
    String status,
  );

  /// Обновить договор
  Future<void> updateLease(LeaseModel lease);

  /// Изменить статус договора
  Future<void> updateLeaseStatus(String leaseId, String newStatus);

  /// Завершить договор (изменить статус на terminated)
  Future<void> terminateLease(String leaseId);
}

class FirestoreLeaseDataSourceImpl implements FirestoreLeaseDataSource {
  final FirebaseFirestore firebaseFirestore;

  FirestoreLeaseDataSourceImpl({required this.firebaseFirestore});

  static const String leaseCollection = 'leases';

  @override
  Future<LeaseModel> createLease(LeaseModel lease) async {
    try {
      final docRef = await firebaseFirestore
          .collection(leaseCollection)
          .add(lease.toFirestore());

      return LeaseModel(
        id: docRef.id,
        propertyId: lease.propertyId,
        tenantId: lease.tenantId,
        ownerId: lease.ownerId,
        tenantDisplayName: lease.tenantDisplayName,
        startDate: lease.startDate,
        endDate: lease.endDate,
        totalPrice: lease.totalPrice,
        status: lease.status,
        notes: lease.notes,
        createdAt: lease.createdAt,
        updatedAt: lease.updatedAt,
      );
    } catch (e) {
      throw ServerException(message: 'Ошибка создания договора: $e');
    }
  }

  @override
  Future<LeaseModel> getLeaseById(String leaseId) async {
    try {
      final doc = await firebaseFirestore
          .collection(leaseCollection)
          .doc(leaseId)
          .get();

      if (!doc.exists) {
        throw ServerException(message: 'Договор не найден');
      }

      return LeaseModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      throw ServerException(message: 'Ошибка получения договора: $e');
    }
  }

  @override
  Future<List<LeaseModel>> getLeasesByTenantId(String tenantId) async {
    try {
      final snapshot = await firebaseFirestore
          .collection(leaseCollection)
          .where('tenantId', isEqualTo: tenantId)
          .get();

      final leases = snapshot.docs
          .map((doc) => LeaseModel.fromFirestore(doc.data(), doc.id))
          .toList();

      // Сортируем на стороне клиента
      leases.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return leases;
    } catch (e) {
      throw ServerException(message: 'Ошибка получения договоров: $e');
    }
  }

  @override
  Future<List<LeaseModel>> getLeasesByOwnerId(String ownerId) async {
    try {
      final snapshot = await firebaseFirestore
          .collection(leaseCollection)
          .where('ownerId', isEqualTo: ownerId)
          .get();

      final leases = snapshot.docs
          .map((doc) => LeaseModel.fromFirestore(doc.data(), doc.id))
          .toList();

      // Сортируем на стороне клиента
      leases.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return leases;
    } catch (e) {
      throw ServerException(message: 'Ошибка получения договоров: $e');
    }
  }

  @override
  Future<List<LeaseModel>> getPendingLeasesByOwnerId(String ownerId) async {
    try {
      final snapshot = await firebaseFirestore
          .collection(leaseCollection)
          .where('ownerId', isEqualTo: ownerId)
          .where('status', isEqualTo: 'pending')
          .get();

      final leases = snapshot.docs
          .map((doc) => LeaseModel.fromFirestore(doc.data(), doc.id))
          .toList();

      // Сортируем на стороне клиента (новые сверху)
      leases.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return leases;
    } catch (e) {
      throw ServerException(
        message: 'Ошибка получения согласованных договоров: $e',
      );
    }
  }

  @override
  Future<LeaseModel?> getLeaseByPropertyId(String propertyId) async {
    try {
      final snapshot = await firebaseFirestore
          .collection(leaseCollection)
          .where('propertyId', isEqualTo: propertyId)
          .get();

      // Ищем активный договор на стороне клиента
      for (final doc in snapshot.docs) {
        final lease = LeaseModel.fromFirestore(doc.data(), doc.id);
        if (lease.status == 'accepted') {
          return lease;
        }
      }
      return null;
    } catch (e) {
      throw ServerException(message: 'Ошибка получения договора: $e');
    }
  }

  @override
  Future<List<LeaseModel>?> getLeaseByPropertyIdWithStatus(
    String propertyId,
    String status,
  ) async {
    try {
      final snapshot = await firebaseFirestore
          .collection(leaseCollection)
          .where('propertyId', isEqualTo: propertyId)
          .get();

      final leases = snapshot.docs
          .map((doc) => LeaseModel.fromFirestore(doc.data(), doc.id))
          .where((lease) => lease.status == status)
          .toList();

      return leases.isNotEmpty ? leases : null;
    } catch (e) {
      throw ServerException(message: 'Ошибка получения договоров: $e');
    }
  }

  @override
  Future<void> updateLease(LeaseModel lease) async {
    try {
      await firebaseFirestore
          .collection(leaseCollection)
          .doc(lease.id)
          .update(lease.toFirestore());
    } catch (e) {
      throw ServerException(message: 'Ошибка обновления договора: $e');
    }
  }

  @override
  Future<void> updateLeaseStatus(String leaseId, String newStatus) async {
    try {
      await firebaseFirestore.collection(leaseCollection).doc(leaseId).update({
        'status': newStatus,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw ServerException(message: 'Ошибка обновления статуса договора: $e');
    }
  }

  @override
  Future<void> terminateLease(String leaseId) async {
    try {
      await firebaseFirestore.collection(leaseCollection).doc(leaseId).update({
        'status': 'terminated',
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw ServerException(message: 'Ошибка завершения договора: $e');
    }
  }
}

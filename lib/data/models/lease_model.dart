import 'package:flutter_final_app/domain/entities/lease_entity.dart';

/// Модель договора аренды для работы с Firestore
class LeaseModel extends LeaseEntity {
  const LeaseModel({
    required String id,
    required String propertyId,
    required String tenantId,
    required String ownerId,
    String? tenantDisplayName,
    String? ownerDisplayName,
    required DateTime startDate,
    required DateTime endDate,
    required double totalPrice,
    required String status,
    String? notes,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) : super(
         id: id,
         propertyId: propertyId,
         tenantId: tenantId,
         ownerId: ownerId,
         tenantDisplayName: tenantDisplayName,
         ownerDisplayName: ownerDisplayName,
         startDate: startDate,
         endDate: endDate,
         totalPrice: totalPrice,
         status: status,
         notes: notes,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Конвертируем Firestore документ в модель
  factory LeaseModel.fromFirestore(Map<String, dynamic> data, String id) {
    return LeaseModel(
      id: id,
      propertyId: data['propertyId'] as String,
      tenantId: data['tenantId'] as String,
      ownerId: data['ownerId'] as String,
      tenantDisplayName: data['tenantDisplayName'] as String?,
      ownerDisplayName: data['ownerDisplayName'] as String?,
      startDate: DateTime.parse(data['startDate'] as String),
      endDate: DateTime.parse(data['endDate'] as String),
      totalPrice: (data['totalPrice'] as num).toDouble(),
      status: data['status'] as String? ?? 'pending',
      notes: data['notes'] as String?,
      createdAt: DateTime.parse(data['createdAt'] as String),
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'] as String)
          : null,
    );
  }

  /// Конвертируем модель в Firestore документ
  Map<String, dynamic> toFirestore() {
    return {
      'propertyId': propertyId,
      'tenantId': tenantId,
      'ownerId': ownerId,
      'tenantDisplayName': tenantDisplayName,
      'ownerDisplayName': ownerDisplayName,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'totalPrice': totalPrice,
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

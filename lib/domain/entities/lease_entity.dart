import 'package:equatable/equatable.dart';

class LeaseEntity extends Equatable {
  final String id;
  final String propertyId;
  final String tenantId;
  final String ownerId;
  final String? tenantDisplayName;
  final String? ownerDisplayName;
  final DateTime startDate;
  final DateTime endDate;
  final double totalPrice;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const LeaseEntity({
    required this.id,
    required this.propertyId,
    required this.tenantId,
    required this.ownerId,
    this.tenantDisplayName,
    this.ownerDisplayName,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    propertyId,
    tenantId,
    ownerId,
    tenantDisplayName,
    ownerDisplayName,
    startDate,
    endDate,
    totalPrice,
    status,
    notes,
    createdAt,
    updatedAt,
  ];
}

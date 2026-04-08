import 'package:equatable/equatable.dart';

/// Статусы договора аренды
/// - pending: ожидание подтверждения от арендодателя
/// - accepted: принят арендодателем
/// - rejected: отклонен арендодателем
/// - terminated: завершен
class LeaseEntity extends Equatable {
  final String id;
  final String propertyId;
  final String tenantId;
  final String ownerId;
  final String? tenantDisplayName; // Имя/email арендатора при создании договора
  final String? ownerDisplayName; // Имя/email арендодателя при создании договора
  final DateTime startDate;
  final DateTime endDate; // Обязателен! Указывает tenant при создании
  final double totalPrice; // Общая цена за весь период (вместо monthlyPrice)
  final String status; // pending, accepted, rejected, terminated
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

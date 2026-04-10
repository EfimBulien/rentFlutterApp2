import 'package:equatable/equatable.dart';

abstract class LeaseEvent extends Equatable {
  const LeaseEvent();

  @override
  List<Object?> get props => [];
}

class CreateLeaseEvent extends LeaseEvent {
  final String propertyId;
  final String tenantId;
  final String ownerId;
  final DateTime startDate;
  final DateTime endDate;
  final double totalPrice;
  final String? notes;

  const CreateLeaseEvent({
    required this.propertyId,
    required this.tenantId,
    required this.ownerId,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    this.notes,
  });

  @override
  List<Object?> get props => [
    propertyId,
    tenantId,
    ownerId,
    startDate,
    endDate,
    totalPrice,
    notes,
  ];
}

class GetLeaseEvent extends LeaseEvent {
  final String leaseId;

  const GetLeaseEvent(this.leaseId);

  @override
  List<Object?> get props => [leaseId];
}

class GetTenantLeasesEvent extends LeaseEvent {
  final String tenantId;

  const GetTenantLeasesEvent(this.tenantId);

  @override
  List<Object?> get props => [tenantId];
}

class GetOwnerLeasesEvent extends LeaseEvent {
  final String ownerId;

  const GetOwnerLeasesEvent(this.ownerId);

  @override
  List<Object?> get props => [ownerId];
}

class GetPendingLeasesEvent extends LeaseEvent {
  final String ownerId;

  const GetPendingLeasesEvent(this.ownerId);

  @override
  List<Object?> get props => [ownerId];
}

class AcceptLeaseEvent extends LeaseEvent {
  final String leaseId;

  const AcceptLeaseEvent(this.leaseId);

  @override
  List<Object?> get props => [leaseId];
}

class RejectLeaseEvent extends LeaseEvent {
  final String leaseId;

  const RejectLeaseEvent(this.leaseId);

  @override
  List<Object?> get props => [leaseId];
}

class TerminateLeaseEvent extends LeaseEvent {
  final String leaseId;

  const TerminateLeaseEvent(this.leaseId);

  @override
  List<Object?> get props => [leaseId];
}

import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/lease_entity.dart';

abstract class LeaseState extends Equatable {
  const LeaseState();

  @override
  List<Object?> get props => [];
}

/// Начальное состояние
class LeaseInitial extends LeaseState {
  const LeaseInitial();
}

/// Загрузка
class LeaseLoadingState extends LeaseState {
  const LeaseLoadingState();
}

/// Договор создан успешно
class LeaseCreatedState extends LeaseState {
  final LeaseEntity lease;

  const LeaseCreatedState(this.lease);

  @override
  List<Object?> get props => [lease];
}

/// Договоры загружены
class LeasesLoadedState extends LeaseState {
  final List<LeaseEntity> leases;

  const LeasesLoadedState(this.leases);

  @override
  List<Object?> get props => [leases];
}

/// Договор загружен
class LeaseLoadedState extends LeaseState {
  final LeaseEntity lease;

  const LeaseLoadedState(this.lease);

  @override
  List<Object?> get props => [lease];
}

/// Договор принят
class LeaseAcceptedState extends LeaseState {
  final String leaseId;

  const LeaseAcceptedState(this.leaseId);

  @override
  List<Object?> get props => [leaseId];
}

/// Договор отклонен
class LeaseRejectedState extends LeaseState {
  final String leaseId;

  const LeaseRejectedState(this.leaseId);

  @override
  List<Object?> get props => [leaseId];
}

/// Договор завершен
class LeaseTerminatedState extends LeaseState {
  final String leaseId;

  const LeaseTerminatedState(this.leaseId);

  @override
  List<Object?> get props => [leaseId];
}

/// Ошибка
class LeaseErrorState extends LeaseState {
  final String message;

  const LeaseErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

/// Нет договоров
class LeaseEmptyState extends LeaseState {
  const LeaseEmptyState();
}

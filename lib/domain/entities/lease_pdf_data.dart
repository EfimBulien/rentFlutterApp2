import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/lease_entity.dart';

/// Модель данных для генерации PDF договора аренды
class LeasePdfData extends Equatable {
  final LeaseEntity lease;

  const LeasePdfData({
    required this.lease,
  });

  @override
  List<Object?> get props => [lease];
}

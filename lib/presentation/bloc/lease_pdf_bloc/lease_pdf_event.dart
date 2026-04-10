import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/lease_entity.dart';

abstract class LeasePdfEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class GenerateLeasePdfEvent extends LeasePdfEvent {
  final LeaseEntity lease;

  GenerateLeasePdfEvent({
    required this.lease,
  });

  @override
  List<Object?> get props => [lease];
}

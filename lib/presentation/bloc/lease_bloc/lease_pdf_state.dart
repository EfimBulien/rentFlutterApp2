import 'package:equatable/equatable.dart';

abstract class LeasePdfState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LeasePdfInitial extends LeasePdfState {}

class LeasePdfLoading extends LeasePdfState {}

class LeasePdfGenerated extends LeasePdfState {}

class LeasePdfError extends LeasePdfState {
  final String message;

  LeasePdfError(this.message);

  @override
  List<Object?> get props => [message];
}

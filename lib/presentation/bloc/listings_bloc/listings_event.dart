import 'package:equatable/equatable.dart';

abstract class ListingsEvent extends Equatable {
  const ListingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserPropertiesEvent extends ListingsEvent {
  const LoadUserPropertiesEvent();
}

class RefreshUserPropertiesEvent extends ListingsEvent {
  const RefreshUserPropertiesEvent();
}

class DeletePropertyEvent extends ListingsEvent {
  final String propertyId;

  const DeletePropertyEvent(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

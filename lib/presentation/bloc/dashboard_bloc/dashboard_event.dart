import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllPropertiesEvent extends DashboardEvent {
  const LoadAllPropertiesEvent();
}

class RefreshAllPropertiesEvent extends DashboardEvent {
  const RefreshAllPropertiesEvent();
}

class AddPropertyToFavoritesEvent extends DashboardEvent {
  final String propertyId;

  const AddPropertyToFavoritesEvent(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

class RemovePropertyFromFavoritesEvent extends DashboardEvent {
  final String propertyId;

  const RemovePropertyFromFavoritesEvent(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

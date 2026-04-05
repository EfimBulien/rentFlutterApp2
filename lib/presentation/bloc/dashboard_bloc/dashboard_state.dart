import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoadingState extends DashboardState {
  const DashboardLoadingState();
}

class DashboardPropertiesLoadedState extends DashboardState {
  final List<PropertyEntity> properties;
  final Map<String, bool> favoriteStatus;

  const DashboardPropertiesLoadedState(
    this.properties, [
    this.favoriteStatus = const {},
  ]);

  @override
  List<Object?> get props => [properties, favoriteStatus];
}

class DashboardErrorState extends DashboardState {
  final String message;

  const DashboardErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

class DashboardEmptyState extends DashboardState {
  const DashboardEmptyState();
}

class PropertyAddedToFavoritesState extends DashboardState {
  final String propertyId;

  const PropertyAddedToFavoritesState(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

class PropertyRemovedFromFavoritesState extends DashboardState {
  final String propertyId;

  const PropertyRemovedFromFavoritesState(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

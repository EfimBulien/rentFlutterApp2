import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';

abstract class PropertyState extends Equatable {
  const PropertyState();

  @override
  List<Object> get props => [];
}

class PropertyInitialState extends PropertyState {
  const PropertyInitialState();
}

class PropertyLoadingState extends PropertyState {
  const PropertyLoadingState();
}

class AllPropertiesLoadedState extends PropertyState {
  final List<PropertyEntity> properties;

  const AllPropertiesLoadedState({required this.properties});

  @override
  List<Object> get props => [properties];
}

class MyPropertiesLoadedState extends PropertyState {
  final List<PropertyEntity> properties;

  const MyPropertiesLoadedState({required this.properties});

  @override
  List<Object> get props => [properties];
}

class FavoritesLoadedState extends PropertyState {
  final List<PropertyEntity> properties;

  const FavoritesLoadedState({required this.properties});

  @override
  List<Object> get props => [properties];
}

class PropertyCreatedState extends PropertyState {
  final PropertyEntity property;

  const PropertyCreatedState({required this.property});

  @override
  List<Object> get props => [property];
}

class PropertyUpdatedState extends PropertyState {
  const PropertyUpdatedState();
}

class PropertyDeletedState extends PropertyState {
  const PropertyDeletedState();
}

class PropertyAddedToFavoritesState extends PropertyState {
  const PropertyAddedToFavoritesState();
}

class PropertyRemovedFromFavoritesState extends PropertyState {
  const PropertyRemovedFromFavoritesState();
}

class IsFavoriteState extends PropertyState {
  final bool isFavorite;
  final String propertyId;

  const IsFavoriteState({required this.isFavorite, required this.propertyId});

  @override
  List<Object> get props => [isFavorite, propertyId];
}

class PropertyErrorState extends PropertyState {
  final String message;

  const PropertyErrorState({required this.message});

  @override
  List<Object> get props => [message];
}

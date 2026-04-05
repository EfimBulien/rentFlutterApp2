import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';

abstract class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object?> get props => [];
}

class FavoritesInitial extends FavoritesState {
  const FavoritesInitial();
}

class FavoritesLoadingState extends FavoritesState {
  const FavoritesLoadingState();
}

class FavoritesLoadedState extends FavoritesState {
  final List<PropertyEntity> favoriteProperties;

  const FavoritesLoadedState(this.favoriteProperties);

  @override
  List<Object?> get props => [favoriteProperties];
}

class FavoritesEmptyState extends FavoritesState {
  const FavoritesEmptyState();
}

class FavoritesErrorState extends FavoritesState {
  final String message;

  const FavoritesErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

class RemovedFromFavoritesState extends FavoritesState {
  final String propertyId;

  const RemovedFromFavoritesState(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

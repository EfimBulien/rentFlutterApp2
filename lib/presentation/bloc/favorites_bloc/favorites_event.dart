import 'package:equatable/equatable.dart';

abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object?> get props => [];
}

class LoadFavoritesEvent extends FavoritesEvent {
  const LoadFavoritesEvent();
}

class RefreshFavoritesEvent extends FavoritesEvent {
  const RefreshFavoritesEvent();
}

class RemoveFromFavoritesEvent extends FavoritesEvent {
  final String propertyId;

  const RemoveFromFavoritesEvent(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

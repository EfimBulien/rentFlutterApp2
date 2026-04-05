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
  final String? favoriteActionPropertyId; // Для триггера уведомления
  final bool addedToFavorites; // true = добавлено, false = удалено

  const DashboardPropertiesLoadedState(
    this.properties, [
    this.favoriteStatus = const {},
    this.favoriteActionPropertyId,
    this.addedToFavorites = false,
  ]);

  @override
  List<Object?> get props => [properties, favoriteStatus, favoriteActionPropertyId, addedToFavorites];

  DashboardPropertiesLoadedState copyWith({
    List<PropertyEntity>? properties,
    Map<String, bool>? favoriteStatus,
    String? favoriteActionPropertyId,
    bool addedToFavorites = false,
  }) {
    return DashboardPropertiesLoadedState(
      properties ?? this.properties,
      favoriteStatus ?? this.favoriteStatus,
      favoriteActionPropertyId,
      addedToFavorites,
    );
  }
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

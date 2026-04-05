import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';

abstract class ListingsState extends Equatable {
  const ListingsState();

  @override
  List<Object?> get props => [];
}

class ListingsInitial extends ListingsState {
  const ListingsInitial();
}

class ListingsLoadingState extends ListingsState {
  const ListingsLoadingState();
}

class ListingsPropertiesLoadedState extends ListingsState {
  final List<PropertyEntity> properties;

  const ListingsPropertiesLoadedState(this.properties);

  @override
  List<Object?> get props => [properties];
}

class ListingsEmptyState extends ListingsState {
  const ListingsEmptyState();
}

class ListingsErrorState extends ListingsState {
  final String message;

  const ListingsErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

class PropertyDeletedState extends ListingsState {
  final String propertyId;

  const PropertyDeletedState(this.propertyId);

  @override
  List<Object?> get props => [propertyId];
}

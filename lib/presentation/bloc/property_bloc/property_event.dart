import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';

abstract class PropertyEvent extends Equatable {
  const PropertyEvent();

  @override
  List<Object> get props => [];
}

class GetAllPropertiesEvent extends PropertyEvent {
  const GetAllPropertiesEvent();
}

class GetMyPropertiesEvent extends PropertyEvent {
  final String userId;

  const GetMyPropertiesEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}

class CreatePropertyEvent extends PropertyEvent {
  final PropertyEntity property;

  const CreatePropertyEvent({required this.property});

  @override
  List<Object> get props => [property];
}

class UpdatePropertyEvent extends PropertyEvent {
  final PropertyEntity property;

  const UpdatePropertyEvent({required this.property});

  @override
  List<Object> get props => [property];
}

class DeletePropertyEvent extends PropertyEvent {
  final String propertyId;

  const DeletePropertyEvent({required this.propertyId});

  @override
  List<Object> get props => [propertyId];
}

class AddToFavoritesEvent extends PropertyEvent {
  final String userId;
  final String propertyId;

  const AddToFavoritesEvent({required this.userId, required this.propertyId});

  @override
  List<Object> get props => [userId, propertyId];
}

class RemoveFromFavoritesEvent extends PropertyEvent {
  final String userId;
  final String propertyId;

  const RemoveFromFavoritesEvent({
    required this.userId,
    required this.propertyId,
  });

  @override
  List<Object> get props => [userId, propertyId];
}

class GetFavoritesEvent extends PropertyEvent {
  final String userId;

  const GetFavoritesEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}

class IsFavoriteEvent extends PropertyEvent {
  final String userId;
  final String propertyId;

  const IsFavoriteEvent({required this.userId, required this.propertyId});

  @override
  List<Object> get props => [userId, propertyId];
}

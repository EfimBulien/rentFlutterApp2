import 'package:equatable/equatable.dart';

class PropertyEntity extends Equatable {
  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final String description;
  final String address;
  final double price;
  final double area;
  final int rooms;
  final int bathrooms;
  final String propertyType; // 'apartment', 'house', 'villa', etc.
  final bool isActive;
  final DateTime createdAt;
  final DateTime?
  updatedAt; // null при создании, заполняется при редактировании

  const PropertyEntity({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.description,
    required this.address,
    required this.price,
    required this.area,
    required this.rooms,
    required this.bathrooms,
    required this.propertyType,
    required this.isActive,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    ownerId,
    ownerName,
    title,
    description,
    address,
    price,
    area,
    rooms,
    bathrooms,
    propertyType,
    isActive,
    createdAt,
    updatedAt,
  ];
}

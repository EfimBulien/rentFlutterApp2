import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';

class PropertyModel extends PropertyEntity {
  const PropertyModel({
    required super.id,
    required super.ownerId,
    required super.ownerName,
    required super.title,
    required super.description,
    required super.address,
    required super.price,
    required super.area,
    required super.rooms,
    required super.bathrooms,
    required super.propertyType,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    try {
      DateTime parseDateTime(dynamic date) {
        if (date is DateTime) {
          return date;
        } else if (date is Timestamp) {
          return date.toDate();
        } else if (date is String) {
          try {
            return DateTime.parse(date);
          } catch (e) {
            return DateTime.now();
          }
        }
        return DateTime.now();
      }

      return PropertyModel(
        id: json['id'] as String? ?? '',
        ownerId: json['ownerId'] as String? ?? '',
        ownerName: json['ownerName'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        address: json['address'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        area: (json['area'] as num?)?.toDouble() ?? 0.0,
        rooms: (json['rooms'] as num?)?.toInt() ?? 0,
        bathrooms: (json['bathrooms'] as num?)?.toInt() ?? 0,
        propertyType: json['propertyType'] as String? ?? 'apartment',
        isActive: json['isActive'] as bool? ?? true,
        createdAt: parseDateTime(json['createdAt']),
        updatedAt: json['updatedAt'] != null
            ? parseDateTime(json['updatedAt'])
            : null,
      );
    } catch (e) {
      /// TODO Добавить обработку ошибок
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    final json = {
      'id': id,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'title': title,
      'description': description,
      'address': address,
      'price': price,
      'area': area,
      'rooms': rooms,
      'bathrooms': bathrooms,
      'propertyType': propertyType,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
    if (updatedAt != null) {
      json['updatedAt'] = updatedAt!.toIso8601String();
    }
    return json;
  }

  PropertyEntity toEntity() => this;

  static PropertyModel fromEntity(PropertyEntity entity) {
    return PropertyModel(
      id: entity.id,
      ownerId: entity.ownerId,
      ownerName: entity.ownerName,
      title: entity.title,
      description: entity.description,
      address: entity.address,
      price: entity.price,
      area: entity.area,
      rooms: entity.rooms,
      bathrooms: entity.bathrooms,
      propertyType: entity.propertyType,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}

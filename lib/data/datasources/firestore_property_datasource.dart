import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_final_app/core/errors/exceptions.dart';
import 'package:flutter_final_app/data/models/property_model.dart';

abstract class FirestorePropertyDataSource {
  Future<PropertyModel> createProperty(PropertyModel property);
  Future<void> updateProperty(PropertyModel property);
  Future<void> updatePropertyFields(
    String propertyId,
    Map<String, dynamic> fields,
  );
  Future<void> deleteProperty(String propertyId);
  Future<List<PropertyModel>> getAllProperties();
  Future<List<PropertyModel>> getPropertiesByUserId(String userId);
  Future<PropertyModel?> getPropertyById(String propertyId);
  Future<void> addToFavorites(String userId, String propertyId);
  Future<void> removeFromFavorites(String userId, String propertyId);
  Future<List<PropertyModel>> getFavorites(String userId);
  Future<bool> isFavorite(String userId, String propertyId);
}

class FirestorePropertyDataSourceImpl implements FirestorePropertyDataSource {
  final FirebaseFirestore _firebaseFirestore;

  FirestorePropertyDataSourceImpl({
    required FirebaseFirestore firebaseFirestore,
  }) : _firebaseFirestore = firebaseFirestore;

  @override
  Future<PropertyModel> createProperty(PropertyModel property) async {
    try {
      final docRef = _firebaseFirestore.collection('properties').doc();
      final propertyWithId = PropertyModel(
        id: docRef.id,
        ownerId: property.ownerId,
        ownerName: property.ownerName,
        title: property.title,
        description: property.description,
        address: property.address,
        price: property.price,
        area: property.area,
        rooms: property.rooms,
        bathrooms: property.bathrooms,
        propertyType: property.propertyType,
        isActive: property.isActive,
        createdAt: property.createdAt,
        updatedAt: property.updatedAt,
      );

      await docRef.set(propertyWithId.toJson());
      return propertyWithId;
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при создании объекта: ${e.message}',
      );
    }
  }

  @override
  Future<void> updateProperty(PropertyModel property) async {
    try {
      await _firebaseFirestore
          .collection('properties')
          .doc(property.id)
          .update(property.toJson());
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при обновлении объекта: ${e.message}',
      );
    }
  }

  @override
  Future<void> updatePropertyFields(
    String propertyId,
    Map<String, dynamic> fields,
  ) async {
    try {
      await _firebaseFirestore
          .collection('properties')
          .doc(propertyId)
          .update(fields);
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при обновлении объекта: ${e.message}',
      );
    }
  }

  @override
  Future<void> deleteProperty(String propertyId) async {
    try {
      await _firebaseFirestore
          .collection('properties')
          .doc(propertyId)
          .delete();
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при удалении объекта: ${e.message}',
      );
    }
  }

  @override
  Future<List<PropertyModel>> getAllProperties() async {
    try {
      final snapshot = await _firebaseFirestore
          .collection('properties')
          .where('isActive', isEqualTo: true)
          .get();

      print('Firestore: Получено ${snapshot.docs.length} всех свойств');

      final properties = <PropertyModel>[];
      for (var doc in snapshot.docs) {
        try {
          final model = PropertyModel.fromJson({...doc.data(), 'id': doc.id});
          properties.add(model);
          print('Успешно спарсен документ: ${doc.id}');
        } catch (e) {
          print('Ошибка при парсинге документа ${doc.id}: $e');
          print('Данные документа: ${doc.data()}');
          rethrow;
        }
      }

      // Сортируем по дате создания (новые первыми)
      properties.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return properties;
    } on FirebaseException catch (e) {
      print('FirebaseException в getAllProperties: ${e.message}');
      throw ServerException(
        message: 'Ошибка при получении объектов: ${e.message}',
      );
    } catch (e) {
      print('Exception в getAllProperties: $e');
      throw ServerException(message: 'Ошибка при получении объектов: $e');
    }
  }

  @override
  Future<List<PropertyModel>> getPropertiesByUserId(String userId) async {
    try {
      final snapshot = await _firebaseFirestore
          .collection('properties')
          .where('ownerId', isEqualTo: userId)
          .get();

      print(
        'Firestore: Получено ${snapshot.docs.length} документов для userId=$userId',
      );

      final properties = <PropertyModel>[];
      for (var doc in snapshot.docs) {
        try {
          final model = PropertyModel.fromJson({...doc.data(), 'id': doc.id});
          properties.add(model);
          print('Успешно спарсен документ: ${doc.id}');
        } catch (e) {
          print('Ошибка при парсинге документа ${doc.id}: $e');
          print('Данные документа: ${doc.data()}');
          rethrow;
        }
      }

      // Сортируем по дате создания (новые первыми)
      properties.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return properties;
    } on FirebaseException catch (e) {
      print('FirebaseException в getPropertiesByUserId: ${e.message}');
      throw ServerException(
        message: 'Ошибка при получении объектов: ${e.message}',
      );
    } catch (e) {
      print('Exception в getPropertiesByUserId: $e');
      throw ServerException(message: 'Ошибка при получении объектов: $e');
    }
  }

  @override
  Future<PropertyModel?> getPropertyById(String propertyId) async {
    try {
      final doc = await _firebaseFirestore
          .collection('properties')
          .doc(propertyId)
          .get();

      if (!doc.exists) return null;
      return PropertyModel.fromJson({...doc.data() ?? {}, 'id': doc.id});
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при получении объекта: ${e.message}',
      );
    }
  }

  @override
  Future<void> addToFavorites(String userId, String propertyId) async {
    try {
      await _firebaseFirestore
          .collection('favorites')
          .doc(userId)
          .collection('properties')
          .doc(propertyId)
          .set({
            'propertyId': propertyId,
            'addedAt': DateTime.now().toIso8601String(),
          });
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при добавлении в избранное: ${e.message}',
      );
    }
  }

  @override
  Future<void> removeFromFavorites(String userId, String propertyId) async {
    try {
      await _firebaseFirestore
          .collection('favorites')
          .doc(userId)
          .collection('properties')
          .doc(propertyId)
          .delete();
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при удалении из избранного: ${e.message}',
      );
    }
  }

  @override
  Future<List<PropertyModel>> getFavorites(String userId) async {
    try {
      final favSnapshot = await _firebaseFirestore
          .collection('favorites')
          .doc(userId)
          .collection('properties')
          .get();

      final propertyIds = favSnapshot.docs
          .map((doc) => doc['propertyId'] as String)
          .toList();

      if (propertyIds.isEmpty) return [];

      final properties = <PropertyModel>[];
      for (final propertyId in propertyIds) {
        final property = await getPropertyById(propertyId);
        if (property != null) {
          properties.add(property);
        }
      }

      return properties;
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при получении избранных: ${e.message}',
      );
    }
  }

  @override
  Future<bool> isFavorite(String userId, String propertyId) async {
    try {
      final doc = await _firebaseFirestore
          .collection('favorites')
          .doc(userId)
          .collection('properties')
          .doc(propertyId)
          .get();

      return doc.exists;
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'Ошибка при проверке избранного: ${e.message}',
      );
    }
  }
}

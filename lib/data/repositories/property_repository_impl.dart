import 'package:flutter_final_app/core/errors/exceptions.dart';
import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/data/datasources/firestore_property_datasource.dart';
import 'package:flutter_final_app/data/models/property_model.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';
import 'package:flutter_final_app/domain/repositories/property_repository.dart';
import 'package:dartz/dartz.dart';

class PropertyRepositoryImpl implements PropertyRepository {
  final FirestorePropertyDataSource dataSource;

  PropertyRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, PropertyEntity>> createProperty(
    PropertyEntity property,
  ) async {
    try {
      final propertyModel = PropertyModel.fromEntity(property);
      final result = await dataSource.createProperty(propertyModel);
      return Right(result.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateProperty(PropertyEntity property) async {
    try {
      final propertyModel = PropertyModel.fromEntity(property);
      await dataSource.updateProperty(propertyModel);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProperty(String propertyId) async {
    try {
      await dataSource.deleteProperty(propertyId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getAllProperties() async {
    try {
      final properties = await dataSource.getAllProperties();
      return Right(properties.map((p) => p.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getPropertiesByUserId(
    String userId,
  ) async {
    try {
      final properties = await dataSource.getPropertiesByUserId(userId);
      return Right(properties.map((p) => p.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      print('Ошибка в getPropertiesByUserId: $e');
      return Left(ServerFailure(message: 'Неизвестная ошибка: $e'));
    }
  }

  @override
  Future<Either<Failure, PropertyEntity?>> getPropertyById(
    String propertyId,
  ) async {
    try {
      final property = await dataSource.getPropertyById(propertyId);
      return Right(property?.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> addToFavorites(
    String userId,
    String propertyId,
  ) async {
    try {
      await dataSource.addToFavorites(userId, propertyId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromFavorites(
    String userId,
    String propertyId,
  ) async {
    try {
      await dataSource.removeFromFavorites(userId, propertyId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getFavorites(
    String userId,
  ) async {
    try {
      final properties = await dataSource.getFavorites(userId);
      return Right(properties.map((p) => p.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> isFavorite(
    String userId,
    String propertyId,
  ) async {
    try {
      final result = await dataSource.isFavorite(userId, propertyId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }
}

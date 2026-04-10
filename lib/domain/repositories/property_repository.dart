import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';
import 'package:dartz/dartz.dart';

abstract class PropertyRepository {
  Future<Either<Failure, PropertyEntity>> createProperty(
    PropertyEntity property,
  );

  Future<Either<Failure, void>> updateProperty(PropertyEntity property);

  Future<Either<Failure, void>> deleteProperty(String propertyId);

  Future<Either<Failure, List<PropertyEntity>>> getAllProperties();

  Future<Either<Failure, List<PropertyEntity>>> getPropertiesByUserId(
    String userId,
  );

  Future<Either<Failure, PropertyEntity?>> getPropertyById(String propertyId);

  Future<Either<Failure, void>> addToFavorites(
    String userId,
    String propertyId,
  );

  Future<Either<Failure, void>> removeFromFavorites(
    String userId,
    String propertyId,
  );

  Future<Either<Failure, List<PropertyEntity>>> getFavorites(String userId);

  Future<Either<Failure, bool>> isFavorite(String userId, String propertyId);
}




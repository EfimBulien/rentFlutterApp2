import 'package:flutter_final_app/core/errors/failures.dart';
import 'package:flutter_final_app/domain/entities/property_entity.dart';
import 'package:flutter_final_app/domain/repositories/property_repository.dart';
import 'package:dartz/dartz.dart';

class CreatePropertyUseCase {
  final PropertyRepository repository;

  CreatePropertyUseCase({required this.repository});

  Future<Either<Failure, PropertyEntity>> call({
    required PropertyEntity property,
  }) {
    return repository.createProperty(property);
  }
}

class UpdatePropertyUseCase {
  final PropertyRepository repository;

  UpdatePropertyUseCase({required this.repository});

  Future<Either<Failure, void>> call({required PropertyEntity property}) {
    return repository.updateProperty(property);
  }
}

class DeletePropertyUseCase {
  final PropertyRepository repository;

  DeletePropertyUseCase({required this.repository});

  Future<Either<Failure, void>> call({required String propertyId}) {
    return repository.deleteProperty(propertyId);
  }
}

class GetAllPropertiesUseCase {
  final PropertyRepository repository;

  GetAllPropertiesUseCase({required this.repository});

  Future<Either<Failure, List<PropertyEntity>>> call() {
    return repository.getAllProperties();
  }
}

class GetPropertiesByUserIdUseCase {
  final PropertyRepository repository;

  GetPropertiesByUserIdUseCase({required this.repository});

  Future<Either<Failure, List<PropertyEntity>>> call({required String userId}) {
    return repository.getPropertiesByUserId(userId);
  }
}

class GetPropertyByIdUseCase {
  final PropertyRepository repository;

  GetPropertyByIdUseCase({required this.repository});

  Future<Either<Failure, PropertyEntity?>> call({required String propertyId}) {
    return repository.getPropertyById(propertyId);
  }
}

class AddToFavoritesUseCase {
  final PropertyRepository repository;

  AddToFavoritesUseCase({required this.repository});

  Future<Either<Failure, void>> call({
    required String userId,
    required String propertyId,
  }) {
    return repository.addToFavorites(userId, propertyId);
  }
}

class RemoveFromFavoritesUseCase {
  final PropertyRepository repository;

  RemoveFromFavoritesUseCase({required this.repository});

  Future<Either<Failure, void>> call({
    required String userId,
    required String propertyId,
  }) {
    return repository.removeFromFavorites(userId, propertyId);
  }
}

class GetFavoritesUseCase {
  final PropertyRepository repository;

  GetFavoritesUseCase({required this.repository});

  Future<Either<Failure, List<PropertyEntity>>> call({required String userId}) {
    return repository.getFavorites(userId);
  }
}

class IsFavoriteUseCase {
  final PropertyRepository repository;

  IsFavoriteUseCase({required this.repository});

  Future<Either<Failure, bool>> call({
    required String userId,
    required String propertyId,
  }) {
    return repository.isFavorite(userId, propertyId);
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_final_app/data/datasources/firebase_auth_datasource.dart';
import 'package:flutter_final_app/data/datasources/firestore_property_datasource.dart';
import 'package:flutter_final_app/data/repositories/auth_repository_impl.dart';
import 'package:flutter_final_app/data/repositories/property_repository_impl.dart';
import 'package:flutter_final_app/domain/repositories/auth_repository.dart';
import 'package:flutter_final_app/domain/repositories/property_repository.dart';
import 'package:flutter_final_app/domain/usecases/get_current_user_usecase.dart';
import 'package:flutter_final_app/domain/usecases/login_usecase.dart';
import 'package:flutter_final_app/domain/usecases/logout_usecase.dart';
import 'package:flutter_final_app/domain/usecases/register_usecase.dart';
import 'package:flutter_final_app/domain/usecases/reset_password_usecase.dart';
import 'package:flutter_final_app/domain/usecases/send_email_verification_usecase.dart';
import 'package:flutter_final_app/domain/usecases/update_profile_usecase.dart';
import 'package:flutter_final_app/domain/usecases/property_usecases.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // Firebase
  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);

  // Data Sources
  getIt.registerSingleton<FirebaseAuthDataSource>(
    FirebaseAuthDataSourceImpl(firebaseAuth: getIt<FirebaseAuth>()),
  );

  // Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(dataSource: getIt<FirebaseAuthDataSource>()),
  );

  // Use Cases
  getIt.registerSingleton<RegisterUseCase>(
    RegisterUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<LoginUseCase>(
    LoginUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<LogoutUseCase>(
    LogoutUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<SendEmailVerificationUseCase>(
    SendEmailVerificationUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<GetCurrentUserUseCase>(
    GetCurrentUserUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<ResetPasswordUseCase>(
    ResetPasswordUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<UpdateProfileUseCase>(
    UpdateProfileUseCase(repository: getIt<AuthRepository>()),
  );

  // Property - Firebase
  getIt.registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance);

  // Property - Data Sources
  getIt.registerSingleton<FirestorePropertyDataSource>(
    FirestorePropertyDataSourceImpl(
      firebaseFirestore: getIt<FirebaseFirestore>(),
    ),
  );

  // Property - Repositories
  getIt.registerSingleton<PropertyRepository>(
    PropertyRepositoryImpl(dataSource: getIt<FirestorePropertyDataSource>()),
  );

  // Property - Use Cases
  getIt.registerSingleton<CreatePropertyUseCase>(
    CreatePropertyUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<UpdatePropertyUseCase>(
    UpdatePropertyUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<DeletePropertyUseCase>(
    DeletePropertyUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<GetAllPropertiesUseCase>(
    GetAllPropertiesUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<GetPropertiesByUserIdUseCase>(
    GetPropertiesByUserIdUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<GetPropertyByIdUseCase>(
    GetPropertyByIdUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<AddToFavoritesUseCase>(
    AddToFavoritesUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<RemoveFromFavoritesUseCase>(
    RemoveFromFavoritesUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<GetFavoritesUseCase>(
    GetFavoritesUseCase(repository: getIt<PropertyRepository>()),
  );

  getIt.registerSingleton<IsFavoriteUseCase>(
    IsFavoriteUseCase(repository: getIt<PropertyRepository>()),
  );
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_final_app/data/datasources/firebase_auth_datasource.dart';
import 'package:flutter_final_app/data/datasources/firestore_property_datasource.dart';
import 'package:flutter_final_app/data/datasources/firestore_lease_datasource.dart';
import 'package:flutter_final_app/data/repositories/auth_repository_impl.dart';
import 'package:flutter_final_app/data/repositories/property_repository_impl.dart';
import 'package:flutter_final_app/data/repositories/lease_repository_impl.dart';
import 'package:flutter_final_app/data/repositories/lease_pdf_repository_impl.dart';
import 'package:flutter_final_app/data/services/lease_pdf_generator.dart';
import 'package:flutter_final_app/domain/repositories/auth_repository.dart';
import 'package:flutter_final_app/domain/repositories/property_repository.dart';
import 'package:flutter_final_app/domain/repositories/lease_repository.dart';
import 'package:flutter_final_app/domain/repositories/lease_pdf_repository.dart';
import 'package:flutter_final_app/domain/usecases/get_current_user_usecase.dart';
import 'package:flutter_final_app/domain/usecases/login_usecase.dart';
import 'package:flutter_final_app/domain/usecases/logout_usecase.dart';
import 'package:flutter_final_app/domain/usecases/register_usecase.dart';
import 'package:flutter_final_app/domain/usecases/reset_password_usecase.dart';
import 'package:flutter_final_app/domain/usecases/send_email_verification_usecase.dart';
import 'package:flutter_final_app/domain/usecases/update_profile_usecase.dart';
import 'package:flutter_final_app/domain/usecases/property_usecases.dart';
import 'package:flutter_final_app/domain/usecases/lease_usecases.dart';
import 'package:flutter_final_app/domain/usecases/generate_lease_pdf_usecase.dart';
import 'package:flutter_final_app/presentation/bloc/dashboard_bloc/dashboard_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/lease_pdf_bloc/lease_pdf_bloc.dart';
import 'package:flutter_final_app/data/services/notification_service.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);

  getIt.registerSingleton<FirebaseAuthDataSource>(
    FirebaseAuthDataSourceImpl(firebaseAuth: getIt<FirebaseAuth>()),
  );

  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(dataSource: getIt<FirebaseAuthDataSource>()),
  );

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

  getIt.registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance);

  getIt.registerSingleton<FirestorePropertyDataSource>(
    FirestorePropertyDataSourceImpl(
      firebaseFirestore: getIt<FirebaseFirestore>(),
    ),
  );

  getIt.registerSingleton<PropertyRepository>(
    PropertyRepositoryImpl(dataSource: getIt<FirestorePropertyDataSource>()),
  );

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

  getIt.registerSingleton<DashboardBloc>(
    DashboardBloc(
      getAllPropertiesUseCase: getIt<GetAllPropertiesUseCase>(),
      addToFavoritesUseCase: getIt<AddToFavoritesUseCase>(),
      removeFromFavoritesUseCase: getIt<RemoveFromFavoritesUseCase>(),
      isFavoriteUseCase: getIt<IsFavoriteUseCase>(),
    ),
  );

  getIt.registerSingleton<ListingsBloc>(
    ListingsBloc(
      getPropertiesByUserIdUseCase: getIt<GetPropertiesByUserIdUseCase>(),
      deletePropertyUseCase: getIt<DeletePropertyUseCase>(),
    ),
  );

  getIt.registerSingleton<FavoritesBloc>(
    FavoritesBloc(
      getFavoritesUseCase: getIt<GetFavoritesUseCase>(),
      removeFromFavoritesUseCase: getIt<RemoveFromFavoritesUseCase>(),
    ),
  );

  // Lease - Data Sources
  getIt.registerSingleton<FirestoreLeaseDataSource>(
    FirestoreLeaseDataSourceImpl(firebaseFirestore: getIt<FirebaseFirestore>()),
  );

  // Lease - Repositories
  getIt.registerSingleton<LeaseRepository>(
    LeaseRepositoryImpl(
      leaseDataSource: getIt<FirestoreLeaseDataSource>(),
      propertyDataSource: getIt<FirestorePropertyDataSource>(),
    ),
  );

  // Lease - Use Cases
  getIt.registerSingleton<CreateLeaseUseCase>(
    CreateLeaseUseCase(repository: getIt<LeaseRepository>()),
  );

  getIt.registerSingleton<GetLeaseByIdUseCase>(
    GetLeaseByIdUseCase(repository: getIt<LeaseRepository>()),
  );

  getIt.registerSingleton<GetTenantLeasesUseCase>(
    GetTenantLeasesUseCase(repository: getIt<LeaseRepository>()),
  );

  getIt.registerSingleton<GetOwnerLeasesUseCase>(
    GetOwnerLeasesUseCase(repository: getIt<LeaseRepository>()),
  );

  getIt.registerSingleton<GetPendingLeasesUseCase>(
    GetPendingLeasesUseCase(repository: getIt<LeaseRepository>()),
  );

  getIt.registerSingleton<AcceptLeaseUseCase>(
    AcceptLeaseUseCase(repository: getIt<LeaseRepository>()),
  );

  getIt.registerSingleton<RejectLeaseUseCase>(
    RejectLeaseUseCase(repository: getIt<LeaseRepository>()),
  );

  getIt.registerSingleton<TerminateLeaseUseCase>(
    TerminateLeaseUseCase(repository: getIt<LeaseRepository>()),
  );

  // Notification Service (регистрация ДО LeaseBloc, т.к. он его использует)
  getIt.registerSingleton<NotificationService>(NotificationService());

  // Lease - BLoCs
  getIt.registerSingleton<LeaseBloc>(
    LeaseBloc(
      createLeaseUseCase: getIt<CreateLeaseUseCase>(),
      getLeaseByIdUseCase: getIt<GetLeaseByIdUseCase>(),
      getTenantLeasesUseCase: getIt<GetTenantLeasesUseCase>(),
      getOwnerLeasesUseCase: getIt<GetOwnerLeasesUseCase>(),
      getPendingLeasesUseCase: getIt<GetPendingLeasesUseCase>(),
      acceptLeaseUseCase: getIt<AcceptLeaseUseCase>(),
      rejectLeaseUseCase: getIt<RejectLeaseUseCase>(),
      terminateLeaseUseCase: getIt<TerminateLeaseUseCase>(),
      notificationService: getIt<NotificationService>(),
    ),
  );

  // Lease PDF - Service & Repository & UseCase (сначала зависимости)
  getIt.registerSingleton<LeasePdfGenerator>(LeasePdfGenerator());

  getIt.registerSingleton<LeasePdfRepository>(
    LeasePdfRepositoryImpl(getIt<LeasePdfGenerator>()),
  );

  getIt.registerSingleton<GenerateLeasePdfUseCase>(
    GenerateLeasePdfUseCase(getIt<LeasePdfRepository>()),
  );

  getIt.registerFactory<LeasePdfBloc>(
    () => LeasePdfBloc(generateLeasePdfUseCase: getIt<GenerateLeasePdfUseCase>()),
  );
}

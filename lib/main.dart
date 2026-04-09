import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/config/app_router.dart';
import 'package:flutter_final_app/config/service_locator.dart'
    show setupServiceLocator, getIt;
import 'package:flutter_final_app/config/theme/app_theme.dart';
import 'package:flutter_final_app/domain/usecases/get_current_user_usecase.dart';
import 'package:flutter_final_app/domain/usecases/login_usecase.dart';
import 'package:flutter_final_app/domain/usecases/logout_usecase.dart';
import 'package:flutter_final_app/domain/usecases/register_usecase.dart';
import 'package:flutter_final_app/domain/usecases/reset_password_usecase.dart';
import 'package:flutter_final_app/domain/usecases/send_email_verification_usecase.dart';
import 'package:flutter_final_app/domain/usecases/update_profile_usecase.dart';
import 'package:flutter_final_app/domain/usecases/property_usecases.dart';
import 'package:flutter_final_app/firebase_options.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_event.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';
import 'package:flutter_final_app/presentation/bloc/theme_bloc/theme_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/theme_bloc/theme_state.dart';
import 'package:flutter_final_app/presentation/bloc/property_bloc/property_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/dashboard_bloc/dashboard_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/listings_bloc/listings_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_bloc.dart';
import 'package:flutter_final_app/presentation/bloc/lease_bloc/lease_pdf_bloc.dart';
import 'package:flutter_final_app/data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  setupServiceLocator();

  // Инициализируем сервис уведомлений
  await getIt<NotificationService>().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeBloc()),
        BlocProvider(
          create: (_) => AuthBloc(
            registerUseCase: getIt<RegisterUseCase>(),
            loginUseCase: getIt<LoginUseCase>(),
            logoutUseCase: getIt<LogoutUseCase>(),
            sendEmailVerificationUseCase: getIt<SendEmailVerificationUseCase>(),
            getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
            resetPasswordUseCase: getIt<ResetPasswordUseCase>(),
            updateProfileUseCase: getIt<UpdateProfileUseCase>(),
          )..add(const GetCurrentUserEvent()),
        ),
        // Property BLoC - для AddPropertyPage
        BlocProvider(
          create: (_) => PropertyBloc(
            createPropertyUseCase: getIt<CreatePropertyUseCase>(),
            updatePropertyUseCase: getIt<UpdatePropertyUseCase>(),
            deletePropertyUseCase: getIt<DeletePropertyUseCase>(),
            getAllPropertiesUseCase: getIt<GetAllPropertiesUseCase>(),
            getPropertiesByUserIdUseCase: getIt<GetPropertiesByUserIdUseCase>(),
            getPropertyByIdUseCase: getIt<GetPropertyByIdUseCase>(),
            addToFavoritesUseCase: getIt<AddToFavoritesUseCase>(),
            removeFromFavoritesUseCase: getIt<RemoveFromFavoritesUseCase>(),
            getFavoritesUseCase: getIt<GetFavoritesUseCase>(),
            isFavoriteUseCase: getIt<IsFavoriteUseCase>(),
          ),
        ),
        // Dashboard BLoC - для страницы всех объявлений
        BlocProvider(create: (_) => getIt<DashboardBloc>()),
        // Listings BLoC - для страницы объявлений пользователя
        BlocProvider(create: (_) => getIt<ListingsBloc>()),
        // Favorites BLoC - для страницы избранного
        BlocProvider(create: (_) => getIt<FavoritesBloc>()),
        // Lease BLoC - для оформления договоров аренды
        BlocProvider(create: (_) => getIt<LeaseBloc>()),
        // Lease PDF BLoC - для генерации PDF договоров
        BlocProvider(create: (_) => getIt<LeasePdfBloc>()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              final isAuthenticated = authState is AuthenticatedState;

              return MaterialApp(
                title: 'RealEstate',
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeState is DarkThemeState
                    ? ThemeMode.dark
                    : ThemeMode.light,
                debugShowCheckedModeBanner: false,
                routes: AppRouter.getRoutes(),
                home: AppRouter.getInitialScreen(isAuthenticated),
              );
            },
          );
        },
      ),
    );
  }
}

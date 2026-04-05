import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_final_app/domain/usecases/get_current_user_usecase.dart';
import 'package:flutter_final_app/domain/usecases/login_usecase.dart';
import 'package:flutter_final_app/domain/usecases/logout_usecase.dart';
import 'package:flutter_final_app/domain/usecases/register_usecase.dart';
import 'package:flutter_final_app/domain/usecases/reset_password_usecase.dart';
import 'package:flutter_final_app/domain/usecases/send_email_verification_usecase.dart';
import 'package:flutter_final_app/domain/usecases/update_profile_usecase.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_event.dart';
import 'package:flutter_final_app/presentation/bloc/auth_bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final RegisterUseCase registerUseCase;
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final UpdateProfileUseCase updateProfileUseCase;

  AuthBloc({
    required this.registerUseCase,
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.sendEmailVerificationUseCase,
    required this.getCurrentUserUseCase,
    required this.resetPasswordUseCase,
    required this.updateProfileUseCase,
  }) : super(const AuthInitialState()) {
    on<RegisterEvent>(_onRegister);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<SendEmailVerificationEvent>(_onSendEmailVerification);
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<ResetPasswordEvent>(_onResetPassword);
    on<UpdateProfileEvent>(_onUpdateProfile);
  }

  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoadingState());

    final result = await registerUseCase.call(
      email: event.email,
      password: event.password,
      displayName: event.displayName,
    );

    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (user) => emit(AuthenticatedState(user: user)),
    );
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoadingState());

    final result = await loginUseCase.call(
      email: event.email,
      password: event.password,
    );

    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (user) => emit(AuthenticatedState(user: user)),
    );
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoadingState());

    final result = await logoutUseCase.call();

    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (_) => emit(const UnauthenticatedState()),
    );
  }

  Future<void> _onSendEmailVerification(
    SendEmailVerificationEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());

    final result = await sendEmailVerificationUseCase.call();

    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (_) => emit(
        const EmailVerificationSentState(
          message: 'Письмо подтверждения отправлено на вашу почту',
        ),
      ),
    );
  }

  Future<void> _onGetCurrentUser(
    GetCurrentUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());

    final result = await getCurrentUserUseCase.call();

    result.fold(
      (failure) => emit(const UnauthenticatedState()),
      (user) => emit(AuthenticatedState(user: user)),
    );
  }

  Future<void> _onResetPassword(
    ResetPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());

    final result = await resetPasswordUseCase.call(email: event.email);

    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (_) => emit(
        const PasswordResetSentState(
          message: 'Письмо для сброса пароля отправлено на вашу почту',
        ),
      ),
    );
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());

    final result = await updateProfileUseCase.call(
      displayName: event.displayName,
    );

    result.fold(
      (failure) => emit(AuthErrorState(message: failure.message)),
      (user) => emit(AuthenticatedState(user: user)),
    );
  }
}

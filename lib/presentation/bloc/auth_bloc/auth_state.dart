import 'package:equatable/equatable.dart';
import 'package:flutter_final_app/domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {
  const AuthInitialState();
}

class AuthLoadingState extends AuthState {
  const AuthLoadingState();
}

class AuthenticatedState extends AuthState {
  final UserEntity user;

  const AuthenticatedState({required this.user});

  @override
  List<Object> get props => [user];
}

class UnauthenticatedState extends AuthState {
  const UnauthenticatedState();
}

class EmailVerificationSentState extends AuthState {
  final String message;

  const EmailVerificationSentState({required this.message});

  @override
  List<Object> get props => [message];
}

class EmailVerifiedState extends AuthState {
  const EmailVerifiedState();
}

class PasswordResetSentState extends AuthState {
  final String message;

  const PasswordResetSentState({required this.message});

  @override
  List<Object> get props => [message];
}

class AuthErrorState extends AuthState {
  final String message;

  const AuthErrorState({required this.message});

  @override
  List<Object> get props => [message];
}

class AuthSuccessState extends AuthState {
  final String message;

  const AuthSuccessState({required this.message});

  @override
  List<Object> get props => [message];
}

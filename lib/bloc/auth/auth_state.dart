part of 'auth_bloc.dart';

sealed class AuthState {}

final class AuthStateInitial extends AuthState {}

final class LoginLoading extends AuthState {}

final class LoginFail extends AuthState {
  final String reason;

  LoginFail({required this.reason});
}

final class LoginSuccess extends AuthState {
  final String userEmail;
  LoginSuccess({required this.userEmail});
}

final class CreateAccountLoading extends AuthState {}

final class CreateAccountFail extends AuthState {
  final String reason;
  CreateAccountFail({required this.reason});
}

class CreateAccountSuccess extends AuthState {
  final String email;
  CreateAccountSuccess({required this.email});
}

class ActivationLoading extends AuthState {}

class ActivationSuccess extends AuthState {}

class ActivationFail extends AuthState {
  final String reason;
  ActivationFail({required this.reason});
}

class UserProfileLoading extends AuthState {}

class UserProfileLoaded extends AuthState {
  final UserProfile userProfile;
  UserProfileLoaded({required this.userProfile});
}

class ResetPasswordLoading extends AuthState {}

class ResetPasswordSuccess extends AuthState {
  final String message;

  ResetPasswordSuccess({required this.message});

  List<Object> get props => [message];
}

class ResetPasswordFailure extends AuthState {
  final String error;

  ResetPasswordFailure({required this.error});

  List<Object> get props => [error];
}

class UserProfileError extends AuthState {
  final String message;
  UserProfileError({required this.message});
}

class CheckAuthStatusError extends AuthState {
  final String message;
  CheckAuthStatusError({required this.message});
}

final class LoggedOut extends AuthState {}

class ChangePasswordLoading extends AuthState {}

class ChangePasswordSuccess extends AuthState {}

class ChangePasswordFailure extends AuthState {
  final String error;
  ChangePasswordFailure({required this.error});
  List<Object> get props => [error];
}

class LogoutSuccess extends AuthState {}

class LogoutInProgress extends AuthState {}

class LogoutFailure extends AuthState {
  final String error;
  LogoutFailure({required this.error});
  List<Object> get props => [error];
}
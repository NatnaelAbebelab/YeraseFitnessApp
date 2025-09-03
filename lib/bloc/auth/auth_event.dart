part of 'auth_bloc.dart';

sealed class AuthEvent {}

class LoginUser extends AuthEvent {
  final String email;
  final String password;

  LoginUser({required this.email, required this.password});
}

class CheckAuthStatus extends AuthEvent {
  CheckAuthStatus();
}

class CreateAccount extends AuthEvent {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String phone;
  final double weight;
  final double height;
  final int age;
  final String gender;

  CreateAccount(
      {required this.firstName,
      required this.lastName,
      required this.email,
      required this.password,
      required this.phone,
      required this.weight,
      required this.height,
      required this.age,
      required this.gender});
}

class VerifyActivationCode extends AuthEvent {
  final String code;
  final String email;

  VerifyActivationCode({required this.code, required this.email});

  List<Object?> get props => [code, email];
}

class ResendActivationCode extends AuthEvent {
  final String email;

  ResendActivationCode({required this.email});

  List<Object?> get props => [email];
}

class RequestPasswordReset extends AuthEvent {
  final String email;

  RequestPasswordReset({required this.email});

  List<Object> get props => [email];
}

class FetchUserProfile extends AuthEvent {
  final String email;
  FetchUserProfile({required this.email});
}

class RequestChangePassword extends AuthEvent {
  final String currentPassword;
  final String newPassword;

  RequestChangePassword({required this.currentPassword, required this.newPassword});

  List<Object> get props => [currentPassword, newPassword];
}

class LogoutRequested extends AuthEvent {}

class LogoutUser extends AuthEvent {
  final bool navigateToLogin;
  LogoutUser({this.navigateToLogin = true});

  List<Object> get props => [navigateToLogin];
}

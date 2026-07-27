import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/settings/settings.dart';
import '../../data/get_me_model.dart';
import '../../repositories/auth_repository.dart' show AuthRepository;
import '../../repositories/get_me_repository.dart';
import '../../repositories/reset_password_repository.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final UserProfileRepository userProfileRepository;
  final ResetPasswordRepository resetPasswordRepository;

  AuthBloc({required this.authRepository, required this.userProfileRepository, required this.resetPasswordRepository}) : super(AuthStateInitial()) {
    on<LoginUser>(_onLoginUser);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<CreateAccount>(_onCreateAccount);
    on<VerifyActivationCode>(_onVerifyActivationCode);
    on<ResendActivationCode>(_onResendActivationCode);
    on<FetchUserProfile>(_onFetchUserProfile);
    on<RequestPasswordReset>(_onRequestPasswordReset);
    on<RequestChangePassword>(_onRequestChangePassword);
    on<LogoutUser>(_onLogoutUser);
  }

  void _onLoginUser(LoginUser event, Emitter<AuthState> emit) async {
    emit(LoginLoading());
    final res = await authRepository.login(
        email: event.email, password: event.password);
    res.fold(
      (l) => emit(LoginFail(reason: l.reason)),
      (r) {
        emit(
          LoginSuccess(userEmail: event.email),
        );
        add(FetchUserProfile(email: event.email));
      }
    );
  }

  void _onCheckAuthStatus(
      CheckAuthStatus event,
      Emitter<AuthState> emit,
      ) async {
    try {
      final String? userToken = await Settings.getAccessToken();
      final String? userEmail = await Settings.getUserEmail();

      if (userToken != null && userEmail != null) {
        add(FetchUserProfile(email: userEmail));
      } else {
        emit(AuthStateInitial());
      }
    } catch (e) {
      log("[AUTH_BLOC] Error during _onCheckAuthStatus: $e");
      emit(CheckAuthStatusError(message: "Error checking auth status: ${e.toString()}"));
    }
  }

  void _onCreateAccount(CreateAccount event, Emitter<AuthState> emit) async {
    emit(CreateAccountLoading());
    final res = await authRepository.createAccount(
      firstName: event.firstName,
      lastName: event.lastName,
      email: event.email,
      phone: event.phone,
      password: event.password,
      weight: event.weight,
      height: event.height,
      age: event.age,
      gender: event.gender,
    );
    res.fold(
          (l) => emit(CreateAccountFail(reason: l.reason)),
          (r) => emit(CreateAccountSuccess(email: r)),
    );
  }

  void _onVerifyActivationCode(VerifyActivationCode event, Emitter<AuthState> emit) async {
    if (event.email.isEmpty) {
      emit(ActivationFail(reason: 'No email provided for verification'));
      return;
    }
    emit(ActivationLoading());
    final res = await authRepository.verifyActivationCode(
      code: event.code,
      email: event.email,
    );
    res.fold(
          (l) => emit(ActivationFail(reason: l.reason)),
          (r) => emit(ActivationSuccess()),
    );
  }

  void _onResendActivationCode(ResendActivationCode event, Emitter<AuthState> emit) async {
    if (event.email.isEmpty) {
      emit(ActivationFail(reason: 'No email provided to resend code'));
      return;
    }
    emit(ActivationLoading());
    final res = await authRepository.resendActivationCode(email: event.email);
    res.fold(
          (l) => emit(ActivationFail(reason: l.reason)),
          (r) => null,
    );
  }

  void _onFetchUserProfile(FetchUserProfile event, Emitter<AuthState> emit) async {
    emit(UserProfileLoading());
    log("[AUTH_BLOC] Fetching user profile for email: ${event.email}");
    final result = await userProfileRepository.fetchUserProfile(event.email);

    result.fold(
          (failure) {
        log("[AUTH_BLOC] Failed to fetch user profile: ${failure.reason}");
        emit(UserProfileError(message: failure.reason));
      },
          (userProfile) {
        log("[AUTH_BLOC] Successfully fetched user profile: $userProfile");
        emit(UserProfileLoaded(userProfile: userProfile));
      },
    );
  }

  Future<void> _onRequestPasswordReset(
      RequestPasswordReset event,
      Emitter<AuthState> emit,
      ) async {
    emit(ResetPasswordLoading());
    try {
      final result = await resetPasswordRepository.requestPasswordReset(
        email: event.email,
      );

      result.fold(
            (failure) => emit(ResetPasswordFailure(error: failure.reason)),
            (successMessage) => emit(ResetPasswordSuccess(message: successMessage)),
      );
    } catch (e) {
      emit(ResetPasswordFailure(error: 'An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<void> _onRequestChangePassword(
      RequestChangePassword event,
      Emitter<AuthState> emit,
      ) async {
    emit(ChangePasswordLoading());
    final result = await authRepository.changePassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );

    result.fold(
          (failure) => emit(ChangePasswordFailure(error: failure.reason)),
          (success) => emit(ChangePasswordSuccess()),
    );
  }

  Future<void> _onLogoutUser(
      LogoutUser event,
      Emitter<AuthState> emit,
      ) async {
    emit(LogoutInProgress());

    bool localLogoutSuccess = false;
    String serverLogoutError = "";

    try {
      final result = await authRepository.logout();
      result.fold(
            (failure) {
          serverLogoutError = failure.reason;
        },
            (_) {
        },
      );
    } catch (e) {
      serverLogoutError = "An unexpected error occurred during server logout: ${e.toString()}";
    }

    try {
      await Settings.clearUserSettings();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userToken');
      await prefs.setBool('accountCreated', false);
      localLogoutSuccess = true;
    } catch (e) {
      localLogoutSuccess = false;
    }

    if (localLogoutSuccess) {
      emit(LogoutSuccess());
      if (serverLogoutError.isNotEmpty) {
        log("Note: Server logout encountered an issue: $serverLogoutError");
      }
    } else {
      emit(LogoutFailure(error: "Critical error: Failed to clear local user session. $serverLogoutError".trim()));
    }
  }
}

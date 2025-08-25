import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/get_me_model.dart';
import 'package:yerase/repositories/get_me_repository.dart';
import 'package:yerase/core/settings/settings.dart';
part 'user_profile_state.dart';

class UserProfileCubit extends Cubit<UserProfileState> {
  final UserProfileRepository _userProfileRepository;

  UserProfileCubit(this._userProfileRepository) : super(UserProfileInitial());

  Future<void> fetchGetMe() async {
    // Prevent multiple simultaneous fetches if already loading
    if (state is UserProfileLoading) return;

    emit(UserProfileLoading());
    final failureOrUserProfile = await _userProfileRepository.fetchUserProfile(Settings.getUserEmail() as String);

    failureOrUserProfile.fold(
          (failure) => emit(UserProfileError(failure.reason)), // Use failure.message or customize
          (userProfile) => emit(UserProfileLoaded(userProfile)),
    );
  }

  // Optional: A method to clear user profile data, e.g., on logout
  void clearUserProfile() {
    emit(UserProfileInitial());
  }
}

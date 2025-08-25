import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/core/settings/settings.dart';
import 'package:yerase/repositories/profile_repository.dart';
import 'package:yerase/data/get_me_model.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository profileRepository;

  ProfileBloc({required this.profileRepository}) : super(ProfileInitial()) {
    on<FetchUserProfile>(_onFetchUserProfile);
    on<UpdateUserProfileEvent>(_onUpdateUserProfile);
  }

  Future<void> _onFetchUserProfile(
      FetchUserProfile event, Emitter<ProfileState> emit) async {

    emit(ProfileFetchLoading());

    final result = await profileRepository.fetchUserProfile();
    await result.fold<Future<void>>(
          (failure) async {
        if (!emit.isDone) {
          emit(ProfileFetchFailure(error: failure.reason));
        }
      },
          (userProfile) async {
        if (!emit.isDone) {
          emit(ProfileFetchSuccess(userProfile: userProfile));
        }
      },
    );
  }

  Future<void> _onUpdateUserProfile(
      UpdateUserProfileEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileUpdateInProgress());

    final result = await profileRepository.updateUserProfile(
      fname: event.fname,
      lname: event.lname,
      email: event.email,
      phone: event.phone,
      weight: event.weight,
      height: event.height,
      gender: event.gender,
      birthday: event.birthday,
      profileImage: event.profileImageFile,
    );

    await result.fold<Future<void>>(
          (failure) async {
        if (!emit.isDone) {
          emit(ProfileUpdateFailure(error: failure.reason));
        }
      },
          (successMessage) async {
        if (event.email != null && event.email!.isNotEmpty) {
          try {
            final currentStoredEmail = await Settings.getUserEmail();
            if (currentStoredEmail != event.email) {
              await Settings.setUserEmail(event.email!);
              log("[ProfileBloc] User email updated in settings: ${event.email}");
            }
          } catch (e) {
            log("[ProfileBloc] Error updating email in settings: $e");
          }
        }

        if (!emit.isDone) {
          emit(ProfileUpdateSuccess(message: successMessage));
        }
      },
    );
  }
}

part of 'profile_bloc.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileUpdateInProgress extends ProfileState {}

class ProfileUpdateSuccess extends ProfileState {
  final String message;
  const ProfileUpdateSuccess({this.message = "Profile updated successfully!"});


  @override
  List<Object> get props => [message];
}

class ProfileFetchLoading extends ProfileState {
  const ProfileFetchLoading();
}

class ProfileFetchSuccess extends ProfileState {
  final UserProfile userProfile;
  const ProfileFetchSuccess({required this.userProfile});

  @override
  List<Object> get props => [userProfile];
}


class ProfileUpdateFailure extends ProfileState {
  final String error;

  const ProfileUpdateFailure({required this.error});

  @override
  List<Object> get props => [error];
}

class ProfileFetchFailure extends ProfileState {
  final String error;
  const ProfileFetchFailure({required this.error});

  @override
  List<Object> get props => [error];
}


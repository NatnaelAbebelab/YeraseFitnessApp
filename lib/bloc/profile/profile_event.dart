part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class FetchUserProfile extends ProfileEvent {
  const FetchUserProfile();
}

class UpdateUserProfileEvent extends ProfileEvent {
  final String? fname;
  final String? lname;
  final String? email;
  final String? phone;
  final String? weight;
  final String? height;
  final DateTime? birthday;
  final String? gender;
  final File? profileImageFile;

  const UpdateUserProfileEvent({
    this.fname,
    this.lname,
    this.email,
    this.phone,
    this.weight,
    this.height,
    this.birthday,
    this.gender,
    this.profileImageFile,
  });

  @override
  List<Object?> get props => [
    fname,
    lname,
    email,
    phone,
    weight,
    height,
    birthday,
    gender,
    profileImageFile,
  ];
}
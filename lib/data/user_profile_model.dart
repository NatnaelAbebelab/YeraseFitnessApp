class UserProfileModel {
  final String fname;
  final String lname;
  final String email;
  final String phone;
  final String? username;
  final String? weight;
  final String? height;
  final DateTime? birthday;
  final String? gender;
  final String? profileImageUrl;

  UserProfileModel({
    required this.fname,
    required this.lname,
    required this.email,
    required this.phone,
    this.username,
    this.weight,
    this.height,
    this.birthday,
    this.gender,
    this.profileImageUrl,
  });
}

final mockUser = UserProfileModel(
  fname: "Natnael",
  lname: "Abebe",
  email: "natnael.abebe@example.com",
  phone: "0955476513",
  username: "nati_a",
  weight: "70",
  height: "1.75",
  birthday: DateTime(1996, 5, 15),
  gender: "M",
  profileImageUrl: null,
);
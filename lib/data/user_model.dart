class UserModel {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? password;
  final String? phone;
  final double? weight;
  final double? height;
  final int? age;
  final String? gender;

  UserModel({
    this.firstName,
    this.lastName,
    this.email,
    this.password,
    this.phone,
    this.weight,
    this.height,
    this.age,
    this.gender,
  });

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? password,
    String? phone,
    double? weight,
    double? height,
    int? age,
    String? gender,
  }) {
    return UserModel(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      age: age ?? this.age,
      gender: gender ?? this.gender,
    );
  }
}

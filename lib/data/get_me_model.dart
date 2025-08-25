class UserProfile {
  final String id;
  final int userId;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String phone;
  final double weight;
  final double height;
  final int age;
  final String gender;
  final String profile;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime recordTime;

  UserProfile({
    required this.id,
    required this.userId,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.phone,
    required this.weight,
    required this.height,
    required this.age,
    required this.gender,
    required this.profile,
    required this.createdAt,
    required this.updatedAt,
    required this.recordTime,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['_id'],
      userId: json['user']['id'],
      username: json['user']['username'],
      firstName: json['user']['first_name'],
      lastName: json['user']['last_name'],
      email: json['user']['email'],
      role: json['user']['role'],
      phone: json['phone'],
      weight: double.parse(json['weight']),
      height: double.parse(json['height']),
      age: int.parse(json['age']),
      gender: json['gender'],
      profile: json['profile'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      recordTime: DateTime.parse(json['record_time']),
    );
  }
}

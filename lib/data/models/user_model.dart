class UserModel {
  final String email;
  final String firstName;
  final String lastName;
  final String? mobile;
  final String? photo;

  UserModel({
    required this.email,
    required this.firstName,
    required this.lastName,
    this.mobile,
    this.photo,
  });

  // Convert JSON to UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      email: json['email'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      mobile: json['mobile'] as String?,
      photo: json['photo'] as String?,
    );
  }

  // Convert UserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'photo': photo,
    };
  }

  // Get full name
  String get fullName => '$firstName $lastName';
}

enum UserRole { admin, user }

class UserModel {
  final String id;
  final String username;
  final String password;
  final String fullName;
  final UserRole role;

  UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
    required this.role,
  });
}

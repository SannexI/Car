import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel ({
    required super.id, 
    required super.email, 
    required super.username,
  });

  factory AuthUserModel.fromMock({
    required String email, 
    required String username,
  }) {
    return AuthUserModel(id: DateTime.now().microsecondsSinceEpoch.toString(), email: email, username: username);
  }
}
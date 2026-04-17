import '../../domain/entities/auth_user.dart';
import '../../domain/repository/auth_repository.dart';
import '../models/auth_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    if (email.isEmpty || password.isEmpty) {
      throw Exception('Заполните все поля');
    }

    if (!email.contains('@')) {
      throw Exception('Некорректный email');
    }

    return AuthUserModel.fromMock(
      email: email,
      username: 'User_Name',
    );
  }

  @override
  Future<AuthUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      throw Exception('Заполните все поля');
    }

    if (!email.contains('@')) {
      throw Exception('Некорректный email');
    }

    if (password.length < 6) {
      throw Exception('Пароль должен быть не короче 6 символов');
    }

    return AuthUserModel.fromMock(
      email: email,
      username: username,
    );
  }
}
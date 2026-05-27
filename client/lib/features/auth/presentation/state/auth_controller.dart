import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../../../core/theme/app_theme_controller.dart';
import '../../../../core/units/app_unit_system_controller.dart';

class AuthController extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;

  AuthController({
    LoginUseCase? loginUseCase,
    RegisterUseCase? registerUseCase,
    LogoutUseCase? logoutUseCase,
  })  : _loginUseCase = loginUseCase ?? LoginUseCase(AuthRepositoryImpl()),
        _registerUseCase =
            registerUseCase ?? RegisterUseCase(AuthRepositoryImpl()),
        _logoutUseCase = logoutUseCase ?? LogoutUseCase(AuthRepositoryImpl());

  bool isLoading = false;
  String? errorMessage;
  AuthUser? currentUser;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      currentUser = await _loginUseCase(
        email: email,
        password: password,
      );

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      currentUser = await _registerUseCase(
        username: username,
        email: email,
        password: password,
      );

      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _logoutUseCase();

      currentUser = null;
      AppThemeController.instance.resetToDefault();
      AppUnitSystemController.instance.resetToDefault();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
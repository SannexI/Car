import 'package:flutter/material.dart';

import '../../../garage/presentation/pages/garage_page.dart';
import '../state/auth_controller.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_logo.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authController = AuthController();

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _authController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пароли не совпадают'),
        ),
      );
      return;
    }

    final success = await _authController.register(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: password,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const GaragePage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_authController.errorMessage ?? 'Ошибка регистрации'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _authController,
      builder: (context, _) {
        return Scaffold(
          body: AuthBackground(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 380,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Transform.translate(
                          offset: const Offset(-12, 0),
                          child: const AuthLogo(size: 80),
                        ),
                        const SizedBox(height: 30),

                        const AuthHeader(
                          title: 'Регистрация',
                          subtitle:
                              'Зарегистрируйтесь сейчас, чтобы\nоткрыть бесплатные возможности в\nконтроле над авто',
                        ),

                        const SizedBox(height: 30),

                        AuthTextField(
                          controller: _emailController,
                          hintText: 'Почта или номер телефона',
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 12),

                        AuthTextField(
                          controller: _usernameController,
                          hintText: 'Имя пользователя',
                        ),

                        const SizedBox(height: 12),

                        AuthTextField(
                          controller: _passwordController,
                          hintText: 'Пароль',
                          obscureText: true,
                        ),

                        const SizedBox(height: 12),

                        AuthTextField(
                          controller: _confirmPasswordController,
                          hintText: 'Подтверждение пароля',
                          obscureText: true,
                        ),

                        const SizedBox(height: 86),

                        AuthPrimaryButton(
                          text: 'Зарегистрироваться',
                          onPressed: _handleRegister,
                          isLoading: _authController.isLoading,
                        ),

                        const SizedBox(height: 10),

                        Center(
                          child: Text(
                            'Уже есть аккаунт?',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),

                        Center(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'Авторизоваться',
                              style: TextStyle(
                                color: Color(0xFF4D72FF),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
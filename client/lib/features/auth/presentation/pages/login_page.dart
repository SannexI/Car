import 'package:flutter/material.dart';

import '../../../garage/presentation/pages/garage_page.dart';
import '../state/auth_controller.dart';
import '../widgets/auth_background.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_logo.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authController = AuthController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _authController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final success = await _authController.login(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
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
          content: Text(_authController.errorMessage ?? 'Ошибка входа'),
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

                        const SizedBox(height: 34),

                        const AuthHeader(
                          title: 'Вход',
                          subtitle:
                              'Войдите сейчас, чтобы сохранить\nданные о вашем авто',
                        ),

                        const SizedBox(height: 38),

                        AuthTextField(
                          controller: _emailController,
                          hintText: 'Почта или Имя пользователя',
                          keyboardType: TextInputType.emailAddress,
                          suffixIcon: Icons.person,
                        ),

                        const SizedBox(height: 14),

                        AuthTextField(
                          controller: _passwordController,
                          hintText: 'Пароль',
                          obscureText: true,
                        ),

                        const SizedBox(height: 8),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Забыли пароль?',
                              style: TextStyle(
                                color: Color(0xFF4D72FF),
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 78),

                        AuthPrimaryButton(
                          text: 'Войти в аккаунт',
                          onPressed: _handleLogin,
                          isLoading: _authController.isLoading,
                        ),

                        const SizedBox(height: 10),

                        Center(
                          child: Text(
                            'Ещё нет аккаунта?',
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
                                  builder: (_) => const RegisterPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'Зарегистрироваться',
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
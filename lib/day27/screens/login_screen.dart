// Login Form Screen
// - LoginBloc с валидацией email и пароля
// - Три состояния: Initial, Loading, Success, Error
/// - Отдельные TextField компоненты (маленькие виджеты)
/// - Обработка ошибок валидации
/// - Разные UI для каждого состояния
library;


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/login_bloc.dart';

// ===== SMALL COMPONENTS =====

/// EmailTextField - отдельный виджет для email поля
class EmailTextField extends StatefulWidget {
  final Function(String) onChanged;

  const EmailTextField({super.key, required this.onChanged});

  @override
  State<EmailTextField> createState() => _EmailTextFieldState();
}

class _EmailTextFieldState extends State<EmailTextField> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: 'example@mail.com',
        prefixIcon: const Icon(Icons.email),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

/// PasswordTextField - отдельный виджет для пароля
class PasswordTextField extends StatefulWidget {
  final Function(String) onChanged;

  const PasswordTextField({super.key, required this.onChanged});

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  final controller = TextEditingController();
  bool obscureText = true;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: widget.onChanged,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: 'Password',
        hintText: 'At least 6 characters',
        prefixIcon: const Icon(Icons.lock),
        suffixIcon: IconButton(
          icon: Icon(obscureText ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => obscureText = !obscureText),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

/// SubmitButton - отдельный виджет для кнопки отправки
class SubmitButton extends StatelessWidget {
  final Function() onPressed;
  final bool isLoading;

  const SubmitButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Login'),
      ),
    );
  }
}

/// SuccessMessage - отдельный виджет для сообщения об успехе
class SuccessMessage extends StatelessWidget {
  final String email;

  const SuccessMessage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 48),
          const SizedBox(height: 16),
          Text(
            'Login Successful!',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Welcome, $email'),
        ],
      ),
    );
  }
}

/// ErrorMessage - отдельный виджет для ошибки
class ErrorMessage extends StatelessWidget {
  final String message;

  const ErrorMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Icon(Icons.error, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          Text('Login Failed', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}

// ===== MAIN SCREEN =====

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String email = '';
  String password = '';

  void _handleLogin() {
    context.read<LoginBloc>().add(
      LoginSubmitted(email: email, password: password),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Form')),
      body: BlocProvider(
        create: (context) => LoginBloc(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),

              // Logo
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 40),
                ),
              ),
              const SizedBox(height: 32),

              // Title
              Text(
                'Welcome Back',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 32),

              // BlocBuilder for the entire form
              // Перестраиваемся при изменении состояния
              BlocBuilder<LoginBloc, LoginState>(
                builder: (context, state) {
                  return Column(
                    children: [
                      // Показываем форму только в Initial и Error состояниях
                      if (state is LoginInitialState ||
                          state is LoginErrorState)
                        Column(
                          children: [
                            EmailTextField(onChanged: (value) => email = value),
                            const SizedBox(height: 16),
                            PasswordTextField(
                              onChanged: (value) => password = value,
                            ),
                            const SizedBox(height: 24),
                            SubmitButton(
                              onPressed: _handleLogin,
                              isLoading: false,
                            ),

                            // Ошибка валидации
                            if (state is LoginErrorState) ...[
                              const SizedBox(height: 16),
                              ErrorMessage(message: state.message),
                            ],
                          ],
                        ),

                      // Лоадер при загрузке
                      if (state is LoginLoadingState)
                        Column(
                          children: [
                            EmailTextField(onChanged: (value) => email = value),
                            const SizedBox(height: 16),
                            PasswordTextField(
                              onChanged: (value) => password = value,
                            ),
                            const SizedBox(height: 24),
                            SubmitButton(onPressed: () {}, isLoading: true),
                            const SizedBox(height: 16),
                            const Text('Logging in...'),
                          ],
                        ),

                      // Успешный вход
                      if (state is LoginSuccessState)
                        SuccessMessage(email: state.email),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

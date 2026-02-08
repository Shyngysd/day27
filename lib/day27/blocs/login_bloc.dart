// Login Bloc with Email/Password Validation
// BLoC для формы логина с валидацией и тремя состояниями:
// - LoadingState: форма отправляется
// - SuccessState: логин успешен
// - ErrorState: ошибка (неверные данные или сетевая ошибка)
// ФУНКЦИОНАЛЬНОСТЬ:
// - Валидация email (простая проверка @)
// - Валидация пароля (минимум 6 символов)
// - Имитация API запроса (2 секунды)
// - Возвращение в начальное состояние
///
library;


import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ============ EVENTS ============
abstract class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends LoginEvent {
  final String email;
  final String password;

  const LoginSubmitted({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class LoginResetEvent extends LoginEvent {
  const LoginResetEvent();
}

// ============ STATES ============
abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

class LoginInitialState extends LoginState {
  const LoginInitialState();
}

class LoginLoadingState extends LoginState {
  const LoginLoadingState();
}

class LoginSuccessState extends LoginState {
  final String email;

  const LoginSuccessState({required this.email});

  @override
  List<Object?> get props => [email];
}

class LoginErrorState extends LoginState {
  final String message;

  const LoginErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}

// ============ VALIDATION ============
class LoginValidator {
  static String? validateEmail(String email) {
    if (email.isEmpty) {
      return 'Email cannot be empty';
    }
    if (!email.contains('@')) {
      return 'Invalid email format';
    }
    return null;
  }

  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password cannot be empty';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}

// ============ BLOC ============
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(const LoginInitialState()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginResetEvent>(_onLoginReset);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    // Валидация
    final emailError = LoginValidator.validateEmail(event.email);
    final passwordError = LoginValidator.validatePassword(event.password);

    if (emailError != null) {
      emit(LoginErrorState(message: emailError));
      return;
    }

    if (passwordError != null) {
      emit(LoginErrorState(message: passwordError));
      return;
    }

    // Начинаем загрузку
    emit(const LoginLoadingState());

    try {
      // Имитация API запроса
      await Future.delayed(const Duration(seconds: 2));

      // Успех
      emit(LoginSuccessState(email: event.email));

      // Возвращаемся в начальное состояние через 2 секунды
      await Future.delayed(const Duration(seconds: 2));
      emit(const LoginInitialState());
    } catch (e) {
      emit(LoginErrorState(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onLoginReset(
    LoginResetEvent event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginInitialState());
  }
}

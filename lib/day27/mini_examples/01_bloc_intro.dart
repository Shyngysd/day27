// BLoC (Business Logic Component) - паттерн для управления состоянием
// Идея: события (events) -> обработка -> состояния (states)
// Это делает приложение предсказуемым и тестируемым
///
/// КОНСПЕКТ:
/// 1. BLoC получает события (Events) от UI
/// 2. Обрабатывает события в методах
/// 3. Генерирует новые состояния (States)
/// 4. UI слушает состояния и перестраивается
///
/// КОГДА ИСПОЛЬЗОВАТЬ:
/// - Сложная логика с множеством состояний
/// - Нужна история действий или отмена операций
/// - Большое приложение с разными сценариями
///
library;


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ============ EVENTS ============
abstract class SimpleBlocEvent {}

class IncrementEvent extends SimpleBlocEvent {}

class DecrementEvent extends SimpleBlocEvent {}

// ============ STATES ============
abstract class SimpleBlocState {}

class InitialState extends SimpleBlocState {
  final int counter;
  InitialState({this.counter = 0});
}

class CounterState extends SimpleBlocState {
  final int counter;
  CounterState({required this.counter});
}

// ============ BLOC ============
class SimpleBloc extends Bloc<SimpleBlocEvent, SimpleBlocState> {
  int _counter = 0;

  SimpleBloc() : super(InitialState()) {
    on<IncrementEvent>((event, emit) {
      _counter++;
      emit(CounterState(counter: _counter));
    });

    on<DecrementEvent>((event, emit) {
      _counter--;
      emit(CounterState(counter: _counter));
    });
  }
}

// ============ SCREEN ============
class BlocIntroScreen extends StatelessWidget {
  const BlocIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BLoC Intro Mini-Example')),
      body: BlocProvider(
        create: (context) => SimpleBloc(),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BlocBuilder<SimpleBloc, SimpleBlocState>(
                builder: (context, state) {
                  int counter = 0;
                  if (state is InitialState) {
                    counter = state.counter;
                  } else if (state is CounterState) {
                    counter = state.counter;
                  }
                  return Text(
                    'Counter: $counter',
                    style: Theme.of(context).textTheme.headlineLarge,
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () =>
                        context.read<SimpleBloc>().add(DecrementEvent()),
                    child: const Text('Decrease'),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<SimpleBloc>().add(IncrementEvent()),
                    child: const Text('Increase'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

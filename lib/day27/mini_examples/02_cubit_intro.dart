// Cubit - упрощённая версия BLoC без Events
// Вызываешь методы cubit'а напрямую: cubit.increment()
// Куда проще чем создавать События, но функциональность та же
/// КОНСПЕКТ:
/// 1. Cubit = State Management без Event Layer
/// 2. Вместо emit(Event) просто вызываешь методы куба
/// 3. Идеален для простой логики (счётчик, toggle, фильтры)
/// 4. Неправда, что куб хуже - просто для разных задач
///
/// КОГДА ИСПОЛЬЗОВАТЬ:
/// - Простая логика (счётчик, toggle, фильтр)
/// - Быстрая разработка прототипа
/// - Когда не нужна история событий
///
library;


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ============ CUBIT ============
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  // Методы куба - они прямо вызывают emit с новым состоянием
  void increment() => emit(state + 1);
  void decrement() => emit(state - 1);
  void reset() => emit(0);
}

// ============ SCREEN ============
class CubitIntroScreen extends StatelessWidget {
  const CubitIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cubit Intro Mini-Example')),
      body: BlocProvider(
        create: (context) => CounterCubit(),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // BlocBuilder слушает состояние Cubit'а
              BlocBuilder<CounterCubit, int>(
                builder: (context, counter) {
                  return Text(
                    'Counter: $counter',
                    style: Theme.of(context).textTheme.headlineLarge,
                  );
                },
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                children: [
                  ElevatedButton(
                    onPressed: () => context.read<CounterCubit>().decrement(),
                    child: const Text('Decrease'),
                  ),
                  ElevatedButton(
                    onPressed: () => context.read<CounterCubit>().increment(),
                    child: const Text('Increase'),
                  ),
                  ElevatedButton(
                    onPressed: () => context.read<CounterCubit>().reset(),
                    child: const Text('Reset'),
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

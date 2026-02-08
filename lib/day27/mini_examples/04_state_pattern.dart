
// Это универсальный паттерн для асинхронных операций
/// Вместо простого bool isLoading = true/false, используй специальные States:
/// - LoadingState: показываешь loader
/// - SuccessState: показываешь данные
/// - ErrorState: показываешь ошибку и кнопку повторить
///
library;


///
/// UI слушает эти состояния и показывает нужный виджет
/// Это делает код чистым и предсказуемым
///
/// КОГДА ИСПОЛЬЗОВАТЬ:
/// - Загрузка данных с API
/// - Любые асинхронные операции
/// - Когда нужно показать ошибку/лоадер
///
/// ТИПИЧНЫЕ ОШИБКИ:
/// 1. Смешивать состояния (loading + error одновременно)
/// 2. Забыть show retry button в ErrorState
/// 3. Не очищать старые данные при перезагрузке
///
///
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ============ STATES ============
abstract class DataState {}

class InitialState extends DataState {}

class LoadingState extends DataState {}

class SuccessState extends DataState {
  final String data;
  SuccessState(this.data);
}

class ErrorState extends DataState {
  final String message;
  ErrorState(this.message);
}

// ============ CUBIT ============
class DataCubit extends Cubit<DataState> {
  DataCubit() : super(InitialState());

  Future<void> fetchData() async {
    emit(LoadingState());
    await Future.delayed(const Duration(seconds: 2));

    // Симуляция случайной ошибки
    if (DateTime.now().millisecond % 2 == 0) {
      emit(SuccessState('Data loaded successfully!'));
    } else {
      emit(ErrorState('Failed to load data'));
    }
  }
}

// ============ SCREEN ============
class StatePatternScreen extends StatelessWidget {
  const StatePatternScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('State Pattern (Loading/Success/Error)'),
      ),
      body: BlocProvider(
        create: (context) => DataCubit(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: BlocBuilder<DataCubit, DataState>(
                  builder: (context, state) {
                    if (state is InitialState) {
                      return const Center(child: Text('Click button to load data'));
                    } else if (state is LoadingState) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is SuccessState) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle,
                              color: Colors.green, size: 48),
                          const SizedBox(height: 16),
                          Text(state.data, style: const TextStyle(fontSize: 18)),
                        ],
                      );
                    } else if (state is ErrorState) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 48),
                          const SizedBox(height: 16),
                          Text(state.message,
                              style: const TextStyle(fontSize: 18, color: Colors.red)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<DataCubit>().fetchData(),
                            child: const Text('Retry'),
                          ),
                        ],
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),

              // Кнопка для загрузки
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.read<DataCubit>().fetchData(),
                  child: const Text('Load Data'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

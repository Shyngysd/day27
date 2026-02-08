// Data Loading Screen with 3 States
// Демонстрирует:
// - Три состояния: Loading, Success, Error
// - Retry кнопка в Error состоянии
// - Красивый UI для каждого состояния
// - Имитация загрузки данных с API

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ===== STATES =====

abstract class DataLoadState {}

class DataInitialState extends DataLoadState {}

class DataLoadingState extends DataLoadState {}

class DataSuccessState extends DataLoadState {
  final List<String> items;
  DataSuccessState({required this.items});
}

class DataErrorState extends DataLoadState {
  final String message;
  DataErrorState({required this.message});
}

// ===== CUBIT =====

class DataLoadCubit extends Cubit<DataLoadState> {
  DataLoadCubit() : super(DataInitialState());

  Future<void> loadData() async {
    emit(DataLoadingState());
    await Future.delayed(const Duration(seconds: 2));

    // Случайная ошибка или успех
    if (DateTime.now().millisecond % 3 == 0) {
      emit(DataErrorState(message: 'Failed to load data'));
    } else {
      final items = List.generate(10, (index) => 'Item ${index + 1}');
      emit(DataSuccessState(items: items));
    }
  }
}

// ===== SMALL COMPONENTS =====

/// LoadingWidget - красивый лоадер
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading data...',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

/// SuccessWidget - список успешно загруженных данных
class SuccessWidget extends StatelessWidget {
  final List<String> items;

  const SuccessWidget({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(child: Text('${index + 1}')),
          title: Text(items[index]),
          subtitle: const Text('Sample data item'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        );
      },
    );
  }
}

/// ErrorWidget - красивое сообщение об ошибке с retry кнопкой
class ErrorWidget extends StatelessWidget {
  final String message;
  final Function() onRetry;

  const ErrorWidget({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

// ===== MAIN SCREEN =====

class DataLoadingScreen extends StatelessWidget {
  const DataLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Loading Screen')),
      body: BlocProvider(
        create: (context) => DataLoadCubit(),
        child: Column(
          children: [
            // Кнопка для запуска загрузки
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.read<DataLoadCubit>().loadData(),
                  child: const Text('Load Data'),
                ),
              ),
            ),

            // Main content based on state
            Expanded(
              child: BlocBuilder<DataLoadCubit, DataLoadState>(
                builder: (context, state) {
                  if (state is DataInitialState) {
                    return Center(
                      child: Text(
                        'Click "Load Data" button to start',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    );
                  } else if (state is DataLoadingState) {
                    return const LoadingWidget();
                  } else if (state is DataSuccessState) {
                    return SuccessWidget(items: state.items);
                  } else if (state is DataErrorState) {
                    return ErrorWidget(
                      message: state.message,
                      onRetry: () => context.read<DataLoadCubit>().loadData(),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

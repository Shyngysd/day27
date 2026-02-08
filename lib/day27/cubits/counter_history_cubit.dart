// Counter Cubit with Action History (Last 10 events)
// КОНСПЕКТ: Counter с историей
// Этот Cubit ведёт счётчик И сохраняет последние 10 действий
/// Идеален для демонстрации более сложного управления состоянием
/// Включает методы очистки состояния и истории
///
/// ФУНКЦИОНАЛЬНОСТЬ:
/// - increment() / decrement() / reset()
/// - Сохраняет последние 10 действий с timestamp
/// - clearHistory() - очищает историю (счётчик остаётся)
/// - resetAll() - очищает счётчик И историю
///
/// ТИПИЧНЫЕ ОШИБКИ:
/// 1. Не использовать List.sublist() для ограничения размера
/// 2. Забыть вызвать emit() после изменения состояния
/// 3. Мутировать состояние напрямую (создавай новый объект)
library;


import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CounterEvent extends Equatable {
  final String action;
  final DateTime timestamp;
  final int counterValue;

  const CounterEvent({
    required this.action,
    required this.timestamp,
    required this.counterValue,
  });

  @override
  List<Object?> get props => [action, timestamp, counterValue];
}

class CounterHistoryState extends Equatable {
  final int counter;
  final List<CounterEvent> history; // Последние 10 событий

  const CounterHistoryState({required this.counter, required this.history});

  @override
  List<Object?> get props => [counter, history];
}

class CounterHistoryCubit extends Cubit<CounterHistoryState> {
  static const int maxHistorySize = 10;

  CounterHistoryCubit()
    : super(const CounterHistoryState(counter: 0, history: []));

  void increment() {
    final newCounter = state.counter + 1;
    _updateWithHistory('Increment', newCounter);
  }

  void decrement() {
    final newCounter = state.counter - 1;
    _updateWithHistory('Decrement', newCounter);
  }

  void reset() {
    _updateWithHistory('Reset', 0);
  }

  void addValue(int value) {
    final newCounter = state.counter + value;
    _updateWithHistory('Add $value', newCounter);
  }

  void clearHistory() {
    // Очищаем историю, но счётчик остаётся
    emit(CounterHistoryState(counter: state.counter, history: []));
  }

  void resetAll() {
    // Очищаем всё: счётчик и историю
    emit(const CounterHistoryState(counter: 0, history: []));
  }

  void _updateWithHistory(String action, int newCounter) {
    // Создаём новое событие
    final event = CounterEvent(
      action: action,
      timestamp: DateTime.now(),
      counterValue: newCounter,
    );

    // Добавляем в историю (макс 10 последних)
    final updatedHistory = [event, ...state.history];
    if (updatedHistory.length > maxHistorySize) {
      updatedHistory.removeAt(updatedHistory.length - 1);
    }

    // Генерируем новое состояние
    emit(CounterHistoryState(counter: newCounter, history: updatedHistory));
  }
}

// MINI-EXAMPLE: BlocProvider, BlocBuilder, BlocListener
// 1. BlocProvider - предоставляет BLoC/Cubit UI дереву
// 2. BlocBuilder - перестраивает UI при изменении состояния
/// 3. BlocListener - выполняет побочные эффекты (навигация, snackbar)
/// 4. BlocSelector - слушает только конкретное поле состояния
///
/// КОНСПЕКТ:
/// BlocProvider:
/// - Создаёт и предоставляет BLoC/Cubit в context
/// - Автоматически закрывает (close) при dispose
/// - Может быть вложен в другой для доступа нескольким виджетам
///
/// BlocBuilder:
/// - Перестраивает ребёнка при изменении состояния
/// - Для UI, которая зависит от состояния
/// - Принимает buildWhen для условного перестроения
///
/// BlocListener:
/// - НЕ перестраивает UI (возвращает child как есть)
/// - Выполняет побочные эффекты (snackbar, navigation, sound)
/// - Часто используется с BlocBuilder
///
/// КОГДА ИСПОЛЬЗОВАТЬ:
/// BlocProvider:
/// - В корне дерева для глобального состояния
/// - В отдельных экранах для локального состояния
///
/// BlocBuilder:
/// - Для всего UI, что зависит от состояния
/// - Разделяй на маленькие BlocBuilder'ы для оптимизации
///
/// BlocListener:
/// - Показ сообщений об ошибках
/// - Навигация между экранами
/// - Воспроизведение звуков
///
library;


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ============ CUBIT ============
class TextCubit extends Cubit<String> {
  TextCubit() : super('Start');

  void updateText(String text) {
    if (text.isEmpty) {
      addError('Text cannot be empty!');
      return;
    }
    emit(text);
  }

  void reset() => emit('Start');
}

// ============ SCREEN ============
class ProviderBuilderListenerScreen extends StatelessWidget {
  const ProviderBuilderListenerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BlocProvider, BlocBuilder, BlocListener'),
      ),
      body: BlocProvider(
        create: (context) => TextCubit(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // BlocListener слушает ошибки и побочные эффекты
              BlocListener<TextCubit, String>(
                listener: (context, state) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('State changed: $state')),
                  );
                },
                child: const SizedBox(),
              ),

              // BlocBuilder перестраивает UI при изменении состояния
              BlocBuilder<TextCubit, String>(
                builder: (context, text) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Current text: $text',
                      style: const TextStyle(fontSize: 18),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // TextField без BlocBuilder - просто обновляет cubit
              TextField(
                onChanged: (value) {
                  context.read<TextCubit>().updateText(value);
                },
                decoration: InputDecoration(
                  hintText: 'Enter text',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => context.read<TextCubit>().reset(),
                      child: const Text('Reset'),
                    ),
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

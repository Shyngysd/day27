// Counter Screen with History
// - CounterHistoryCubit с отслеживанием последних 10 действий
// - BlocBuilder для отображения счётчика
/// - Отдельный BlocBuilder для списка истории (оптимизация)
/// - Кнопки для всех действий (increment, decrement, reset)
/// - Кнопку очистки истории и полного сброса
library;


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/counter_history_cubit.dart';

class CounterHistoryScreen extends StatelessWidget {
  const CounterHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Counter with History'),
        actions: [
          // Кнопка в AppBar для полного сброса
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text('Clear History'),
                onTap: () => context.read<CounterHistoryCubit>().clearHistory(),
              ),
              PopupMenuItem(
                child: const Text('Reset All'),
                onTap: () => context.read<CounterHistoryCubit>().resetAll(),
              ),
            ],
          ),
        ],
      ),
      body: BlocProvider(
        create: (context) => CounterHistoryCubit(),
        child: Column(
          children: [
            // ===== COUNTER DISPLAY =====
            Padding(
              padding: const EdgeInsets.all(16),
              child: BlocBuilder<CounterHistoryCubit, CounterHistoryState>(
                // Перестраиваем только при изменении счётчика, не истории
                buildWhen: (previous, current) =>
                    previous.counter != current.counter,
                builder: (context, state) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Counter',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${state.counter}',
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ===== CONTROL BUTTONS =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          context.read<CounterHistoryCubit>().decrement(),
                      child: const Text('Decrement'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          context.read<CounterHistoryCubit>().increment(),
                      child: const Text('Increment'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          context.read<CounterHistoryCubit>().reset(),
                      child: const Text('Reset'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== HISTORY TITLE =====
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Last 10 Actions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ===== HISTORY LIST =====
            Expanded(
              child: BlocBuilder<CounterHistoryCubit, CounterHistoryState>(
                // Перестраиваем только при изменении истории
                buildWhen: (previous, current) =>
                    previous.history != current.history,
                builder: (context, state) {
                  if (state.history.isEmpty) {
                    return const Center(child: Text('No actions yet'));
                  }

                  return ListView.builder(
                    itemCount: state.history.length,
                    itemBuilder: (context, index) {
                      final event = state.history[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(event.action),
                        subtitle: Text(
                          '${event.timestamp.hour}:${event.timestamp.minute}:${event.timestamp.second}',
                        ),
                        trailing: Text(
                          '→ ${event.counterValue}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'day27/mini_examples/01_bloc_intro.dart';
import 'day27/mini_examples/02_cubit_intro.dart';
import 'day27/mini_examples/03_bloc_provider_builder_listener.dart';
import 'day27/mini_examples/04_state_pattern.dart';
import 'day27/screens/counter_history_screen.dart';
import 'day27/screens/login_screen.dart';
import 'day27/screens/data_loading_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Day 27: BLoC & Cubit',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainMenuScreen(),
    );
  }
}

// ============ MENU CARD WIDGET ============
class MenuCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onTap;

  const MenuCard({
    super.key,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// ============ MAIN MENU ============
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 27: BLoC & Cubit'), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // MINI-EXAMPLES SECTION
          const Padding(
            padding: EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              'Mini-Examples',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          MenuCard(
            title: '1. BLoC Introduction',
            description: 'Events → States pattern',
            onTap: () => _navigate(context, const BlocIntroScreen()),
          ),
          MenuCard(
            title: '2. Cubit Introduction',
            description: 'Simplified state management',
            onTap: () => _navigate(context, const CubitIntroScreen()),
          ),
          MenuCard(
            title: '3. Provider/Builder/Listener',
            description: 'Main widgets for BLoC',
            onTap: () =>
                _navigate(context, const ProviderBuilderListenerScreen()),
          ),
          MenuCard(
            title: '4. State Pattern',
            description: 'Loading / Success / Error',
            onTap: () => _navigate(context, const StatePatternScreen()),
          ),

          // MAIN IMPLEMENTATIONS SECTION
          const Padding(
            padding: EdgeInsets.only(top: 24, bottom: 8),
            child: Text(
              'Main Implementations',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          MenuCard(
            title: 'Counter with History',
            description: 'Cubit: counter + last 10 events',
            onTap: () => _navigate(context, const CounterHistoryScreen()),
          ),
          MenuCard(
            title: 'Login Form',
            description: 'BLoC: validation + loading/success/error',
            onTap: () => _navigate(context, const LoginScreen()),
          ),
          MenuCard(
            title: 'Data Loading Screen',
            description: 'Three states + retry button',
            onTap: () => _navigate(context, const DataLoadingScreen()),
          ),

          // NOTES SECTION
          const Padding(
            padding: EdgeInsets.only(top: 24, bottom: 8),
            child: Text(
              'Notes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.note),
              title: const Text('Comprehensive Notes'),
              subtitle: const Text('BLoC & Cubit concepts, best practices'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _showNotes(context),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _showNotes(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Notes'),
        content: SingleChildScrollView(
          child: Text(_getNotes(), style: const TextStyle(fontSize: 12)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _getNotes() => '''DAY 27: BLoC & Cubit - POPULAR FLUTTER PACKAGES

TOPIC 1: BLoC Pattern
═══════════════════════════════════════════════════════════════════════════
DEFINITION: BLoC (Business Logic Component) - separates business logic from 
UI through Event → Process → State → UI flow. Makes apps predictable & testable.

WHEN TO USE: Complex logic, multiple screens, need action history, testing.

MISTAKES: Overusing for simple logic, forgetting close(), mutating state.


TOPIC 2: Cubit Pattern  
═══════════════════════════════════════════════════════════════════════════
DEFINITION: Simplified BLoC without Event layer. Call methods directly. 
Lighter & easier for simple cases.

WHEN TO USE: Simple logic, quick prototyping, local screen state.

MISTAKES: Using for complex logic, not closing, too many states in one.


TOPIC 3: BlocProvider, BlocBuilder, BlocListener
═══════════════════════════════════════════════════════════════════════════
BlocProvider: Provides BLoC/Cubit to tree, auto-closes
BlocBuilder: Rebuilds UI when state changes, use buildWhen to optimize
BlocListener: Side effects WITHOUT rebuilding (snackbar, navigation)

MISTAKES: Huge BlocBuilder, effects in Builder, forgetting conditions.


TOPIC 4: State Pattern (Loading/Success/Error)
═══════════════════════════════════════════════════════════════════════════
CONCEPT: Use LoadingState, SuccessState<T>, ErrorState instead of bools.

WHEN: API fetching, data saving, any async operations.

MISTAKES: Mixing states, missing Retry button, not clearing old data.


SELF-CHECK
═══════════════════════════════════════════════════════════════════════════
Q1: BLoC vs Cubit? 
A1: BLoC has Events, Cubit calls methods. BLoC for complex, Cubit for simple.

Q2: BlocListener vs BlocBuilder?
A2: Listener for side effects (no rebuild), Builder to rebuild UI.

Q3: Why not mutate state?
A3: Flutter tracks object replacement, not internal changes.

Q4: Three states in pattern?
A4: LoadingState, SuccessState (with data), ErrorState (with message).

Q5: BlocProvider vs plain BLoC()?
A5: BlocProvider auto-manages lifecycle, prevents memory leaks.


BEST PRACTICES
═══════════════════════════════════════════════════════════════════════════
✓ Use Equatable for state equality
✓ Optimize with buildWhen/listenWhen
✓ Handle errors with try-catch
✓ Use proper folder structure by domain
✓ Always use BlocProvider (auto-closes)
  ''';
}

// =============================================================================
// redux_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 — Redux (package:redux + flutter_redux) — UI Layer
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import '../../shared/repositories/post_repository.dart';
import 'counter_actions.dart';
import 'redux_state.dart';

// ---------------------------------------------------------------------------
// CounterViewModel  (maps Store → widget data)
// ---------------------------------------------------------------------------

/// A simple ViewModel that extracts only what [ReduxPage] needs from [AppState].
class CounterViewModel {
  final int count;
  final String lastAction;
  final List<int> history;
  final int currentIndex;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final ValueChanged<int> onScrub;

  const CounterViewModel({
    required this.count,
    required this.lastAction,
    required this.history,
    required this.currentIndex,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
    required this.onUndo,
    required this.onRedo,
    required this.onScrub,
  });

  /// Factory that builds the ViewModel from the Redux [Store].
  factory CounterViewModel.fromStore(Store<AppState> store) {
    return CounterViewModel(
      count: store.state.count,
      lastAction: store.state.lastAction,
      history: store.state.history,
      currentIndex: store.state.currentIndex,
      onIncrement: () => store.dispatch(const IncrementAction()),
      onDecrement: () => store.dispatch(const DecrementAction()),
      onReset: () => store.dispatch(const ResetAction()),
      onUndo: () => store.dispatch(const UndoAction()),
      onRedo: () => store.dispatch(const RedoAction()),
      onScrub: (index) => store.dispatch(ScrubAction(index)),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CounterViewModel &&
      other.count == count &&
      other.lastAction == lastAction &&
      other.currentIndex == currentIndex &&
      listEquals(other.history, history);

  @override
  int get hashCode => Object.hash(
        count,
        lastAction,
        currentIndex,
        Object.hashAll(history),
      );
}

// ---------------------------------------------------------------------------
// ReduxPage
// ---------------------------------------------------------------------------

/// Demonstrates Redux unidirectional data flow via [StoreConnector].
class ReduxPage extends StatelessWidget {
  const ReduxPage({super.key});

  static Future<void> _loadState(Store<AppState> store) async {
    final val = await PostRepository.instance.loadCounter('redux');
    store.dispatch(LoadHydratedAction(val));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Redux')),
      drawer: const NavDrawer(currentRoute: '/redux'),
      body: StoreConnector<AppState, CounterViewModel>(
        converter: CounterViewModel.fromStore,
        distinct: true,
        onInit: (store) => _loadState(store),
        builder: (context, vm) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _ReduxInfoBanner(),
                      RebuildVisualizer(
                        label: 'Redux Card',
                        child: TechniqueCard(
                          count: vm.count,
                          gradientStart: AppColors.reduxStart,
                          gradientEnd: AppColors.reduxEnd,
                          techniqueName: 'Redux',
                          description:
                              'Strictly unidirectional: dispatch(Action) →\n'
                              'Reducer → new State → StoreConnector rebuilds.',
                          onIncrement: vm.onIncrement,
                          onDecrement: vm.onDecrement,
                          onReset: vm.onReset,
                        ),
                      ),

                      // Second StoreConnector for a different slice of state
                      _LastActionConnector(),

                      const _ReduxCodePanel(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              TimeTravelConsole(
                history: vm.history,
                currentIndex: vm.currentIndex,
                canUndo: vm.currentIndex > 0,
                canRedo: vm.currentIndex < vm.history.length - 1,
                onUndo: vm.onUndo,
                onRedo: vm.onRedo,
                onIndexChanged: vm.onScrub,
                gradientStart: AppColors.reduxStart,
                gradientEnd: AppColors.reduxEnd,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _LastActionConnector (private)
// ---------------------------------------------------------------------------

class _LastActionConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, String>(
      converter: (store) => store.state.lastAction,
      distinct: true,
      builder: (context, lastAction) {
        return RebuildVisualizer(
          label: 'Redux Sibling',
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.reduxStart.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AppColors.reduxStart.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.history_rounded, color: AppColors.reduxStart, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Redux Time-Travel Ready',
                        style: TextStyle(
                            color: AppColors.reduxStart,
                            fontWeight: FontWeight.w700,
                            fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Last action result: "$lastAction"\n'
                        'Every state change is a pure reducer call — '
                        'perfect for time-travel debugging & replay.',
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _ReduxInfoBanner (private)
// ---------------------------------------------------------------------------

class _ReduxInfoBanner extends StatelessWidget {
  const _ReduxInfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.reduxStart.withOpacity(0.15),
            AppColors.reduxEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.reduxStart.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient:
                  techniqueGradient(AppColors.reduxStart, AppColors.reduxEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.loop_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Redux', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Predictable unidirectional flow. '
                  'Single Store holds all state. '
                  'Pure reducer functions guarantee reproducibility. '
                  'Enables time-travel debugging and action replay.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ReduxCodePanel (private)
// ---------------------------------------------------------------------------

class _ReduxCodePanel extends StatelessWidget {
  const _ReduxCodePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0C12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            ...['#FF5F57', '#FFBD2E', '#28C840'].map(
              (hex) => Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: Color(int.parse('0xFF${hex.substring(1)}')),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('Example Code',
                style: Theme.of(context).textTheme.labelSmall),
          ]),
          const SizedBox(height: 16),
          const Text(
            '''// 1. Define actions (plain Dart objects)
class IncrementAction { const IncrementAction(); }

// 2. Write a pure reducer
AppState reducer(AppState state, dynamic action) {
  if (action is IncrementAction) {
    return state.copyWith(count: state.count + 1);
  }
  return state; // pass-through for unknown actions
}

// 3. Create Store (once in main.dart)
final store = Store<AppState>(
  reducer, initialState: const AppState(),
);

// 4. Provide at root
StoreProvider<AppState>(store: store, child: MyApp())

// 5. Connect UI to Store
StoreConnector<AppState, int>(
  converter: (store) => store.state.count,
  distinct: true,
  builder: (ctx, count) => Text('\$count'),
)

// 6. Dispatch actions from UI
store.dispatch(const IncrementAction())''',
            style: TextStyle(
              fontFamily: 'monospace',
              color: Color(0xFF89DDFF),
              fontSize: 12,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

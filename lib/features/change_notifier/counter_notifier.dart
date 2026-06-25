// =============================================================================
// counter_notifier.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 3 — ChangeNotifier
//
// [ChangeNotifier] is Flutter's built-in reactive object. It maintains a list
// of listener callbacks and calls notifyListeners() when state changes.
//
// Responsibilities of this class (Single Responsibility Principle):
//   • Store the counter state.
//   • Expose methods to mutate the state.
//   • Notify listeners after every mutation.
//
// This class intentionally knows NOTHING about Flutter widgets or UI.
// That separation makes it:
//   • Easy to unit-test without a widget tree.
//   • Reusable across different UI implementations.
//   • Clean and maintainable.
//
// Usage in UI:
//   ListenableBuilder(
//     listenable: myNotifier,
//     builder: (context, _) => Text('${myNotifier.counter.count}'),
//   )
// =============================================================================

import 'package:flutter/foundation.dart'; // ChangeNotifier lives here
import '../../shared/models/counter_model.dart';

/// Reactive state holder for the counter.
///
/// Extends [ChangeNotifier] to gain the ability to call [notifyListeners]
/// which triggers rebuilds in any widget listening via [ListenableBuilder].
///
/// **Lifecycle**: Create once, dispose when done (in widget's dispose()).
class CounterNotifier extends ChangeNotifier {
  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------

  /// Internal mutable state. Private — only exposed via the getter below.
  CounterModel _counter = const CounterModel(label: 'ChangeNotifier counter');

  // --------------------------------------------------------------------------
  // Public Getter
  // --------------------------------------------------------------------------

  /// Read-only access to the current [CounterModel].
  ///
  /// Consumers should NOT store a reference to this — always read fresh from
  /// the notifier inside the builder function.
  CounterModel get counter => _counter;

  // --------------------------------------------------------------------------
  // Mutation Methods — each calls notifyListeners() to trigger UI rebuilds
  // --------------------------------------------------------------------------

  /// Increments the counter by [step] (default 1) and notifies listeners.
  void increment({int step = 1}) {
    _counter = _counter.increment(step: step);
    notifyListeners(); // ← This triggers all registered ListenableBuilders
  }

  /// Decrements the counter by [step] (default 1) and notifies listeners.
  void decrement({int step = 1}) {
    _counter = _counter.decrement(step: step);
    notifyListeners();
  }

  /// Resets the counter to zero and notifies listeners.
  void reset() {
    // Skip notification if already at zero — avoids unnecessary rebuilds.
    if (_counter.isZero) return;
    _counter = _counter.reset();
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // Dispose
  // --------------------------------------------------------------------------

  /// Called automatically when the owning widget is removed from the tree.
  ///
  /// Always call super.dispose() so [ChangeNotifier] can clean up its
  /// internal listener list and prevent memory leaks.
  @override
  void dispose() {
    // If the notifier held streams, timers, or other resources, release them
    // here BEFORE calling super.dispose().
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // Debug
  // --------------------------------------------------------------------------

  @override
  String toString() => 'CounterNotifier($_counter)';
}

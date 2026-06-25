// =============================================================================
// counter_provider.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 5 — Provider (package:provider)
//
// Provider is a wrapper around InheritedWidget that makes it much easier to
// use and test. It supports multiple types of providers:
//
//   • ChangeNotifierProvider — for ChangeNotifier models (most common)
//   • Provider              — for read-only values
//   • FutureProvider        — for async/Future values
//   • StreamProvider        — for Stream values
//   • ProxyProvider         — for values that depend on other providers
//
// How ChangeNotifierProvider works:
//   1. Wrap your widget tree with ChangeNotifierProvider<T>(create: ...).
//   2. In any descendant call context.watch<T>() to rebuild on changes,
//      or context.read<T>() to call methods without subscribing.
//   3. Provider handles InheritedWidget setup and disposal automatically.
//
// Why use Provider over raw InheritedWidget?
//   • Automatic disposal of the ChangeNotifier.
//   • Shorter, readable syntax: context.watch<T>() vs. of(context).
//   • Supports consumer selector for more granular rebuilds.
// =============================================================================

import 'package:flutter/foundation.dart';
import '../../shared/models/counter_model.dart';

// ---------------------------------------------------------------------------
// CounterProvider  (ChangeNotifier — the state model)
// ---------------------------------------------------------------------------

/// Reactive state model for the Provider technique.
///
/// Extends [ChangeNotifier] so that [ChangeNotifierProvider] can:
///   • Inject it into the widget tree.
///   • Automatically dispose it when the widget is removed.
///   • Notify all listening widgets via [notifyListeners].
class CounterProvider extends ChangeNotifier {
  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------

  /// Internal immutable counter snapshot. Always replaced, never mutated in-place.
  CounterModel _counter = const CounterModel(label: 'Provider counter');

  // --------------------------------------------------------------------------
  // Public Getter
  // --------------------------------------------------------------------------

  /// The current counter state. Read-only from outside this class.
  CounterModel get counter => _counter;

  // --------------------------------------------------------------------------
  // Mutations — each updates state and notifies the Provider widget tree
  // --------------------------------------------------------------------------

  /// Increments the counter by [step] and triggers a rebuild in listening widgets.
  void increment({int step = 1}) {
    _counter = _counter.increment(step: step);
    notifyListeners();
  }

  /// Decrements the counter by [step] and triggers a rebuild in listening widgets.
  void decrement({int step = 1}) {
    _counter = _counter.decrement(step: step);
    notifyListeners();
  }

  /// Resets the counter to zero. Skips notification if already at zero.
  void reset() {
    if (_counter.isZero) return; // Optimization: avoid unnecessary rebuild
    _counter = _counter.reset();
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // Debug
  // --------------------------------------------------------------------------

  @override
  String toString() => 'CounterProvider($_counter)';
}

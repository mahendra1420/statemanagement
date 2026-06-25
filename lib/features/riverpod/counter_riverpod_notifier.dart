// =============================================================================
// counter_riverpod_notifier.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 7 — Riverpod (package:flutter_riverpod)
//
// Riverpod is a complete rewrite of Provider by the same author.
// Key improvements over Provider:
//   • Compile-safe — no runtime ProviderNotFoundException.
//   • No BuildContext needed to read providers (use ref.read/watch anywhere).
//   • Providers are global and can be read outside the widget tree.
//   • Built-in support for async state (AsyncValue<T>), caching, and override.
//
// Riverpod 3.x uses the Notifier / AsyncNotifier API:
//
//   StateNotifierProvider (legacy) → NotifierProvider (Riverpod 2+)
//
// Provider types:
//   • Provider<T>               — read-only value
//   • StateProvider<T>          — simple mutable value (no logic class)
//   • NotifierProvider<N,S>     — like ChangeNotifier but more powerful
//   • AsyncNotifierProvider     — for async state
//   • FutureProvider             — reads a Future
//   • StreamProvider             — reads a Stream
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/counter_model.dart';

// ---------------------------------------------------------------------------
// CounterNotifierRiverpod  (Notifier subclass — the state logic)
// ---------------------------------------------------------------------------

/// The Riverpod [Notifier] that owns and mutates the counter state.
///
/// [Notifier<S>] is Riverpod's equivalent of ChangeNotifier. It:
///   • Holds the current state in [state].
///   • Updates state by assigning to [state] (automatically notifies).
///   • Has access to other providers via [ref].
class CounterNotifierRiverpod extends Notifier<CounterModel> {
  // --------------------------------------------------------------------------
  // build() — required: returns the initial state
  // --------------------------------------------------------------------------

  /// Called once to initialise the state when the provider is first read.
  ///
  /// In a real app, you could do async work here or read other providers:
  ///   ```dart
  ///   final settings = ref.watch(settingsProvider);
  ///   return CounterModel(count: settings.defaultCount);
  ///   ```
  @override
  CounterModel build() {
    // Returning const is fine — state is always replaced, never mutated.
    return const CounterModel(label: 'Riverpod counter');
  }

  // --------------------------------------------------------------------------
  // Mutations — assign to [state] to trigger UI rebuilds
  // --------------------------------------------------------------------------

  /// Increments the counter.
  ///
  /// Assigning to [state] is all Riverpod needs — no notifyListeners() required.
  void increment({int step = 1}) {
    state = state.increment(step: step);
  }

  /// Decrements the counter.
  void decrement({int step = 1}) {
    state = state.decrement(step: step);
  }

  /// Resets the counter to zero.
  void reset() {
    if (state.isZero) return; // Avoid emitting unchanged state
    state = state.reset();
  }
}

// ---------------------------------------------------------------------------
// counterProvider — the global provider definition
// ---------------------------------------------------------------------------

/// The [NotifierProvider] that exposes [CounterNotifierRiverpod].
///
/// This is a global constant — it is NOT the state itself.
/// Think of it as a "key" that Riverpod uses to locate the notifier
/// inside the [ProviderScope].
///
/// Usage in widgets:
///   ```dart
///   // Read state (rebuilds on change):
///   final counter = ref.watch(counterRiverpodProvider);
///
///   // Call methods (no rebuild):
///   ref.read(counterRiverpodProvider.notifier).increment();
///   ```
final counterRiverpodProvider =
    NotifierProvider<CounterNotifierRiverpod, CounterModel>(
  CounterNotifierRiverpod.new,
);

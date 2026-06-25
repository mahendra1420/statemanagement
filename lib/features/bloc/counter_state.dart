// =============================================================================
// counter_state.dart
// -----------------------------------------------------------------------------
// BLoC STATE — Technique 6: BLoC (Business Logic Component)
//
// In BLoC, the BLoC emits STATES. The UI listens to the state stream and
// rebuilds when a new state is emitted.
//
// Best practices for state:
//   • Keep state immutable (use copyWith).
//   • Use sealed classes when state can have fundamentally different shapes
//     (e.g., Loading, Loaded, Error). For simple state, a single class is fine.
//   • Always implement == and hashCode (or use Equatable package).
// =============================================================================

part of 'counter_bloc.dart';

// ---------------------------------------------------------------------------
// CounterState
// ---------------------------------------------------------------------------

/// Represents the entire state of the counter feature.
///
/// This is an IMMUTABLE value class — the BLoC always emits a NEW state
/// instance rather than mutating the existing one.
///
/// For simple state like a counter, a single class with copyWith is enough.
/// For complex features (loading/error states), consider using sealed classes.
final class CounterState {
  // --------------------------------------------------------------------------
  // Fields — all final for immutability
  // --------------------------------------------------------------------------

  /// The current counter value.
  final int count;

  /// Human-readable label (could carry metadata about last action).
  final String lastAction;

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------

  const CounterState({
    this.count = 0,
    this.lastAction = 'Initial',
  });

  // --------------------------------------------------------------------------
  // copyWith — the immutable update pattern
  // --------------------------------------------------------------------------

  /// Returns a new [CounterState] with the specified fields overridden.
  CounterState copyWith({int? count, String? lastAction}) {
    return CounterState(
      count: count ?? this.count,
      lastAction: lastAction ?? this.lastAction,
    );
  }

  // --------------------------------------------------------------------------
  // Equality — required for BlocBuilder to detect actual changes
  // --------------------------------------------------------------------------

  /// BlocBuilder only rebuilds when the new state != old state.
  /// Without == override, every emitted state would trigger a rebuild
  /// (even identical ones), wasting performance.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CounterState &&
        other.count == count &&
        other.lastAction == lastAction;
  }

  @override
  int get hashCode => Object.hash(count, lastAction);

  @override
  String toString() => 'CounterState(count: $count, lastAction: $lastAction)';
}

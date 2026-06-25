// =============================================================================
// counter_model.dart
// -----------------------------------------------------------------------------
// A simple, immutable data model that represents the counter value.
// Using immutable models and copyWith() is a clean-code best practice:
// it makes state changes explicit and avoids accidental mutation.
// =============================================================================

/// Represents the application counter state as a value object.
///
/// Immutable by design — all fields are [final]. To change the counter,
/// call [increment], [decrement], or [reset], each of which returns a new
/// [CounterModel] instance (copyWith pattern).
class CounterModel {
  // --------------------------------------------------------------------------
  // Fields
  // --------------------------------------------------------------------------

  /// The current count value.
  final int count;

  /// Optional label describing what is being counted.
  final String label;

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------

  /// Creates a [CounterModel] with the given [count] and optional [label].
  ///
  /// Defaults to `count = 0` and an empty label.
  const CounterModel({
    this.count = 0,
    this.label = '',
  });

  // --------------------------------------------------------------------------
  // Derived Properties
  // --------------------------------------------------------------------------

  /// `true` when the counter is at its default zero state.
  bool get isZero => count == 0;

  /// `true` when the counter is at a positive value.
  bool get isPositive => count > 0;

  /// `true` when the counter is at a negative value.
  bool get isNegative => count < 0;

  // --------------------------------------------------------------------------
  // State Transition Methods (return new instances — immutable pattern)
  // --------------------------------------------------------------------------

  /// Returns a new [CounterModel] with [count] increased by [step].
  CounterModel increment({int step = 1}) =>
      copyWith(count: count + step);

  /// Returns a new [CounterModel] with [count] decreased by [step].
  CounterModel decrement({int step = 1}) =>
      copyWith(count: count - step);

  /// Returns a new [CounterModel] with [count] reset to zero.
  CounterModel reset() => copyWith(count: 0);

  // --------------------------------------------------------------------------
  // copyWith — the standard Flutter pattern for "cloning with changes"
  // --------------------------------------------------------------------------

  /// Creates a copy of this model with optionally overridden fields.
  ///
  /// ```dart
  /// final updated = model.copyWith(count: 5, label: 'Items');
  /// ```
  CounterModel copyWith({int? count, String? label}) {
    return CounterModel(
      count: count ?? this.count,
      label: label ?? this.label,
    );
  }

  // --------------------------------------------------------------------------
  // Equality & Debug
  // --------------------------------------------------------------------------

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CounterModel &&
        other.count == count &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(count, label);

  @override
  String toString() => 'CounterModel(count: $count, label: "$label")';
}

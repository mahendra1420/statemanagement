// =============================================================================
// counter_event.dart
// -----------------------------------------------------------------------------
// BLoC EVENTS — Technique 6: BLoC (Business Logic Component)
//
// In BLoC, UI dispatches EVENTS into the BLoC. Events represent user
// intentions or system triggers. They are plain data classes — no logic here.
//
// Best practices for events:
//   • Use sealed classes (Dart 3+) so the BLoC exhaustively handles all cases.
//   • Name events as past-tense actions: "CounterIncremented", not "Increment".
//   • Keep events immutable (final fields + const constructors).
//   • Events may carry data (e.g., a step amount).
// =============================================================================

part of 'counter_bloc.dart';

// ---------------------------------------------------------------------------
// CounterEvent  (sealed — all variants listed below)
// ---------------------------------------------------------------------------

/// Base sealed class for all counter-related events.
///
/// Using `sealed` (Dart 3) means the switch/when in the BLoC is
/// exhaustive — if you add a new event subtype, the compiler forces you
/// to handle it. This prevents runtime errors from forgotten cases.
sealed class CounterEvent {
  const CounterEvent();
}

// ---------------------------------------------------------------------------
// Event subtypes
// ---------------------------------------------------------------------------

/// Fired when the user taps the "+" button.
///
/// Carries an optional [step] so we can increment by custom amounts later.
final class CounterIncremented extends CounterEvent {
  /// How much to add. Defaults to 1.
  final int step;
  const CounterIncremented({this.step = 1});
}

/// Fired when the user taps the "−" button.
final class CounterDecremented extends CounterEvent {
  /// How much to subtract. Defaults to 1.
  final int step;
  const CounterDecremented({this.step = 1});
}

/// Fired when the user taps "Reset".
final class CounterReset extends CounterEvent {
  const CounterReset();
}

// =============================================================================
// counter_event.dart
// -----------------------------------------------------------------------------
// BLoC EVENTS — Technique 6: BLoC (Business Logic Component)
// =============================================================================

part of 'counter_bloc.dart';

/// Base sealed class for all counter-related events.
sealed class CounterEvent {
  const CounterEvent();
}

/// Fired when the user taps the "+" button.
final class CounterIncremented extends CounterEvent {
  final int step;
  const CounterIncremented({this.step = 1});
}

/// Fired when the user taps the "−" button.
final class CounterDecremented extends CounterEvent {
  final int step;
  const CounterDecremented({this.step = 1});
}

/// Fired when the user taps "Reset".
final class CounterReset extends CounterEvent {
  const CounterReset();
}

/// Fired to restore saved state.
final class CounterLoadHydrated extends CounterEvent {
  const CounterLoadHydrated();
}

/// Fired to undo.
final class CounterUndo extends CounterEvent {
  const CounterUndo();
}

/// Fired to redo.
final class CounterRedo extends CounterEvent {
  const CounterRedo();
}

/// Fired to scrub history to a specific step.
final class CounterScrub extends CounterEvent {
  final int index;
  const CounterScrub(this.index);
}

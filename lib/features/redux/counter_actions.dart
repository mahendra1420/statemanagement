// =============================================================================
// counter_actions.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 — Redux (package:redux + flutter_redux)
//
// In Redux, actions are plain Dart objects that describe WHAT happened.
// They carry intent and optional payload, but zero logic.
//
// Redux rules:
//   1. Single source of truth — one Store for the whole app.
//   2. State is read-only    — only actions can trigger changes.
//   3. Changes are pure      — reducers are pure functions: (state, action) → state.
//
// Actions are simple: no methods, no logic, just data.
// =============================================================================

// ---------------------------------------------------------------------------
// Counter Actions
// ---------------------------------------------------------------------------

/// Dispatched when the user taps the "+" button.
class IncrementAction {
  /// Amount to increment by.
  final int step;
  const IncrementAction({this.step = 1});
}

/// Dispatched when the user taps the "−" button.
class DecrementAction {
  /// Amount to decrement by.
  final int step;
  const DecrementAction({this.step = 1});
}

/// Dispatched when the user taps "Reset".
class ResetAction {
  const ResetAction();
}

// =============================================================================
// counter_actions.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 — Redux (package:redux + flutter_redux)
// =============================================================================

/// Dispatched when the user taps the "+" button.
class IncrementAction {
  final int step;
  const IncrementAction({this.step = 1});
}

/// Dispatched when the user taps the "−" button.
class DecrementAction {
  final int step;
  const DecrementAction({this.step = 1});
}

/// Dispatched when the user taps "Reset".
class ResetAction {
  const ResetAction();
}

/// Dispatched when the hydrated counter value is loaded.
class LoadHydratedAction {
  final int count;
  const LoadHydratedAction(this.count);
}

/// Dispatched to trigger undo.
class UndoAction {
  const UndoAction();
}

/// Dispatched to trigger redo.
class RedoAction {
  const RedoAction();
}

/// Dispatched to scrub history index.
class ScrubAction {
  final int index;
  const ScrubAction(this.index);
}

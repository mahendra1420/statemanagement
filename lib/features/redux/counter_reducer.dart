// =============================================================================
// counter_reducer.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 — Redux — Reducer (pure function)
//
// A REDUCER is a PURE FUNCTION that takes the current state and an action,
// and returns the NEXT state. It must be:
//
//   Pure:       Same inputs always produce same output.
//   No side effects: No HTTP calls, no logging, no mutations.
//   Immutable:  Always return a new state object; never mutate the old one.
//
// Signature: (AppState, dynamic) → AppState
//
// In larger apps, you split reducers by feature (combineReducers):
//   final rootReducer = combineReducers<AppState>([
//     TypedReducer<AppState, IncrementAction>(counterReducer),
//     TypedReducer<AppState, DecrementAction>(counterReducer),
//   ]);
// =============================================================================

import 'counter_actions.dart';
import 'redux_state.dart';

// ---------------------------------------------------------------------------
// counterReducer  (pure function)
// ---------------------------------------------------------------------------

/// The top-level reducer for the counter feature.
///
/// Receives every dispatched action. Uses pattern matching on action type
/// to determine the next state. All unhandled actions return [state] unchanged.
///
/// IMPORTANT: Never mutate [state] — always return a new [AppState].
AppState counterReducer(AppState state, dynamic action) {
  // Pattern match on action type using if-else chains (idiomatic Dart Redux).
  // In larger apps, use TypedReducer from redux package for type safety.
  if (action is IncrementAction) {
    return state.copyWith(
      count: state.count + action.step,
      lastAction: 'Incremented by ${action.step}',
    );
  }

  if (action is DecrementAction) {
    return state.copyWith(
      count: state.count - action.step,
      lastAction: 'Decremented by ${action.step}',
    );
  }

  if (action is ResetAction) {
    // Guard: return same state object if already at zero — avoids rebuild
    if (state.count == 0) return state;
    return state.copyWith(count: 0, lastAction: 'Reset');
  }

  // All unhandled actions pass through unchanged — required in Redux.
  return state;
}

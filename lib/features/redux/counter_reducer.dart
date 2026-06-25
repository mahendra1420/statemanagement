// =============================================================================
// counter_reducer.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 — Redux — Reducer (pure function)
// =============================================================================

import 'counter_actions.dart';
import 'redux_state.dart';

/// The top-level reducer for the counter feature.
AppState counterReducer(AppState state, dynamic action) {
  if (action is LoadHydratedAction) {
    return state.copyWith(
      count: action.count,
      lastAction: 'Hydrated',
      history: [action.count],
      currentIndex: 0,
    );
  }

  if (action is IncrementAction) {
    final nextVal = state.count + action.step;
    final historyList = List<int>.from(state.history.sublist(0, state.currentIndex + 1));
    historyList.add(nextVal);
    if (historyList.length > 20) {
      historyList.removeAt(0);
    }
    return state.copyWith(
      count: nextVal,
      lastAction: 'Incremented by ${action.step}',
      history: historyList,
      currentIndex: historyList.length - 1,
    );
  }

  if (action is DecrementAction) {
    final nextVal = state.count - action.step;
    final historyList = List<int>.from(state.history.sublist(0, state.currentIndex + 1));
    historyList.add(nextVal);
    if (historyList.length > 20) {
      historyList.removeAt(0);
    }
    return state.copyWith(
      count: nextVal,
      lastAction: 'Decremented by ${action.step}',
      history: historyList,
      currentIndex: historyList.length - 1,
    );
  }

  if (action is ResetAction) {
    if (state.count == 0) return state;
    final historyList = List<int>.from(state.history.sublist(0, state.currentIndex + 1));
    historyList.add(0);
    if (historyList.length > 20) {
      historyList.removeAt(0);
    }
    return state.copyWith(
      count: 0,
      lastAction: 'Reset',
      history: historyList,
      currentIndex: historyList.length - 1,
    );
  }

  if (action is UndoAction) {
    if (state.currentIndex > 0) {
      final nextIndex = state.currentIndex - 1;
      final nextCount = state.history[nextIndex];
      return state.copyWith(
        count: nextCount,
        lastAction: 'Undo to $nextCount',
        currentIndex: nextIndex,
      );
    }
  }

  if (action is RedoAction) {
    if (state.currentIndex < state.history.length - 1) {
      final nextIndex = state.currentIndex + 1;
      final nextCount = state.history[nextIndex];
      return state.copyWith(
        count: nextCount,
        lastAction: 'Redo to $nextCount',
        currentIndex: nextIndex,
      );
    }
  }

  if (action is ScrubAction) {
    final nextCount = state.history[action.index];
    return state.copyWith(
      count: nextCount,
      lastAction: 'Scrubbed to $nextCount',
      currentIndex: action.index,
    );
  }

  return state;
}

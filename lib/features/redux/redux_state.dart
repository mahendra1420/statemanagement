// =============================================================================
// redux_state.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 — Redux — App State
// =============================================================================

import '../../shared/models/api_state.dart';
import 'package:flutter/foundation.dart';

/// The single global state object managed by the Redux [Store].
class AppState {
  // --------------------------------------------------------------------------
  // Fields — all final for immutability
  // --------------------------------------------------------------------------

  /// The current counter value.
  final int count;

  /// Human-readable description of the last dispatched action.
  final String lastAction;

  /// Async state for the Posts API operations.
  final PostsApiState apiState;

  // Time-travel properties
  final List<int> history;
  final int currentIndex;

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------

  const AppState({
    this.count = 0,
    this.lastAction = 'Initial',
    this.apiState = const PostsApiState(),
    this.history = const [0],
    this.currentIndex = 0,
  });

  // --------------------------------------------------------------------------
  // copyWith — immutable update pattern used by the reducer
  // --------------------------------------------------------------------------

  AppState copyWith({
    int? count,
    String? lastAction,
    PostsApiState? apiState,
    List<int>? history,
    int? currentIndex,
  }) {
    return AppState(
      count: count ?? this.count,
      lastAction: lastAction ?? this.lastAction,
      apiState: apiState ?? this.apiState,
      history: history ?? this.history,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }

  // --------------------------------------------------------------------------
  // Equality
  // --------------------------------------------------------------------------

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppState &&
        other.count == count &&
        other.lastAction == lastAction &&
        other.apiState == apiState &&
        other.currentIndex == currentIndex &&
        listEquals(other.history, history);
  }

  @override
  int get hashCode => Object.hash(
        count,
        lastAction,
        apiState,
        currentIndex,
        Object.hashAll(history),
      );

  @override
  String toString() =>
      'AppState(count: $count, lastAction: "$lastAction", apiState: $apiState, currentIndex: $currentIndex)';
}

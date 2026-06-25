// =============================================================================
// redux_state.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 — Redux — App State
//
// The Redux Store holds ONE global state object (AppState).
// AppState is immutable — every mutation returns a new instance via copyWith().
// =============================================================================

import '../../shared/models/api_state.dart';

/// The single global state object managed by the Redux [Store].
///
/// In a real app this would contain slices for every feature:
///   ```
///   class AppState {
///     final CounterState counter;
///     final AuthState    auth;
///     final CartState    cart;
///   }
///   ```
/// Here we keep it minimal to focus on the pattern.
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

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------

  const AppState({
    this.count = 0,
    this.lastAction = 'Initial',
    this.apiState = const PostsApiState(),
  });

  // --------------------------------------------------------------------------
  // copyWith — immutable update pattern used by the reducer
  // --------------------------------------------------------------------------

  AppState copyWith({
    int? count,
    String? lastAction,
    PostsApiState? apiState,
  }) {
    return AppState(
      count: count ?? this.count,
      lastAction: lastAction ?? this.lastAction,
      apiState: apiState ?? this.apiState,
    );
  }

  // --------------------------------------------------------------------------
  // Equality — ensures distinct() in StoreConnector works correctly
  // --------------------------------------------------------------------------

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppState &&
        other.count == count &&
        other.lastAction == lastAction &&
        other.apiState == apiState;
  }

  @override
  int get hashCode => Object.hash(count, lastAction, apiState);

  @override
  String toString() =>
      'AppState(count: $count, lastAction: "$lastAction", apiState: $apiState)';
}


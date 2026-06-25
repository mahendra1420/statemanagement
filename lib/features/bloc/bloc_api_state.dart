// =============================================================================
// bloc_api_state.dart — States for the Posts API BLoC
// =============================================================================
// States are emitted by the BLoC in response to incoming events.
// The UI consumes these states and updates itself accordingly.
// =============================================================================

part of 'bloc_api.dart';

/// Wraps the unified [PostsApiState] so the BLoC can emit it.
class PostsApiBlocState {
  final PostsApiState apiState;
  
  const PostsApiBlocState(this.apiState);

  /// Converts this state into the shared [PostsApiState] format for UI widgets.
  PostsApiState toApiState() => apiState;
}

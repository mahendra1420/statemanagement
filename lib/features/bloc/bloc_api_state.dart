// =============================================================================
// bloc_api_state.dart — States for the Posts API BLoC
// =============================================================================
// States are emitted by the BLoC in response to incoming events.
// The UI consumes these states and updates itself accordingly.
// =============================================================================

part of 'bloc_api.dart';

/// Base sealed class for all BLoC API states.
///
/// Contains a helper method [toApiState] that maps this BLoC-specific
/// state representation into the generic [PostsApiState] used by the UI.
sealed class PostsApiBlocState {
  const PostsApiBlocState();

  /// Converts this state into the shared [PostsApiState] format for UI widgets.
  PostsApiState toApiState();
}

/// The initial state before any action has occurred.
class PostsApiInitial extends PostsApiBlocState {
  const PostsApiInitial();

  @override
  PostsApiState toApiState() => const PostsApiState(status: ApiStatus.initial);
}

/// Loading state for an active API request.
class PostsApiLoading extends PostsApiBlocState {
  final ApiOperation operation;
  const PostsApiLoading(this.operation);

  @override
  PostsApiState toApiState() => PostsApiState(
        status: ApiStatus.loading,
        operation: operation,
      );
}

/// Success state for fetching all posts.
class PostsApiListSuccess extends PostsApiBlocState {
  final List<Post> posts;
  final int statusCode;

  const PostsApiListSuccess({required this.posts, required this.statusCode});

  @override
  PostsApiState toApiState() => PostsApiState(
        status: ApiStatus.success,
        posts: posts,
        operation: ApiOperation.get,
        statusCode: statusCode,
      );
}

/// Success state for fetching a single post, creating, or updating a post.
class PostsApiSingleSuccess extends PostsApiBlocState {
  final Post post;
  final ApiOperation operation;
  final int statusCode;

  const PostsApiSingleSuccess({
    required this.post,
    required this.operation,
    required this.statusCode,
  });

  @override
  PostsApiState toApiState() => PostsApiState(
        status: ApiStatus.success,
        selectedPost: post,
        operation: operation,
        statusCode: statusCode,
      );
}

/// Success state for deleting a post.
class PostsApiDeleteSuccess extends PostsApiBlocState {
  final int statusCode;
  const PostsApiDeleteSuccess({required this.statusCode});

  @override
  PostsApiState toApiState() => PostsApiState(
        status: ApiStatus.success,
        operation: ApiOperation.delete,
        statusCode: statusCode,
      );
}

/// Error state for a failed API operation.
class PostsApiError extends PostsApiBlocState {
  final String message;
  final ApiOperation operation;

  const PostsApiError({required this.message, required this.operation});

  @override
  PostsApiState toApiState() => PostsApiState(
        status: ApiStatus.error,
        errorMessage: message,
        operation: operation,
      );
}

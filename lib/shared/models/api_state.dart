// =============================================================================
// api_state.dart
// -----------------------------------------------------------------------------
// Generic async state model used by ALL 10 state management technique demos.
//
// Every API call goes through these phases:
//   initial → loading → success  (happy path)
//   initial → loading → error    (failure path)
//
// Using a typed wrapper instead of raw bool/String fields gives us:
//   • Pattern matching via switch
//   • Impossible states become unrepresentable (can't be both loading + error)
//   • A single [ApiState<T>] works for any data type T
// =============================================================================

import 'post_model.dart';

// ---------------------------------------------------------------------------
// ApiStatus — lifecycle phases of an async operation
// ---------------------------------------------------------------------------

/// Represents the four possible phases of an asynchronous API call.
enum ApiStatus {
  /// No operation has been started yet.
  initial,

  /// An HTTP request is in-flight.
  loading,

  /// The request completed successfully.
  success,

  /// The request failed (network error, 4xx, 5xx, timeout, etc.).
  error,
}

// ---------------------------------------------------------------------------
// ApiOperation — which HTTP verb was last used
// ---------------------------------------------------------------------------

/// Tracks which CRUD operation produced the current state.
enum ApiOperation { none, get, post, put, delete }

// ---------------------------------------------------------------------------
// PostsApiState — concrete API state used by all technique demos
// ---------------------------------------------------------------------------

/// Holds the complete async state for the Posts API demo.
///
/// Immutable — use [copyWith] to produce updated snapshots.
class PostsApiState {
  // --------------------------------------------------------------------------
  // Fields
  // --------------------------------------------------------------------------

  /// Current lifecycle phase.
  final ApiStatus status;

  /// List of posts returned by GET /posts.
  final List<Post> posts;

  /// Single post returned/created by GET /:id, POST, or PUT.
  final Post? selectedPost;

  /// Error message when [status] is [ApiStatus.error].
  final String? errorMessage;

  /// Which HTTP verb triggered the last state change.
  final ApiOperation operation;

  /// HTTP status code of the last response (e.g. 200, 201, 404).
  final int? statusCode;

  /// Whether we are currently fetching next page of posts.
  final bool isLoadingMore;

  /// Whether the data currently showing is loaded from offline local cache.
  final bool isFromCache;

  /// Current pagination page number.
  final int currentPage;

  /// Whether all posts have been loaded.
  final bool hasReachedMax;

  /// Active search text filter.
  final String searchQuery;

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------

  const PostsApiState({
    this.status      = ApiStatus.initial,
    this.posts       = const [],
    this.selectedPost,
    this.errorMessage,
    this.operation   = ApiOperation.none,
    this.statusCode,
    this.isLoadingMore = false,
    this.isFromCache   = false,
    this.currentPage   = 1,
    this.hasReachedMax = false,
    this.searchQuery   = '',
  });

  // --------------------------------------------------------------------------
  // Convenience factories
  // --------------------------------------------------------------------------

  /// Returns a loading state for the given [operation].
  factory PostsApiState.loading(ApiOperation op) =>
      PostsApiState(status: ApiStatus.loading, operation: op);

  /// Returns a success state with a list of posts (GET all).
  factory PostsApiState.successList(
          List<Post> posts, ApiOperation op, int code, {bool isFromCache = false, int page = 1, bool hasReachedMax = false, String query = ''}) =>
      PostsApiState(
        status: ApiStatus.success,
        posts: posts,
        operation: op,
        statusCode: code,
        isFromCache: isFromCache,
        currentPage: page,
        hasReachedMax: hasReachedMax,
        searchQuery: query,
      );

  /// Returns a success state with a single post (GET one / POST / PUT).
  factory PostsApiState.successSingle(
          Post post, ApiOperation op, int code) =>
      PostsApiState(
        status: ApiStatus.success,
        selectedPost: post,
        operation: op,
        statusCode: code,
      );

  /// Returns a success state for DELETE (no body).
  factory PostsApiState.successDelete(int code) => PostsApiState(
        status: ApiStatus.success,
        operation: ApiOperation.delete,
        statusCode: code,
      );

  /// Returns an error state.
  factory PostsApiState.error(String message, ApiOperation op) =>
      PostsApiState(
        status: ApiStatus.error,
        errorMessage: message,
        operation: op,
      );

  // --------------------------------------------------------------------------
  // copyWith
  // --------------------------------------------------------------------------

  PostsApiState copyWith({
    ApiStatus? status,
    List<Post>? posts,
    Post? selectedPost,
    String? errorMessage,
    ApiOperation? operation,
    int? statusCode,
    bool? isLoadingMore,
    bool? isFromCache,
    int? currentPage,
    bool? hasReachedMax,
    String? searchQuery,
  }) {
    return PostsApiState(
      status:       status       ?? this.status,
      posts:        posts        ?? this.posts,
      selectedPost: selectedPost ?? this.selectedPost,
      errorMessage: errorMessage ?? this.errorMessage,
      operation:    operation    ?? this.operation,
      statusCode:   statusCode   ?? this.statusCode,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache:   isFromCache   ?? this.isFromCache,
      currentPage:   currentPage   ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      searchQuery:   searchQuery   ?? this.searchQuery,
    );
  }

  // --------------------------------------------------------------------------
  // Helpers
  // --------------------------------------------------------------------------

  bool get isLoading => status == ApiStatus.loading;
  bool get isSuccess => status == ApiStatus.success;
  bool get isError   => status == ApiStatus.error;
  bool get isInitial => status == ApiStatus.initial;

  /// Human-readable label for the last operation.
  String get operationLabel {
    switch (operation) {
      case ApiOperation.get:    return 'GET';
      case ApiOperation.post:   return 'POST';
      case ApiOperation.put:    return 'PUT';
      case ApiOperation.delete: return 'DELETE';
      case ApiOperation.none:   return '—';
    }
  }

  // --------------------------------------------------------------------------
  // Equality
  // --------------------------------------------------------------------------

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostsApiState &&
          other.status == status &&
          other.errorMessage == errorMessage &&
          other.statusCode == statusCode &&
          other.operation == operation &&
          other.selectedPost == selectedPost &&
          other.isLoadingMore == isLoadingMore &&
          other.isFromCache == isFromCache &&
          other.currentPage == currentPage &&
          other.hasReachedMax == hasReachedMax &&
          other.searchQuery == searchQuery;

  @override
  int get hashCode => Object.hash(
      status,
      errorMessage,
      statusCode,
      operation,
      selectedPost,
      isLoadingMore,
      isFromCache,
      currentPage,
      hasReachedMax,
      searchQuery);
}

// =============================================================================
// redux_api_actions.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 API DEMO — Redux Actions
//
// In Redux, actions are plain objects that carry payloads of data.
// They are dispatched to the Store, which passes them to the Reducer.
// =============================================================================

import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';

/// Dispatched when an API request is initiated.
class ApiRequestAction {
  final ApiOperation operation;
  final String query;
  const ApiRequestAction(this.operation, {this.query = ''});
}

/// Dispatched when a GET /posts list request completes successfully.
class ApiListSuccessAction {
  final List<Post> posts;
  final int statusCode;
  final bool isFromCache;
  final int page;
  final bool hasReachedMax;
  final String query;

  const ApiListSuccessAction(
    this.posts,
    this.statusCode, {
    required this.isFromCache,
    required this.page,
    required this.hasReachedMax,
    required this.query,
  });
}

/// Dispatched when load more starts.
class ApiLoadMoreRequestAction {
  const ApiLoadMoreRequestAction();
}

/// Dispatched when next page load succeeds.
class ApiLoadMoreSuccessAction {
  final List<Post> posts;
  final int page;
  final bool isFromCache;

  const ApiLoadMoreSuccessAction(this.posts, this.page, {required this.isFromCache});
}

/// Dispatched when next page load fails.
class ApiLoadMoreFailureAction {
  final String errorMessage;
  const ApiLoadMoreFailureAction(this.errorMessage);
}

/// Dispatched when GET /posts/{id}, POST, or PUT single request completes successfully.
class ApiSingleSuccessAction {
  final Post post;
  final ApiOperation operation;
  final int statusCode;

  const ApiSingleSuccessAction({
    required this.post,
    required this.operation,
    required this.statusCode,
  });
}

/// Dispatched when a DELETE /posts/{id} completes successfully.
class ApiDeleteSuccessAction {
  final int statusCode;
  const ApiDeleteSuccessAction(this.statusCode);
}

/// Dispatched when an API request fails.
class ApiFailureAction {
  final String errorMessage;
  final ApiOperation operation;

  const ApiFailureAction(this.errorMessage, this.operation);
}

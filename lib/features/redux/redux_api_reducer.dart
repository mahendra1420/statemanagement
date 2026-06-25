// =============================================================================
// redux_api_reducer.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 API DEMO — Redux Reducers
//
// Reducers are pure functions that calculate the next state.
// We compose multiple reducers here into a single [rootReducer].
// =============================================================================

import 'redux_api_actions.dart';
import 'redux_state.dart';
import 'counter_reducer.dart';
import '../../shared/models/api_state.dart';

/// Reducer that manages updates to the [PostsApiState] slice of [AppState].
AppState reduxApiReducer(AppState state, dynamic action) {
  if (action is ApiRequestAction) {
    return state.copyWith(
      apiState: state.apiState.copyWith(
        status: ApiStatus.loading,
        operation: action.operation,
        searchQuery: action.query,
        posts: [], // Reset posts list on new search query
        currentPage: 1,
        hasReachedMax: false,
      ),
    );
  }

  if (action is ApiListSuccessAction) {
    return state.copyWith(
      apiState: PostsApiState.successList(
        action.posts,
        ApiOperation.get,
        action.statusCode,
        isFromCache: action.isFromCache,
        page: action.page,
        hasReachedMax: action.hasReachedMax,
        query: action.query,
      ),
    );
  }

  if (action is ApiLoadMoreRequestAction) {
    return state.copyWith(
      apiState: state.apiState.copyWith(
        isLoadingMore: true,
      ),
    );
  }

  if (action is ApiLoadMoreSuccessAction) {
    return state.copyWith(
      apiState: state.apiState.copyWith(
        posts: [...state.apiState.posts, ...action.posts],
        currentPage: action.page,
        isLoadingMore: false,
        hasReachedMax: action.posts.length < 10,
        isFromCache: action.isFromCache,
      ),
    );
  }

  if (action is ApiLoadMoreFailureAction) {
    return state.copyWith(
      apiState: state.apiState.copyWith(
        isLoadingMore: false,
      ),
    );
  }

  if (action is ApiSingleSuccessAction) {
    return state.copyWith(
      apiState: PostsApiState.successSingle(
        action.post,
        action.operation,
        action.statusCode,
      ),
    );
  }

  if (action is ApiDeleteSuccessAction) {
    return state.copyWith(
      apiState: PostsApiState.successDelete(action.statusCode),
    );
  }

  if (action is ApiFailureAction) {
    return state.copyWith(
      apiState: PostsApiState.error(action.errorMessage, action.operation),
    );
  }

  return state;
}

/// Composed root reducer combining the counter feature and API feature.
///
/// In Redux, every action passes through every reducer slice.
AppState rootReducer(AppState state, dynamic action) {
  // 1. Delegate counter state changes
  final stateAfterCounter = counterReducer(state, action);

  // 2. Delegate API state changes
  final finalState = reduxApiReducer(stateAfterCounter, action);

  return finalState;
}

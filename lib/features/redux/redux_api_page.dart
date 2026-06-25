// =============================================================================
// redux_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 10 API DEMO — Redux + CRUD API Calls
//
// Shows how Redux handles async operations and unidirectional flow:
//   1. UI dispatches an action when a button is pressed (e.g. GET).
//   2. An async operation calls ApiService, then dispatches a success/failure action.
//   3. The rootReducer intercepts actions and returns a new AppState containing apiState.
//   4. StoreConnector subscribes to AppState updates and rebuilds the UI.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'redux_api_actions.dart';
import 'redux_state.dart';

// ---------------------------------------------------------------------------
// ReduxApiPage
// ---------------------------------------------------------------------------

/// Demonstrates Redux managing async API state.
class ReduxApiPage extends StatelessWidget {
  const ReduxApiPage({super.key});

  // --------------------------------------------------------------------------
  // Async API Operations (Helper methods that execute API and dispatch)
  // --------------------------------------------------------------------------

  static Future<void> _fetchPosts(Store<AppState> store) async {
    store.dispatch(const ApiRequestAction(ApiOperation.get));
    try {
      final posts = await ApiService.getPosts(limit: 5);
      store.dispatch(ApiListSuccessAction(posts, 200));
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.get));
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.get));
    }
  }

  static Future<void> _fetchPost(Store<AppState> store) async {
    store.dispatch(const ApiRequestAction(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      store.dispatch(ApiSingleSuccessAction(
        post: result.post,
        operation: ApiOperation.get,
        statusCode: result.statusCode,
      ));
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.get));
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.get));
    }
  }

  static Future<void> _createPost(Store<AppState> store) async {
    store.dispatch(const ApiRequestAction(ApiOperation.post));
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from Redux',
        body: 'Created using Redux actions + dispatch + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      store.dispatch(ApiSingleSuccessAction(
        post: result.post,
        operation: ApiOperation.post,
        statusCode: result.statusCode,
      ));
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.post));
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.post));
    }
  }

  static Future<void> _updatePost(Store<AppState> store) async {
    store.dispatch(const ApiRequestAction(ApiOperation.put));
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by Redux',
        body: 'Full replacement via PUT — Redux reducer updates AppState.',
      );
      final result = await ApiService.updatePost(1, updated);
      store.dispatch(ApiSingleSuccessAction(
        post: result.post,
        operation: ApiOperation.put,
        statusCode: result.statusCode,
      ));
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.put));
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.put));
    }
  }

  static Future<void> _deletePost(Store<AppState> store) async {
    store.dispatch(const ApiRequestAction(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      store.dispatch(ApiDeleteSuccessAction(code));
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.delete));
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.delete));
    }
  }

  @override
  Widget build(BuildContext context) {
    // StoreConnector fetches the Redux Store from context and rebuilds when state changes.
    return StoreConnector<AppState, _ViewModel>(
      converter: (store) => _ViewModel.fromStore(store),
      builder: (context, vm) {
        return Scaffold(
          appBar: AppBar(title: const Text('Redux — API')),
          drawer: const NavDrawer(currentRoute: '/redux-api'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info banner
                ApiInfoBanner(
                  title: 'Redux — CRUD API',
                  description:
                      'AppState holds the immutable PostsApiState.\n'
                      'Actions represent explicit state transitions.\n'
                      'Root reducer updates the AppState slice.\n'
                      'StoreConnector rebuilds UI on state updates.',
                  gradientStart: AppColors.reduxStart,
                  gradientEnd: AppColors.reduxEnd,
                  icon: Icons.unfold_more_rounded,
                ),
                const SizedBox(height: 12),

                // HTTP Method buttons — use View Model callbacks
                OperationButtons(
                  isLoading: vm.state.isLoading,
                  onGetAll: vm.onGetAll,
                  onGetOne: vm.onGetOne,
                  onPost: vm.onPost,
                  onPut: vm.onPut,
                  onDelete: vm.onDelete,
                ),
                const SizedBox(height: 12),

                // Status badge
                StatusBadge(status: vm.state.status),
                const SizedBox(height: 12),

                // Response display
                ApiResponsePanel(state: vm.state),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _ViewModel
// ---------------------------------------------------------------------------

/// Maps global [AppState] and dispatch capabilities into properties the UI uses.
class _ViewModel {
  final PostsApiState state;
  final VoidCallback onGetAll;
  final VoidCallback onGetOne;
  final VoidCallback onPost;
  final VoidCallback onPut;
  final VoidCallback onDelete;

  const _ViewModel({
    required this.state,
    required this.onGetAll,
    required this.onGetOne,
    required this.onPost,
    required this.onPut,
    required this.onDelete,
  });

  factory _ViewModel.fromStore(Store<AppState> store) {
    return _ViewModel(
      state: store.state.apiState,
      onGetAll: () => ReduxApiPage._fetchPosts(store),
      onGetOne: () => ReduxApiPage._fetchPost(store),
      onPost: () => ReduxApiPage._createPost(store),
      onPut: () => ReduxApiPage._updatePost(store),
      onDelete: () => ReduxApiPage._deletePost(store),
    );
  }
}

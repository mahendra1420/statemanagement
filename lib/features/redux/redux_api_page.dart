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

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/api_service.dart';
import '../../shared/services/state_logger.dart';
import 'redux_api_actions.dart';
import 'redux_state.dart';

// ---------------------------------------------------------------------------
// ReduxApiPage
// ---------------------------------------------------------------------------

/// Demonstrates Redux managing async API state.
class ReduxApiPage extends StatefulWidget {
  const ReduxApiPage({super.key});

  @override
  State<ReduxApiPage> createState() => _ReduxApiPageState();

  // --------------------------------------------------------------------------
  // Async API Operations (Helper methods that execute API and dispatch)
  // --------------------------------------------------------------------------

  static Future<void> _fetchPosts(Store<AppState> store, {String query = '', bool forceRefresh = false}) async {
    StateLogger.instance.log('Redux', LogType.action, 'GET /posts request initiated (query: "$query")');
    store.dispatch(ApiRequestAction(ApiOperation.get, query: query));
    try {
      final result = await PostRepository.instance.getPosts(
        page: 1,
        limit: 10,
        query: query,
        forceRefresh: forceRefresh,
      );
      store.dispatch(ApiListSuccessAction(
        result.posts,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: query,
      ));
      StateLogger.instance.log(
        'Redux', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.get));
      StateLogger.instance.log('Redux', LogType.error, 'GET /posts failed: ${e.message}');
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.get));
      StateLogger.instance.log('Redux', LogType.error, 'GET /posts failed: $e');
    }
  }

  static Future<void> _fetchNextPage(Store<AppState> store) async {
    final apiState = store.state.apiState;
    if (apiState.isLoadingMore || apiState.hasReachedMax) return;

    StateLogger.instance.log('Redux', LogType.action, 'GET /posts loading next page');
    store.dispatch(const ApiLoadMoreRequestAction());

    final nextPage = apiState.currentPage + 1;
    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: apiState.searchQuery,
      );
      store.dispatch(ApiLoadMoreSuccessAction(
        result.posts,
        nextPage,
        isFromCache: result.isFromCache,
      ));
      StateLogger.instance.log(
        'Redux', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts (Total: ${store.state.apiState.posts.length})'
      );
    } catch (e) {
      store.dispatch(ApiLoadMoreFailureAction(e.toString()));
      StateLogger.instance.log('Redux', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  static Future<void> _fetchPost(Store<AppState> store) async {
    StateLogger.instance.log('Redux', LogType.action, 'GET /posts/1 request initiated');
    store.dispatch(const ApiRequestAction(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      store.dispatch(ApiSingleSuccessAction(
        post: result.post,
        operation: ApiOperation.get,
        statusCode: result.statusCode,
      ));
      StateLogger.instance.log('Redux', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.get));
      StateLogger.instance.log('Redux', LogType.error, 'GET /posts/1 failed: ${e.message}');
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.get));
      StateLogger.instance.log('Redux', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  static Future<void> _createPost(Store<AppState> store) async {
    StateLogger.instance.log('Redux', LogType.action, 'POST /posts request initiated');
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
      StateLogger.instance.log('Redux', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.post));
      StateLogger.instance.log('Redux', LogType.error, 'POST /posts failed: ${e.message}');
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.post));
      StateLogger.instance.log('Redux', LogType.error, 'POST /posts failed: $e');
    }
  }

  static Future<void> _updatePost(Store<AppState> store) async {
    StateLogger.instance.log('Redux', LogType.action, 'PUT /posts/1 request initiated');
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
      StateLogger.instance.log('Redux', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.put));
      StateLogger.instance.log('Redux', LogType.error, 'PUT /posts/1 failed: ${e.message}');
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.put));
      StateLogger.instance.log('Redux', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  static Future<void> _deletePost(Store<AppState> store) async {
    StateLogger.instance.log('Redux', LogType.action, 'DELETE /posts/1 request initiated');
    store.dispatch(const ApiRequestAction(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      store.dispatch(ApiDeleteSuccessAction(code));
      StateLogger.instance.log('Redux', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      store.dispatch(ApiFailureAction(e.message, ApiOperation.delete));
      StateLogger.instance.log('Redux', LogType.error, 'DELETE /posts/1 failed: ${e.message}');
    } catch (e) {
      store.dispatch(ApiFailureAction(e.toString(), ApiOperation.delete));
      StateLogger.instance.log('Redux', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }
}

class _ReduxApiPageState extends State<ReduxApiPage> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  Timer? _debounceTimer;
  bool _didInitialLoad = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // Scroll Listener for Pagination
  // --------------------------------------------------------------------------
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final store = StoreProvider.of<AppState>(context);
      ReduxApiPage._fetchNextPage(store);
    }
  }

  // --------------------------------------------------------------------------
  // Search Handlers
  // --------------------------------------------------------------------------
  void _onSearchChanged(String query, Store<AppState> store) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        ReduxApiPage._fetchPosts(store, query: query);
      }
    });
    setState(() {}); // Rebuild to update suffix clear icon
  }

  void _onSearchCleared(Store<AppState> store) {
    ReduxApiPage._fetchPosts(store, query: '');
  }

  @override
  Widget build(BuildContext context) {
    // StoreConnector fetches the Redux Store from context and rebuilds when state changes.
    return StoreConnector<AppState, _ViewModel>(
      converter: (store) => _ViewModel.fromStore(store),
      onInit: (store) {
        // Initial load
        if (!_didInitialLoad) {
          scheduleMicrotask(() {
            if (mounted) {
              ReduxApiPage._fetchPosts(store);
            }
          });
          _didInitialLoad = true;
        }
      },
      builder: (context, vm) {
        final store = StoreProvider.of<AppState>(context);

        return Scaffold(
          appBar: AppBar(title: const Text('Redux — API')),
          drawer: const NavDrawer(currentRoute: '/redux-api'),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Static header container
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info banner
                    ApiInfoBanner(
                      title: 'Redux — CRUD API',
                      description:
                          'AppState holds the immutable PostsApiState.\n'
                          'UI triggers actions using Store dispatch, debounced search, and scroll paginator.\n'
                          'Root reducer updates the AppState slice.\n'
                          'Uses PostRepository for cache-first offline support.',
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
                    const SizedBox(height: 4),

                    // Search Input
                    ApiSearchBar(
                      controller: _searchController,
                      onChanged: (query) => _onSearchChanged(query, store),
                      onClear: () {
                        _searchController.clear();
                        _onSearchCleared(store);
                      },
                    ),
                    const SizedBox(height: 4),

                    // Status badge
                    StatusBadge(status: vm.state.status),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Response display
              Expanded(
                child: ApiResponsePanel(
                  state: vm.state,
                  scrollController: _scrollController,
                ),
              ),
            ],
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
      onGetAll: () => ReduxApiPage._fetchPosts(store, forceRefresh: true),
      onGetOne: () => ReduxApiPage._fetchPost(store),
      onPost: () => ReduxApiPage._createPost(store),
      onPut: () => ReduxApiPage._updatePost(store),
      onDelete: () => ReduxApiPage._deletePost(store),
    );
  }
}

// =============================================================================
// inherited_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 2 API DEMO — InheritedWidget + CRUD API Calls
//
// InheritedWidget is Flutter's native data propagation primitive.
// It acts as a "carrier" that allows descendant widgets to read state and
// register for rebuilds without constructor parameter threading (prop drilling).
//
// How it works:
//   1. PostsApiScope (StatefulWidget) owns the mutable PostsApiState.
//   2. It builds a public data carrier PostsApiScopeData containing state + callbacks.
//   3. It wraps descendants in _PostsApiInherited (InheritedWidget).
//   4. Widgets call PostsApiScope.of(context) to subscribe and execute callbacks.
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// PostsApiScopeData (Public API container)
// ---------------------------------------------------------------------------

/// Holds the state snapshot and operations exposed by the [PostsApiScope].
class PostsApiScopeData {
  final PostsApiState state;
  final VoidCallback getAll;
  final VoidCallback getOne;
  final VoidCallback createPost;
  final VoidCallback updatePost;
  final VoidCallback deletePost;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;

  const PostsApiScopeData({
    required this.state,
    required this.getAll,
    required this.getOne,
    required this.createPost,
    required this.updatePost,
    required this.deletePost,
    required this.searchController,
    required this.scrollController,
    required this.onSearchChanged,
    required this.onSearchCleared,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostsApiScopeData && other.state == state;

  @override
  int get hashCode => state.hashCode;
}

// ---------------------------------------------------------------------------
// PostsApiScope (State Owner)
// ---------------------------------------------------------------------------

/// State owner widget that builds the [_PostsApiInherited] tree.
class PostsApiScope extends StatefulWidget {
  final Widget child;

  const PostsApiScope({super.key, required this.child});

  /// Retrieves the [PostsApiScopeData] from the ancestor tree and subscribes.
  static PostsApiScopeData of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<_PostsApiInherited>();
    assert(scope != null, 'No PostsApiScope found in context');
    return scope!.data;
  }

  @override
  State<PostsApiScope> createState() => _PostsApiScopeState();
}

class _PostsApiScopeState extends State<PostsApiScope> {
  PostsApiState _state = const PostsApiState();

  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Initial load
    scheduleMicrotask(() => _fetchPosts());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _fetchNextPage();
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _fetchPosts(query: query);
    });
    setState(() {}); // Rebuild scope to update clear icon
  }

  void _onSearchCleared() {
    _fetchPosts(query: '');
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> _fetchPosts({bool forceRefresh = false, String? query}) async {
    final targetQuery = query ?? _state.searchQuery;
    StateLogger.instance.log('InheritedWidget', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    
    setState(() {
      _state = _state.copyWith(
        status: ApiStatus.loading,
        operation: ApiOperation.get,
        searchQuery: targetQuery,
        posts: [], // Reset posts on query changes
        currentPage: 1,
        hasReachedMax: false,
      );
    });

    try {
      final result = await PostRepository.instance.getPosts(
        page: 1,
        limit: 10,
        query: targetQuery,
        forceRefresh: forceRefresh,
      );

      setState(() {
        _state = PostsApiState.successList(
          result.posts,
          ApiOperation.get,
          200,
          isFromCache: result.isFromCache,
          page: 1,
          hasReachedMax: result.posts.length < 10,
          query: targetQuery,
        );
      });
      StateLogger.instance.log(
        'InheritedWidget', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'GET /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts — load next page
  // --------------------------------------------------------------------------
  Future<void> _fetchNextPage() async {
    if (_state.isLoadingMore || _state.hasReachedMax) return;

    setState(() {
      _state = _state.copyWith(isLoadingMore: true);
    });

    final nextPage = _state.currentPage + 1;
    StateLogger.instance.log('InheritedWidget', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: _state.searchQuery,
      );

      setState(() {
        _state = _state.copyWith(
          posts: [..._state.posts, ...result.posts],
          currentPage: nextPage,
          isLoadingMore: false,
          hasReachedMax: result.posts.length < 10,
          isFromCache: result.isFromCache,
        );
      });
      StateLogger.instance.log(
        'InheritedWidget', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts'
      );
    } catch (e) {
      setState(() {
        _state = _state.copyWith(isLoadingMore: false);
      });
      StateLogger.instance.log('InheritedWidget', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> _getOne() async {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'GET /posts/1 request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      setState(() => _state = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode));
      StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.get));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> _createPost() async {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'POST /posts request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.post));
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from InheritedWidget',
        body: 'Created using InheritedWidget + ScopeState + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      setState(() => _state = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode));
      StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.post));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.post));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'POST /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> _updatePost() async {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'PUT /posts/1 request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.put));
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by InheritedWidget',
        body: 'Full replacement via PUT — state is propagated through context.',
      );
      final result = await ApiService.updatePost(1, updated);
      setState(() => _state = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode));
      StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.put));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.put));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> _deletePost() async {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'DELETE /posts/1 request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      setState(() => _state = PostsApiState.successDelete(code));
      StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.delete));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.delete));
      StateLogger.instance.log('InheritedWidget', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = PostsApiScopeData(
      state: _state,
      getAll: () => _fetchPosts(forceRefresh: true),
      getOne: _getOne,
      createPost: _createPost,
      updatePost: _updatePost,
      deletePost: _deletePost,
      searchController: _searchController,
      scrollController: _scrollController,
      onSearchChanged: _onSearchChanged,
      onSearchCleared: _onSearchCleared,
    );

    return _PostsApiInherited(
      data: data,
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// _PostsApiInherited (Private Carrier Widget)
// ---------------------------------------------------------------------------

class _PostsApiInherited extends InheritedWidget {
  final PostsApiScopeData data;

  const _PostsApiInherited({
    required this.data,
    required super.child,
  });

  @override
  bool updateShouldNotify(_PostsApiInherited oldWidget) {
    return data.state != oldWidget.data.state;
  }
}

// ---------------------------------------------------------------------------
// InheritedApiPage
// ---------------------------------------------------------------------------

/// UI page demonstrating InheritedWidget reactivity.
class InheritedApiPage extends StatelessWidget {
  const InheritedApiPage({super.key});

  @override
  Widget build(BuildContext context) {
    // We wrap the entire page body in the PostsApiScope
    return PostsApiScope(
      child: Scaffold(
        appBar: AppBar(title: const Text('InheritedWidget — API')),
        drawer: const NavDrawer(currentRoute: '/inherited-api'),
        body: const _InheritedApiBody(),
      ),
    );
  }
}

class _InheritedApiBody extends StatelessWidget {
  const _InheritedApiBody();

  @override
  Widget build(BuildContext context) {
    // dependOnInheritedWidgetOfExactType makes this widget subscribe to scope changes.
    final scope = PostsApiScope.of(context);
    final state = scope.state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Static header container
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ApiInfoBanner(
                title: 'InheritedWidget — CRUD API',
                description:
                    'PostsApiScope (StatefulWidget) owns the mutable PostsApiState.\n'
                    'Exposes controllers and methods inside the custom PostsApiScopeData class.\n'
                    'Zero external library packages needed.',
                gradientStart: AppColors.inheritedStart,
                gradientEnd: AppColors.inheritedEnd,
                icon: Icons.api_rounded,
              ),
              const SizedBox(height: 12),

              // HTTP Method buttons — callbacks are stored in the inherited scope
              OperationButtons(
                isLoading: state.isLoading,
                onGetAll: scope.getAll,
                onGetOne: scope.getOne,
                onPost: scope.createPost,
                onPut: scope.updatePost,
                onDelete: scope.deletePost,
              ),
              const SizedBox(height: 4),

              // Search Input
              ApiSearchBar(
                controller: scope.searchController,
                onChanged: scope.onSearchChanged,
                onClear: scope.onSearchCleared,
              ),
              const SizedBox(height: 4),

              // Status badge
              StatusBadge(status: state.status),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Scrollable Response Area
        Expanded(
          child: ApiResponsePanel(
            state: state,
            scrollController: scope.scrollController,
          ),
        ),
      ],
    );
  }
}

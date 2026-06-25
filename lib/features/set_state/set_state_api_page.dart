// =============================================================================
// set_state_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 1 API DEMO — setState + CRUD API Calls
//
// setState is Flutter's most basic state management mechanism.
// How it works for async actions:
//   1. Mutable state is stored as a field inside the State class (_state).
//   2. Call setState() before the API call to show a loading spinner.
//   3. Await the API call asynchronously.
//   4. Call setState() on success or failure to update state and trigger a rebuild.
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
// SetStateApiPage
// ---------------------------------------------------------------------------

/// StatefulWidget demonstrating local state management for API calls.
class SetStateApiPage extends StatefulWidget {
  const SetStateApiPage({super.key});

  @override
  State<SetStateApiPage> createState() => _SetStateApiPageState();
}

class _SetStateApiPageState extends State<SetStateApiPage> {
  // Mutable state stored locally in the state class.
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

  // --------------------------------------------------------------------------
  // Scroll Listener for Pagination
  // --------------------------------------------------------------------------
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _fetchNextPage();
    }
  }

  // --------------------------------------------------------------------------
  // Search Handlers
  // --------------------------------------------------------------------------
  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _fetchPosts(query: query);
    });
    setState(() {}); // Rebuild to update suffix clear icon
  }

  void _onSearchCleared() {
    _fetchPosts(query: '');
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> _fetchPosts({bool forceRefresh = false, String? query}) async {
    final targetQuery = query ?? _state.searchQuery;
    StateLogger.instance.log('setState', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    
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
        'setState', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery));
      StateLogger.instance.log('setState', LogType.error, 'GET /posts failed: $e');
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
    StateLogger.instance.log('setState', LogType.action, 'GET /posts loading page $nextPage');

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
        'setState', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts (Total: ${_state.posts.length})'
      );
    } catch (e) {
      setState(() {
        _state = _state.copyWith(isLoadingMore: false);
      });
      StateLogger.instance.log('setState', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> _getOne() async {
    StateLogger.instance.log('setState', LogType.action, 'GET /posts/1 request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      setState(() => _state = PostsApiState.successSingle(
            result.post,
            ApiOperation.get,
            result.statusCode,
          ));
      StateLogger.instance.log('setState', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.get));
      StateLogger.instance.log('setState', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get));
      StateLogger.instance.log('setState', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> _createPost() async {
    StateLogger.instance.log('setState', LogType.action, 'POST /posts request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.post));
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from setState',
        body: 'Created using setState + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      setState(() => _state = PostsApiState.successSingle(
            result.post,
            ApiOperation.post,
            result.statusCode,
          ));
      StateLogger.instance.log('setState', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.post));
      StateLogger.instance.log('setState', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.post));
      StateLogger.instance.log('setState', LogType.error, 'POST /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> _updatePost() async {
    StateLogger.instance.log('setState', LogType.action, 'PUT /posts/1 request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.put));
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by setState',
        body: 'Full replacement via PUT — state is kept in the StatefulWidget.',
      );
      final result = await ApiService.updatePost(1, updated);
      setState(() => _state = PostsApiState.successSingle(
            result.post,
            ApiOperation.put,
            result.statusCode,
          ));
      StateLogger.instance.log('setState', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.put));
      StateLogger.instance.log('setState', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.put));
      StateLogger.instance.log('setState', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> _deletePost() async {
    StateLogger.instance.log('setState', LogType.action, 'DELETE /posts/1 request initiated');
    setState(() => _state = PostsApiState.loading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      setState(() => _state = PostsApiState.successDelete(code));
      StateLogger.instance.log('setState', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.delete));
      StateLogger.instance.log('setState', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.delete));
      StateLogger.instance.log('setState', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('setState — API')),
      drawer: const NavDrawer(currentRoute: '/set-state-api'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Static header container
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ApiInfoBanner(
                  title: 'setState — CRUD API',
                  description:
                      'State is stored as a local field inside the StatefulWidget state.\n'
                      'Supports local debounce timers and scroll listeners for dynamic pagination.\n'
                      'Uses PostRepository for cache-first offline support.',
                  gradientStart: AppColors.setStateStart,
                  gradientEnd: AppColors.setStateEnd,
                  icon: Icons.api_rounded,
                ),
                const SizedBox(height: 12),

                // HTTP Method buttons
                OperationButtons(
                  isLoading: _state.isLoading,
                  onGetAll: () => _fetchPosts(forceRefresh: true),
                  onGetOne: _getOne,
                  onPost: _createPost,
                  onPut: _updatePost,
                  onDelete: _deletePost,
                ),
                const SizedBox(height: 4),

                // Search Input
                ApiSearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onClear: _onSearchCleared,
                ),
                const SizedBox(height: 4),

                // Status badge
                StatusBadge(status: _state.status),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Scrollable Response Area
          Expanded(
            child: ApiResponsePanel(
              state: _state,
              scrollController: _scrollController,
            ),
          ),
        ],
      ),
    );
  }
}

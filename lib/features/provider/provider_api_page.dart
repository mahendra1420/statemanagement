// =============================================================================
// provider_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 5 API DEMO — Provider + CRUD API Calls
//
// Shows how Provider manages ASYNC state from HTTP requests:
//   1. PostsApiProvider holds PostsApiState and exposes 5 async methods.
//   2. Each method updates state and calls notifyListeners() at each phase.
//   3. ChangeNotifierProvider creates & auto-disposes the provider.
//   4. context.watch<PostsApiProvider>() in the UI subscribes to all updates.
//   5. context.read<PostsApiProvider>() is used in button callbacks.
//
// API endpoint: https://jsonplaceholder.typicode.com/posts
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// PostsApiProvider  (ChangeNotifier)
// ---------------------------------------------------------------------------

/// Manages async API state for the Provider technique demo.
class PostsApiProvider extends ChangeNotifier {
  // The single source of truth for the API operation state.
  PostsApiState _state = const PostsApiState();
  Timer? _debounceTimer;

  /// Read-only access to current state.
  PostsApiState get state => _state;

  void _update(PostsApiState s) {
    _state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> fetchPosts({bool forceRefresh = false, String? query}) async {
    final targetQuery = query ?? _state.searchQuery;
    StateLogger.instance.log('Provider', LogType.action, 'GET /posts request initiated (query: "$targetQuery")');
    _update(_state.copyWith(
      status: ApiStatus.loading,
      operation: ApiOperation.get,
      searchQuery: targetQuery,
      posts: [], // Reset list on query change
      currentPage: 1,
      hasReachedMax: false,
    ));

    try {
      final result = await PostRepository.instance.getPosts(
        page: 1,
        limit: 10,
        query: targetQuery,
        forceRefresh: forceRefresh,
      );

      _update(PostsApiState.successList(
        result.posts,
        ApiOperation.get,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: targetQuery,
      ));
      StateLogger.instance.log(
        'Provider', 
        LogType.stateChange, 
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})'
      );
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: targetQuery));
      StateLogger.instance.log('Provider', LogType.error, 'GET /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts — load next page
  // --------------------------------------------------------------------------
  Future<void> fetchNextPage() async {
    if (_state.isLoadingMore || _state.hasReachedMax) return;

    _update(_state.copyWith(isLoadingMore: true));
    final nextPage = _state.currentPage + 1;
    StateLogger.instance.log('Provider', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: _state.searchQuery,
      );

      _update(_state.copyWith(
        posts: [..._state.posts, ...result.posts],
        currentPage: nextPage,
        isLoadingMore: false,
        hasReachedMax: result.posts.length < 10,
        isFromCache: result.isFromCache,
      ));
      StateLogger.instance.log(
        'Provider', 
        LogType.stateChange, 
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts'
      );
    } catch (e) {
      _update(_state.copyWith(isLoadingMore: false));
      StateLogger.instance.log('Provider', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // Search Handlers
  // --------------------------------------------------------------------------
  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      fetchPosts(query: query);
    });
    notifyListeners(); // Notify UI to update the search clear suffix button state
  }

  void onSearchCleared() {
    fetchPosts(query: '');
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> fetchPost() async {
    StateLogger.instance.log('Provider', LogType.action, 'GET /posts/1 request initiated');
    _update(PostsApiState.loading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      _update(PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode));
      StateLogger.instance.log('Provider', LogType.stateChange, 'GET /posts/1 succeeded: Post ID 1 fetched (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.get));
      StateLogger.instance.log('Provider', LogType.error, 'GET /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.get));
      StateLogger.instance.log('Provider', LogType.error, 'GET /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> createPost() async {
    StateLogger.instance.log('Provider', LogType.action, 'POST /posts request initiated');
    _update(PostsApiState.loading(ApiOperation.post));
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from Provider',
        body: 'Created using Provider + ChangeNotifier + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      _update(PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode));
      StateLogger.instance.log('Provider', LogType.stateChange, 'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.post));
      StateLogger.instance.log('Provider', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.post));
      StateLogger.instance.log('Provider', LogType.error, 'POST /posts failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> updatePost() async {
    StateLogger.instance.log('Provider', LogType.action, 'PUT /posts/1 request initiated');
    _update(PostsApiState.loading(ApiOperation.put));
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by Provider',
        body: 'Full replacement via PUT — Provider manages the async state.',
      );
      final result = await ApiService.updatePost(1, updated);
      _update(PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode));
      StateLogger.instance.log('Provider', LogType.stateChange, 'PUT /posts/1 succeeded: Updated post ID 1 (status: ${result.statusCode})');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.put));
      StateLogger.instance.log('Provider', LogType.error, 'PUT /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.put));
      StateLogger.instance.log('Provider', LogType.error, 'PUT /posts/1 failed: $e');
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> deletePost() async {
    StateLogger.instance.log('Provider', LogType.action, 'DELETE /posts/1 request initiated');
    _update(PostsApiState.loading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      _update(PostsApiState.successDelete(code));
      StateLogger.instance.log('Provider', LogType.stateChange, 'DELETE /posts/1 succeeded: Deleted post ID 1 (status: $code)');
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.delete));
      StateLogger.instance.log('Provider', LogType.error, 'DELETE /posts/1 failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.delete));
      StateLogger.instance.log('Provider', LogType.error, 'DELETE /posts/1 failed: $e');
    }
  }
}

// ---------------------------------------------------------------------------
// ProviderApiPage
// ---------------------------------------------------------------------------

/// Demonstrates Provider managing async API state.
class ProviderApiPage extends StatelessWidget {
  const ProviderApiPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider scopes the notifier to this page's lifetime.
    return ChangeNotifierProvider(
      create: (_) => PostsApiProvider(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Provider — API')),
        drawer: const NavDrawer(currentRoute: '/provider-api'),
        body: const _ProviderApiBody(),
      ),
    );
  }
}

class _ProviderApiBody extends StatefulWidget {
  const _ProviderApiBody();

  @override
  State<_ProviderApiBody> createState() => _ProviderApiBodyState();
}

class _ProviderApiBodyState extends State<_ProviderApiBody> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Initial load
    scheduleMicrotask(() => context.read<PostsApiProvider>().fetchPosts());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      context.read<PostsApiProvider>().fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    // context.watch subscribes this widget — rebuilds on every state change.
    final provider = context.watch<PostsApiProvider>();
    final state = provider.state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Static Header Container
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ApiInfoBanner(
                title: 'Provider — CRUD API',
                description:
                    'PostsApiProvider extends ChangeNotifier.\n'
                    'ChangeNotifierProvider manages logic and disposes state.\n'
                    'Uses search debouncing and scroll listener pagination with PostRepository.',
                gradientStart: AppColors.providerStart,
                gradientEnd: AppColors.providerEnd,
                icon: Icons.hub_rounded,
              ),
              const SizedBox(height: 12),

              // HTTP Method buttons — use context.read in callbacks (no rebuild)
              OperationButtons(
                isLoading: state.isLoading,
                onGetAll:  () => context.read<PostsApiProvider>().fetchPosts(forceRefresh: true),
                onGetOne:  () => context.read<PostsApiProvider>().fetchPost(),
                onPost:    () => context.read<PostsApiProvider>().createPost(),
                onPut:     () => context.read<PostsApiProvider>().updatePost(),
                onDelete:  () => context.read<PostsApiProvider>().deletePost(),
              ),
              const SizedBox(height: 4),

              // Search Input
              ApiSearchBar(
                controller: _searchController,
                onChanged: provider.onSearchChanged,
                onClear: provider.onSearchCleared,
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
            scrollController: _scrollController,
          ),
        ),
      ],
    );
  }
}

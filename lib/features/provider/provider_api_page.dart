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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';

// ---------------------------------------------------------------------------
// PostsApiProvider  (ChangeNotifier)
// ---------------------------------------------------------------------------

/// Manages async API state for the Provider technique demo.
///
/// Each method sets loading → awaits HTTP → sets success/error,
/// calling [notifyListeners] after each state change so the UI rebuilds.
class PostsApiProvider extends ChangeNotifier {
  // The single source of truth for the API operation state.
  PostsApiState _state = const PostsApiState();

  /// Read-only access to current state.
  PostsApiState get state => _state;

  // --------------------------------------------------------------------------
  // Private helper — sets state and notifies in one call
  // --------------------------------------------------------------------------
  void _update(PostsApiState s) {
    _state = s;
    notifyListeners();
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------

  /// Fetches the first 10 posts. Progresses: loading → success | error.
  Future<void> fetchPosts() async {
    _update(PostsApiState.loading(ApiOperation.get));
    try {
      final posts = await ApiService.getPosts(limit: 5);
      _update(PostsApiState.successList(posts, ApiOperation.get, 200));
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.get));
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.get));
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------

  /// Fetches a single post by ID 1.
  Future<void> fetchPost() async {
    _update(PostsApiState.loading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      _update(PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode));
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.get));
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.get));
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------

  /// Creates a new post via POST. Server returns HTTP 201 with the new post.
  Future<void> createPost() async {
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
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.post));
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.post));
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------

  /// Replaces post #1 with new data via PUT.
  Future<void> updatePost() async {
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
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.put));
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.put));
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------

  /// Deletes post #1 via DELETE. Server returns 200 with empty body.
  Future<void> deletePost() async {
    _update(PostsApiState.loading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      _update(PostsApiState.successDelete(code));
    } on ApiException catch (e) {
      _update(PostsApiState.error(e.message, ApiOperation.delete));
    } catch (e) {
      _update(PostsApiState.error(e.toString(), ApiOperation.delete));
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

class _ProviderApiBody extends StatelessWidget {
  const _ProviderApiBody();

  @override
  Widget build(BuildContext context) {
    // context.watch subscribes this widget — rebuilds on every state change.
    final provider = context.watch<PostsApiProvider>();
    final state = provider.state;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          ApiInfoBanner(
            title: 'Provider — CRUD API',
            description:
                'PostsApiProvider extends ChangeNotifier.\n'
                'Each async method: sets loading → awaits API → sets success/error.\n'
                'context.watch<PostsApiProvider>() rebuilds on every notifyListeners().',
            gradientStart: AppColors.providerStart,
            gradientEnd: AppColors.providerEnd,
            icon: Icons.hub_rounded,
          ),
          const SizedBox(height: 12),

          // HTTP Method buttons — use context.read in callbacks (no rebuild)
          OperationButtons(
            isLoading: state.isLoading,
            onGetAll:  () => context.read<PostsApiProvider>().fetchPosts(),
            onGetOne:  () => context.read<PostsApiProvider>().fetchPost(),
            onPost:    () => context.read<PostsApiProvider>().createPost(),
            onPut:     () => context.read<PostsApiProvider>().updatePost(),
            onDelete:  () => context.read<PostsApiProvider>().deletePost(),
          ),
          const SizedBox(height: 12),

          // Status badge
          StatusBadge(status: state.status),
          const SizedBox(height: 12),

          // Response display
          ApiResponsePanel(state: state),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

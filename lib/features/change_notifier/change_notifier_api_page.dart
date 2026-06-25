// =============================================================================
// change_notifier_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 3 API DEMO — ChangeNotifier + CRUD API Calls
//
// Shows how ChangeNotifier separates async logic from UI rendering:
//   1. PostsApiChangeNotifier extends ChangeNotifier to hold API state.
//   2. Async methods modify state and call notifyListeners() to notify the UI.
//   3. The page creates & disposes the notifier inside StatefulWidget lifecycle.
//   4. ListenableBuilder listens to notifier changes and rebuilds UI selectively.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';

// ---------------------------------------------------------------------------
// PostsApiChangeNotifier
// ---------------------------------------------------------------------------

/// Manages async API state for the ChangeNotifier technique.
class PostsApiChangeNotifier extends ChangeNotifier {
  PostsApiState _state = const PostsApiState();

  /// Reads the current state slice.
  PostsApiState get state => _state;

  void _update(PostsApiState newState) {
    _state = newState;
    notifyListeners(); // ← Triggers registered ListenableBuilder rebuilds
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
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
  Future<void> createPost() async {
    _update(PostsApiState.loading(ApiOperation.post));
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from ChangeNotifier',
        body: 'Created using ChangeNotifier + ListenableBuilder + async/await.',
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
  Future<void> updatePost() async {
    _update(PostsApiState.loading(ApiOperation.put));
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by ChangeNotifier',
        body: 'Full replacement via PUT — ChangeNotifier coordinates the updates.',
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
// ChangeNotifierApiPage
// ---------------------------------------------------------------------------

/// UI page that subscribes to [PostsApiChangeNotifier] via [ListenableBuilder].
class ChangeNotifierApiPage extends StatefulWidget {
  const ChangeNotifierApiPage({super.key});

  @override
  State<ChangeNotifierApiPage> createState() => _ChangeNotifierApiPageState();
}

class _ChangeNotifierApiPageState extends State<ChangeNotifierApiPage> {
  late final PostsApiChangeNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = PostsApiChangeNotifier();
  }

  @override
  void dispose() {
    // Dispose the notifier to avoid memory leaks
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ChangeNotifier — API')),
      drawer: const NavDrawer(currentRoute: '/change-notifier-api'),
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) {
          final state = _notifier.state;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info banner
                ApiInfoBanner(
                  title: 'ChangeNotifier — CRUD API',
                  description:
                      'PostsApiChangeNotifier extends ChangeNotifier to hold API state.\n'
                      'Methods modify state internally and call notifyListeners().\n'
                      'ListenableBuilder listens to notifier changes.\n'
                      'Rebuilds only the subtree wrapped inside ListenableBuilder.',
                  gradientStart: AppColors.notifierStart,
                  gradientEnd: AppColors.notifierEnd,
                  icon: Icons.notifications_active_rounded,
                ),
                const SizedBox(height: 12),

                // HTTP Method buttons
                OperationButtons(
                  isLoading: state.isLoading,
                  onGetAll: _notifier.fetchPosts,
                  onGetOne: _notifier.fetchPost,
                  onPost: _notifier.createPost,
                  onPut: _notifier.updatePost,
                  onDelete: _notifier.deletePost,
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
        },
      ),
    );
  }
}

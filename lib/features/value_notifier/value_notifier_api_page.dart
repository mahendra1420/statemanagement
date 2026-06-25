// =============================================================================
// value_notifier_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 4 API DEMO — ValueNotifier + CRUD API Calls
//
// ValueNotifier<T> is a simple, lightweight subclass of ChangeNotifier.
// It wraps a single value and triggers listeners when `value` is assigned a new reference.
// How it works:
//   1. late final ValueNotifier<PostsApiState> _stateNotifier wraps the API state.
//   2. Async operations replace `_stateNotifier.value` directly.
//   3. ValueListenableBuilder listens to state updates and rebuilds the UI.
//   4. Clean, lightweight, and requires no custom notifier class.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';

// ---------------------------------------------------------------------------
// ValueNotifierApiPage
// ---------------------------------------------------------------------------

/// StatefulWidget demonstrating ValueNotifier reactivity.
class ValueNotifierApiPage extends StatefulWidget {
  const ValueNotifierApiPage({super.key});

  @override
  State<ValueNotifierApiPage> createState() => _ValueNotifierApiPageState();
}

class _ValueNotifierApiPageState extends State<ValueNotifierApiPage> {
  // Simple state notifier wrapping the immutable PostsApiState
  late final ValueNotifier<PostsApiState> _stateNotifier;

  @override
  void initState() {
    super.initState();
    _stateNotifier = ValueNotifier<PostsApiState>(const PostsApiState());
  }

  @override
  void dispose() {
    // ValueNotifiers must be disposed to avoid memory leaks
    _stateNotifier.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> _getAll() async {
    _stateNotifier.value = PostsApiState.loading(ApiOperation.get);
    try {
      final posts = await ApiService.getPosts(limit: 5);
      _stateNotifier.value =
          PostsApiState.successList(posts, ApiOperation.get, 200);
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> _getOne() async {
    _stateNotifier.value = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      _stateNotifier.value = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> _createPost() async {
    _stateNotifier.value = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from ValueNotifier',
        body: 'Created using ValueNotifier + ValueListenableBuilder + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      _stateNotifier.value = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.post);
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.post);
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> _updatePost() async {
    _stateNotifier.value = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by ValueNotifier',
        body: 'Full replacement via PUT — ValueNotifier detects changes on reassignment.',
      );
      final result = await ApiService.updatePost(1, updated);
      _stateNotifier.value = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.put);
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.put);
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> _deletePost() async {
    _stateNotifier.value = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      _stateNotifier.value = PostsApiState.successDelete(code);
    } on ApiException catch (e) {
      _stateNotifier.value = PostsApiState.error(e.message, ApiOperation.delete);
    } catch (e) {
      _stateNotifier.value = PostsApiState.error(e.toString(), ApiOperation.delete);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ValueNotifier — API')),
      drawer: const NavDrawer(currentRoute: '/value-notifier-api'),
      body: ValueListenableBuilder<PostsApiState>(
        valueListenable: _stateNotifier,
        builder: (context, state, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info banner
                ApiInfoBanner(
                  title: 'ValueNotifier — CRUD API',
                  description:
                      'State is stored inside a lightweight ValueNotifier<PostsApiState>.\n'
                      'Updating the state is simple: notifier.value = newState.\n'
                      'Reassignment of value automatically triggers listeners.\n'
                      'ValueListenableBuilder rebuilds widgets reactively.',
                  gradientStart: AppColors.valueNotifierStart,
                  gradientEnd: AppColors.valueNotifierEnd,
                  icon: Icons.unfold_more_rounded,
                ),
                const SizedBox(height: 12),

                // HTTP Method buttons
                OperationButtons(
                  isLoading: state.isLoading,
                  onGetAll: _getAll,
                  onGetOne: _getOne,
                  onPost: _createPost,
                  onPut: _updatePost,
                  onDelete: _deletePost,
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

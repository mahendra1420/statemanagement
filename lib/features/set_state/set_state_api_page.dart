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

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';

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

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> _getAll() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.get));
    try {
      final posts = await ApiService.getPosts(limit: 5);
      setState(() => _state = PostsApiState.successList(posts, ApiOperation.get, 200));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.get));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get));
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> _getOne() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      setState(() => _state = PostsApiState.successSingle(
            result.post,
            ApiOperation.get,
            result.statusCode,
          ));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.get));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get));
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> _createPost() async {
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
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.post));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.post));
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> _updatePost() async {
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
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.put));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.put));
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> _deletePost() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      setState(() => _state = PostsApiState.successDelete(code));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.delete));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.delete));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('setState — API')),
      drawer: const NavDrawer(currentRoute: '/set-state-api'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            ApiInfoBanner(
              title: 'setState — CRUD API',
              description:
                  'State is stored as a local field inside the StatefulWidget state.\n'
                  'setState(() => state = loading) is called to start loader.\n'
                  'Async API calls are awaited directly.\n'
                  'setState(() => state = success/error) updates state and triggers rebuild.',
              gradientStart: AppColors.setStateStart,
              gradientEnd: AppColors.setStateEnd,
              icon: Icons.api_rounded,
            ),
            const SizedBox(height: 12),

            // HTTP Method buttons
            OperationButtons(
              isLoading: _state.isLoading,
              onGetAll: _getAll,
              onGetOne: _getOne,
              onPost: _createPost,
              onPut: _updatePost,
              onDelete: _deletePost,
            ),
            const SizedBox(height: 12),

            // Status badge
            StatusBadge(status: _state.status),
            const SizedBox(height: 12),

            // Response display
            ApiResponsePanel(state: _state),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// riverpod_api_notifier.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 7 API DEMO — Riverpod + CRUD API Calls
//
// Riverpod's Notifier managing async state:
//   1. PostsApiNotifier extends Notifier<PostsApiState>.
//   2. build() initializes with an idle PostsApiState.
//   3. Async methods update `state` at each phase (loading -> success/error).
//   4. Assigning to `state` automatically notifies all listeners.
//   5. Global provider `postsApiRiverpodProvider` exposes this state.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';

// ---------------------------------------------------------------------------
// PostsApiNotifier
// ---------------------------------------------------------------------------

/// Riverpod notifier that manages the Posts API operations state.
class PostsApiNotifier extends Notifier<PostsApiState> {
  @override
  PostsApiState build() {
    return const PostsApiState();
  }

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> fetchPosts() async {
    state = PostsApiState.loading(ApiOperation.get);
    try {
      final posts = await ApiService.getPosts(limit: 5);
      state = PostsApiState.successList(posts, ApiOperation.get, 200);
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> fetchPost() async {
    state = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      state = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> createPost() async {
    state = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from Riverpod',
        body: 'Created using Riverpod + Notifier + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      state = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.post);
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.post);
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> updatePost() async {
    state = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by Riverpod',
        body: 'Full replacement via PUT — Riverpod Notifier handles state changes.',
      );
      final result = await ApiService.updatePost(1, updated);
      state = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.put);
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.put);
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> deletePost() async {
    state = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      state = PostsApiState.successDelete(code);
    } on ApiException catch (e) {
      state = PostsApiState.error(e.message, ApiOperation.delete);
    } catch (e) {
      state = PostsApiState.error(e.toString(), ApiOperation.delete);
    }
  }
}

// ---------------------------------------------------------------------------
// postsApiRiverpodProvider
// ---------------------------------------------------------------------------

/// The global provider definition for the Posts API notifier.
final postsApiRiverpodProvider =
    NotifierProvider<PostsApiNotifier, PostsApiState>(
  PostsApiNotifier.new,
);

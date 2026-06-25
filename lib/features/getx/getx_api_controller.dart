// =============================================================================
// getx_api_controller.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 8 API DEMO — GetX + CRUD API Calls
//
// Shows how GetX manages ASYNC state reactively:
//   1. PostsGetxApiController extends GetxController.
//   2. Holds a reactive `apiState` using `Rx<PostsApiState>`.
//   3. Methods update `apiState.value` at each phase (loading -> success/error).
//   4. The UI wraps reactive widgets in `Obx(() => ...)` to auto-rebuild.
// =============================================================================

import 'package:get/get.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';

// ---------------------------------------------------------------------------
// PostsGetxApiController
// ---------------------------------------------------------------------------

/// GetX controller for managing API operations.
class PostsGetxApiController extends GetxController {
  /// The reactive observable state.
  final apiState = Rx<PostsApiState>(const PostsApiState());

  // --------------------------------------------------------------------------
  // GET /posts — fetch list
  // --------------------------------------------------------------------------
  Future<void> fetchPosts() async {
    apiState.value = PostsApiState.loading(ApiOperation.get);
    try {
      final posts = await ApiService.getPosts(limit: 5);
      apiState.value = PostsApiState.successList(posts, ApiOperation.get, 200);
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  // --------------------------------------------------------------------------
  // GET /posts/1 — fetch single
  // --------------------------------------------------------------------------
  Future<void> fetchPost() async {
    apiState.value = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      apiState.value = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  // --------------------------------------------------------------------------
  // POST /posts — create
  // --------------------------------------------------------------------------
  Future<void> createPost() async {
    apiState.value = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from GetX',
        body: 'Created using GetX + GetxController + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      apiState.value = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.post);
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.post);
    }
  }

  // --------------------------------------------------------------------------
  // PUT /posts/1 — update
  // --------------------------------------------------------------------------
  Future<void> updatePost() async {
    apiState.value = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by GetX',
        body: 'Full replacement via PUT — GetX Rx system updates the UI.',
      );
      final result = await ApiService.updatePost(1, updated);
      apiState.value = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.put);
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.put);
    }
  }

  // --------------------------------------------------------------------------
  // DELETE /posts/1 — delete
  // --------------------------------------------------------------------------
  Future<void> deletePost() async {
    apiState.value = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      apiState.value = PostsApiState.successDelete(code);
    } on ApiException catch (e) {
      apiState.value = PostsApiState.error(e.message, ApiOperation.delete);
    } catch (e) {
      apiState.value = PostsApiState.error(e.toString(), ApiOperation.delete);
    }
  }
}

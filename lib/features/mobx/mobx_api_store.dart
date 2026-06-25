// =============================================================================
// mobx_api_store.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 9 API DEMO — MobX + CRUD API Calls
//
// Shows how MobX manages ASYNC state transparently:
//   1. PostsApiStore mixes in Store to enable MobX reactivity.
//   2. Holds an @observable `apiState` containing PostsApiState.
//   3. Async operations are marked as @action and mutate `apiState`.
//   4. Codegen (mobx_codegen) creates the mobx_api_store.g.dart subclass.
// =============================================================================

import 'package:mobx/mobx.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';

part 'mobx_api_store.g.dart';

// ignore_for_file: library_private_types_in_public_api
class PostsApiStore = _PostsApiStore with _$PostsApiStore;

abstract class _PostsApiStore with Store {
  // --------------------------------------------------------------------------
  // @observable — reactive state fields
  // --------------------------------------------------------------------------
  @observable
  PostsApiState apiState = const PostsApiState();

  // --------------------------------------------------------------------------
  // @action — mutation methods (triggers Observer rebuilds)
  // --------------------------------------------------------------------------

  @action
  Future<void> fetchPosts() async {
    apiState = PostsApiState.loading(ApiOperation.get);
    try {
      final posts = await ApiService.getPosts(limit: 5);
      apiState = PostsApiState.successList(posts, ApiOperation.get, 200);
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  @action
  Future<void> fetchPost() async {
    apiState = PostsApiState.loading(ApiOperation.get);
    try {
      final result = await ApiService.getPostById(1);
      apiState = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode);
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.get);
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.get);
    }
  }

  @action
  Future<void> createPost() async {
    apiState = PostsApiState.loading(ApiOperation.post);
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from MobX',
        body: 'Created using MobX + @action + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      apiState = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode);
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.post);
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.post);
    }
  }

  @action
  Future<void> updatePost() async {
    apiState = PostsApiState.loading(ApiOperation.put);
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by MobX',
        body: 'Full replacement via PUT — MobX transparently tracks this observable.',
      );
      final result = await ApiService.updatePost(1, updated);
      apiState = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode);
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.put);
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.put);
    }
  }

  @action
  Future<void> deletePost() async {
    apiState = PostsApiState.loading(ApiOperation.delete);
    try {
      final code = await ApiService.deletePost(1);
      apiState = PostsApiState.successDelete(code);
    } on ApiException catch (e) {
      apiState = PostsApiState.error(e.message, ApiOperation.delete);
    } catch (e) {
      apiState = PostsApiState.error(e.toString(), ApiOperation.delete);
    }
  }
}

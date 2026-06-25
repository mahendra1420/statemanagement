// =============================================================================
// bloc_api_event.dart + bloc_api_state.dart + bloc_api.dart
// Stored as a single barrel — split into parts using Dart's `part` directive.
// =============================================================================
// TECHNIQUE 6 API DEMO — BLoC + CRUD API Calls
//
// BLoC handles async operations differently from ChangeNotifier:
//   \u2022 UI dispatches an Event (e.g. FetchPostsEvent).
//   \u2022 BLoC's on<E> handler calls the API and emits intermediate states.
//   \u2022 emit(LoadingApiState()) \u2192 await API \u2192 emit(SuccessApiState(...))
//   \u2022 No direct mutation \u2014 every phase is an explicit state emission.
//
// This file contains the BLoC class only. Event + State are in separate files.
// =============================================================================

import 'package:bloc/bloc.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';

part 'bloc_api_event.dart';
part 'bloc_api_state.dart';

// ---------------------------------------------------------------------------
// PostsApiBloc
// ---------------------------------------------------------------------------

/// BLoC that converts [PostsApiEvent]s into [PostsApiBlocState]s.
///
/// All async logic lives here \u2014 the UI only dispatches events and reads states.
class PostsApiBloc extends Bloc<PostsApiEvent, PostsApiBlocState> {
  PostsApiBloc() : super(const PostsApiInitial()) {
    on<FetchPostsEvent>(_onFetchPosts);
    on<FetchPostEvent>(_onFetchPost);
    on<CreatePostEvent>(_onCreatePost);
    on<UpdatePostEvent>(_onUpdatePost);
    on<DeletePostEvent>(_onDeletePost);
  }

  // --------------------------------------------------------------------------
  // Handlers — each emits loading → success | error
  // --------------------------------------------------------------------------

  Future<void> _onFetchPosts(
      FetchPostsEvent event, Emitter<PostsApiBlocState> emit) async {
    emit(const PostsApiLoading(ApiOperation.get));
    try {
      final posts = await ApiService.getPosts(limit: 5);
      emit(PostsApiListSuccess(posts: posts, statusCode: 200));
    } on ApiException catch (e) {
      emit(PostsApiError(message: e.message, operation: ApiOperation.get));
    } catch (e) {
      emit(PostsApiError(message: e.toString(), operation: ApiOperation.get));
    }
  }

  Future<void> _onFetchPost(
      FetchPostEvent event, Emitter<PostsApiBlocState> emit) async {
    emit(const PostsApiLoading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(event.id);
      emit(PostsApiSingleSuccess(
          post: result.post,
          operation: ApiOperation.get,
          statusCode: result.statusCode));
    } on ApiException catch (e) {
      emit(PostsApiError(message: e.message, operation: ApiOperation.get));
    } catch (e) {
      emit(PostsApiError(message: e.toString(), operation: ApiOperation.get));
    }
  }

  Future<void> _onCreatePost(
      CreatePostEvent event, Emitter<PostsApiBlocState> emit) async {
    emit(const PostsApiLoading(ApiOperation.post));
    try {
      final result = await ApiService.createPost(event.post);
      emit(PostsApiSingleSuccess(
          post: result.post,
          operation: ApiOperation.post,
          statusCode: result.statusCode));
    } on ApiException catch (e) {
      emit(PostsApiError(message: e.message, operation: ApiOperation.post));
    } catch (e) {
      emit(PostsApiError(message: e.toString(), operation: ApiOperation.post));
    }
  }

  Future<void> _onUpdatePost(
      UpdatePostEvent event, Emitter<PostsApiBlocState> emit) async {
    emit(const PostsApiLoading(ApiOperation.put));
    try {
      final result = await ApiService.updatePost(event.id, event.post);
      emit(PostsApiSingleSuccess(
          post: result.post,
          operation: ApiOperation.put,
          statusCode: result.statusCode));
    } on ApiException catch (e) {
      emit(PostsApiError(message: e.message, operation: ApiOperation.put));
    } catch (e) {
      emit(PostsApiError(message: e.toString(), operation: ApiOperation.put));
    }
  }

  Future<void> _onDeletePost(
      DeletePostEvent event, Emitter<PostsApiBlocState> emit) async {
    emit(const PostsApiLoading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(event.id);
      emit(PostsApiDeleteSuccess(statusCode: code));
    } on ApiException catch (e) {
      emit(PostsApiError(message: e.message, operation: ApiOperation.delete));
    } catch (e) {
      emit(PostsApiError(message: e.toString(), operation: ApiOperation.delete));
    }
  }
}

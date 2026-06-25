// =============================================================================
// bloc_api_event.dart + bloc_api_state.dart + bloc_api.dart
// Stored as a single barrel — split into parts using Dart's `part` directive.
// =============================================================================
// TECHNIQUE 6 API DEMO — BLoC + CRUD API Calls
//
// BLoC handles async operations differently from ChangeNotifier:
//   • UI dispatches an Event (e.g. FetchPostsEvent).
//   • BLoC's on<E> handler calls the API and emits intermediate states.
//   • emit(LoadingApiState()) → await API → emit(SuccessApiState(...))
//   • No direct mutation — every phase is an explicit state emission.
//
// This file contains the BLoC class only. Event + State are in separate files.
// =============================================================================

import 'package:bloc/bloc.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

part 'bloc_api_event.dart';
part 'bloc_api_state.dart';

// ---------------------------------------------------------------------------
// PostsApiBloc
// ---------------------------------------------------------------------------

/// BLoC that converts [PostsApiEvent]s into [PostsApiBlocState]s.
///
/// All async logic lives here — the UI only dispatches events and reads states.
class PostsApiBloc extends Bloc<PostsApiEvent, PostsApiBlocState> {
  PostsApiBloc() : super(const PostsApiBlocState(PostsApiState())) {
    on<FetchPostsEvent>(_onFetchPosts);
    on<FetchNextPageEvent>(_onFetchNextPage);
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
    final query = event.query ?? state.apiState.searchQuery;
    StateLogger.instance.log('bloc', LogType.action, 'GET /posts request initiated (query: "$query")');

    emit(PostsApiBlocState(state.apiState.copyWith(
      status: ApiStatus.loading,
      operation: ApiOperation.get,
      searchQuery: query,
      posts: [], // Reset posts on query changes
      currentPage: 1,
      hasReachedMax: false,
    )));

    try {
      final result = await PostRepository.instance.getPosts(
        page: 1,
        limit: 10,
        query: query,
        forceRefresh: event.forceRefresh,
      );

      final nextState = PostsApiState.successList(
        result.posts,
        ApiOperation.get,
        200,
        isFromCache: result.isFromCache,
        page: 1,
        hasReachedMax: result.posts.length < 10,
        query: query,
      );
      emit(PostsApiBlocState(nextState));

      StateLogger.instance.log(
        'bloc',
        LogType.stateChange,
        'GET /posts succeeded: ${result.posts.length} posts fetched (Cache: ${result.isFromCache})',
      );
    } catch (e) {
      emit(PostsApiBlocState(
        PostsApiState.error(e.toString(), ApiOperation.get).copyWith(searchQuery: query),
      ));
      StateLogger.instance.log('bloc', LogType.error, 'GET /posts failed: $e');
    }
  }

  Future<void> _onFetchNextPage(
      FetchNextPageEvent event, Emitter<PostsApiBlocState> emit) async {
    if (state.apiState.isLoadingMore || state.apiState.hasReachedMax) return;

    emit(PostsApiBlocState(state.apiState.copyWith(isLoadingMore: true)));

    final nextPage = state.apiState.currentPage + 1;
    StateLogger.instance.log('bloc', LogType.action, 'GET /posts loading page $nextPage');

    try {
      final result = await PostRepository.instance.getPosts(
        page: nextPage,
        limit: 10,
        query: state.apiState.searchQuery,
      );

      final nextState = state.apiState.copyWith(
        posts: [...state.apiState.posts, ...result.posts],
        currentPage: nextPage,
        isLoadingMore: false,
        hasReachedMax: result.posts.length < 10,
        isFromCache: result.isFromCache,
      );
      emit(PostsApiBlocState(nextState));

      StateLogger.instance.log(
        'bloc',
        LogType.stateChange,
        'GET /posts page $nextPage succeeded: ${result.posts.length} posts (Total: ${nextState.posts.length})',
      );
    } catch (e) {
      emit(PostsApiBlocState(state.apiState.copyWith(isLoadingMore: false)));
      StateLogger.instance.log('bloc', LogType.error, 'GET /posts page $nextPage failed: $e');
    }
  }

  Future<void> _onFetchPost(
      FetchPostEvent event, Emitter<PostsApiBlocState> emit) async {
    StateLogger.instance.log('bloc', LogType.action, 'GET /posts/${event.id} request initiated');
    emit(PostsApiBlocState(PostsApiState.loading(ApiOperation.get)));
    try {
      final result = await ApiService.getPostById(event.id);
      emit(PostsApiBlocState(PostsApiState.successSingle(
        result.post,
        ApiOperation.get,
        result.statusCode,
      )));
      StateLogger.instance.log(
        'bloc',
        LogType.stateChange,
        'GET /posts/${event.id} succeeded: Post ID ${event.id} fetched (status: ${result.statusCode})',
      );
    } on ApiException catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.message, ApiOperation.get)));
      StateLogger.instance.log('bloc', LogType.error, 'GET /posts/${event.id} failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.toString(), ApiOperation.get)));
      StateLogger.instance.log('bloc', LogType.error, 'GET /posts/${event.id} failed: $e');
    }
  }

  Future<void> _onCreatePost(
      CreatePostEvent event, Emitter<PostsApiBlocState> emit) async {
    StateLogger.instance.log('bloc', LogType.action, 'POST /posts request initiated');
    emit(PostsApiBlocState(PostsApiState.loading(ApiOperation.post)));
    try {
      final result = await ApiService.createPost(event.post);
      emit(PostsApiBlocState(PostsApiState.successSingle(
        result.post,
        ApiOperation.post,
        result.statusCode,
      )));
      StateLogger.instance.log(
        'bloc',
        LogType.stateChange,
        'POST /posts succeeded: Created post ID ${result.post.id} (status: ${result.statusCode})',
      );
    } on ApiException catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.message, ApiOperation.post)));
      StateLogger.instance.log('bloc', LogType.error, 'POST /posts failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.toString(), ApiOperation.post)));
      StateLogger.instance.log('bloc', LogType.error, 'POST /posts failed: $e');
    }
  }

  Future<void> _onUpdatePost(
      UpdatePostEvent event, Emitter<PostsApiBlocState> emit) async {
    StateLogger.instance.log('bloc', LogType.action, 'PUT /posts/${event.id} request initiated');
    emit(PostsApiBlocState(PostsApiState.loading(ApiOperation.put)));
    try {
      final result = await ApiService.updatePost(event.id, event.post);
      emit(PostsApiBlocState(PostsApiState.successSingle(
        result.post,
        ApiOperation.put,
        result.statusCode,
      )));
      StateLogger.instance.log(
        'bloc',
        LogType.stateChange,
        'PUT /posts/${event.id} succeeded: Updated post ID ${event.id} (status: ${result.statusCode})',
      );
    } on ApiException catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.message, ApiOperation.put)));
      StateLogger.instance.log('bloc', LogType.error, 'PUT /posts/${event.id} failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.toString(), ApiOperation.put)));
      StateLogger.instance.log('bloc', LogType.error, 'PUT /posts/${event.id} failed: $e');
    }
  }

  Future<void> _onDeletePost(
      DeletePostEvent event, Emitter<PostsApiBlocState> emit) async {
    StateLogger.instance.log('bloc', LogType.action, 'DELETE /posts/${event.id} request initiated');
    emit(PostsApiBlocState(PostsApiState.loading(ApiOperation.delete)));
    try {
      final code = await ApiService.deletePost(event.id);
      emit(PostsApiBlocState(PostsApiState.successDelete(code)));
      StateLogger.instance.log(
        'bloc',
        LogType.stateChange,
        'DELETE /posts/${event.id} succeeded: Deleted post ID ${event.id} (status: $code)',
      );
    } on ApiException catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.message, ApiOperation.delete)));
      StateLogger.instance.log('bloc', LogType.error, 'DELETE /posts/${event.id} failed: ${e.message} (status: ${e.statusCode})');
    } catch (e) {
      emit(PostsApiBlocState(PostsApiState.error(e.toString(), ApiOperation.delete)));
      StateLogger.instance.log('bloc', LogType.error, 'DELETE /posts/${event.id} failed: $e');
    }
  }
}

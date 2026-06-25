// =============================================================================
// bloc_api_event.dart — Events for the Posts API BLoC
// =============================================================================
// BLoC events are plain sealed Dart classes. The UI dispatches these;
// the BLoC never sees widgets and widgets never see business logic.
// =============================================================================

part of 'bloc_api.dart';

/// Base sealed class for all Posts API events.
sealed class PostsApiEvent {
  const PostsApiEvent();
}

/// Trigger GET /posts (list).
final class FetchPostsEvent extends PostsApiEvent {
  final String? query;
  final bool forceRefresh;
  const FetchPostsEvent({this.query, this.forceRefresh = false});
}

/// Trigger GET /posts (next page load).
final class FetchNextPageEvent extends PostsApiEvent {
  const FetchNextPageEvent();
}

/// Trigger GET /posts/{id}.
final class FetchPostEvent extends PostsApiEvent {
  final int id;
  const FetchPostEvent(this.id);
}

/// Trigger POST /posts (create).
final class CreatePostEvent extends PostsApiEvent {
  final Post post;
  const CreatePostEvent(this.post);
}

/// Trigger PUT /posts/{id} (update).
final class UpdatePostEvent extends PostsApiEvent {
  final int id;
  final Post post;
  const UpdatePostEvent(this.id, this.post);
}

/// Trigger DELETE /posts/{id}.
final class DeletePostEvent extends PostsApiEvent {
  final int id;
  const DeletePostEvent(this.id);
}

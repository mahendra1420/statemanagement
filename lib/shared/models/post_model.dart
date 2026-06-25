// =============================================================================
// post_model.dart
// -----------------------------------------------------------------------------
// Immutable data model representing a Post from the JSONPlaceholder API.
// https://jsonplaceholder.typicode.com/posts
//
// JSONPlaceholder is a free public REST API used for testing and prototyping.
// All CRUD operations (GET, POST, PUT, DELETE) are supported.
//
// Sample response:
//   {
//     "userId": 1,
//     "id": 1,
//     "title": "sunt aut facere...",
//     "body": "quia et suscipit..."
//   }
// =============================================================================

/// Immutable model for a JSONPlaceholder Post.
///
/// Uses the standard Flutter pattern:
///   • [fromJson] factory — deserialise API response
///   • [toJson] method   — serialise for POST/PUT body
///   • [copyWith]        — immutable update
class Post {
  // --------------------------------------------------------------------------
  // Fields
  // --------------------------------------------------------------------------

  /// Server-assigned unique ID. Null before the server creates the resource.
  final int? id;

  /// The user who authored this post.
  final int userId;

  /// Short title / subject of the post.
  final String title;

  /// Full body content of the post.
  final String body;

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------

  const Post({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  // --------------------------------------------------------------------------
  // Deserialisation — convert raw JSON map → Post object
  // --------------------------------------------------------------------------

  /// Creates a [Post] from a JSON map returned by the API.
  ///
  /// ```dart
  /// final post = Post.fromJson(jsonDecode(response.body));
  /// ```
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id:     json['id']     as int?,
      userId: (json['userId'] as int?) ?? 1,
      title:  (json['title']  as String?) ?? '',
      body:   (json['body']   as String?) ?? '',
    );
  }

  // --------------------------------------------------------------------------
  // Serialisation — convert Post → JSON map for POST/PUT requests
  // --------------------------------------------------------------------------

  /// Converts this [Post] to a JSON map suitable for a request body.
  ///
  /// ```dart
  /// final body = jsonEncode(post.toJson());
  /// ```
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'title': title,
      'body': body,
    };
  }

  // --------------------------------------------------------------------------
  // copyWith — immutable update pattern
  // --------------------------------------------------------------------------

  /// Returns a copy of this post with the given fields overridden.
  Post copyWith({int? id, int? userId, String? title, String? body}) {
    return Post(
      id:     id     ?? this.id,
      userId: userId ?? this.userId,
      title:  title  ?? this.title,
      body:   body   ?? this.body,
    );
  }

  // --------------------------------------------------------------------------
  // Equality & debug
  // --------------------------------------------------------------------------

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Post &&
          other.id == id &&
          other.userId == userId &&
          other.title == title &&
          other.body == body;

  @override
  int get hashCode => Object.hash(id, userId, title, body);

  @override
  String toString() =>
      'Post(id: $id, userId: $userId, title: "$title")';
}

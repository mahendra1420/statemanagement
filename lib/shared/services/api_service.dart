// =============================================================================
// api_service.dart
// -----------------------------------------------------------------------------
// Centralised HTTP service for the JSONPlaceholder REST API.
// https://jsonplaceholder.typicode.com
//
// Provides all 4 CRUD operations:
//   GET    /posts       — fetch list of posts
//   GET    /posts/{id}  — fetch a single post
//   POST   /posts       — create a new post
//   PUT    /posts/{id}  — replace/update an existing post
//   DELETE /posts/{id}  — delete a post
//
// Design decisions:
//   • Returns typed results — callers never touch raw HTTP.
//   • All methods are async and throw on non-2xx responses.
//   • A single [http.Client] is injected for testability (optional).
//   • Timeouts are enforced to prevent infinite loading states.
// =============================================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

// ---------------------------------------------------------------------------
// ApiService
// ---------------------------------------------------------------------------

/// Stateless service class for JSONPlaceholder Posts API.
///
/// All methods are static — no instance needed. This is appropriate for
/// a pure HTTP adapter with no local state.
class ApiService {
  ApiService._(); // Prevent instantiation

  // --------------------------------------------------------------------------
  // Base URL
  // --------------------------------------------------------------------------

  /// Base URL of the JSONPlaceholder API.
  static const String _base = 'https://jsonplaceholder.typicode.com';

  /// Default request timeout — prevents UI hanging forever on slow networks.
  static const Duration _timeout = Duration(seconds: 15);

  // --------------------------------------------------------------------------
  // GET — Fetch all posts
  // --------------------------------------------------------------------------

  /// Fetches posts from GET /posts supporting pagination and query search.
  ///
  /// Returns a [List<Post>] on success.
  /// Throws an [ApiException] on non-200 responses or network errors.
  static Future<List<Post>> getPosts({
    int page = 1,
    int limit = 10,
    String? query,
  }) async {
    final queryParams = <String, String>{
      '_page': '$page',
      '_limit': '$limit',
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
    };
    final uri = Uri.parse('$_base/posts').replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri).timeout(_timeout);

      _assertSuccess(response, 'GET /posts');

      // Decode the JSON array and map each item to a Post
      final List<dynamic> jsonList = jsonDecode(response.body) as List;
      return jsonList
          .map((json) => Post.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow; // Already typed — propagate as-is
    } catch (e) {
      throw ApiException('GET /posts failed: $e', 0);
    }
  }

  // --------------------------------------------------------------------------
  // GET — Fetch single post by ID
  // --------------------------------------------------------------------------

  /// Fetches a single post by [id] from GET /posts/{id}.
  ///
  /// Returns a [Post] on success (HTTP 200).
  /// Throws [ApiException] if the post is not found (404) or on errors.
  static Future<({Post post, int statusCode})> getPostById(int id) async {
    final uri = Uri.parse('$_base/posts/$id');

    try {
      final response = await http.get(uri).timeout(_timeout);
      _assertSuccess(response, 'GET /posts/$id');

      final post = Post.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
      return (post: post, statusCode: response.statusCode);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('GET /posts/$id failed: $e', 0);
    }
  }

  // --------------------------------------------------------------------------
  // POST — Create a new post
  // --------------------------------------------------------------------------

  /// Sends a POST request to create [post] on the server.
  ///
  /// JSONPlaceholder returns HTTP 201 Created with the new post (id: 101).
  /// Note: The server doesn't actually persist the data — it simulates creation.
  static Future<({Post post, int statusCode})> createPost(Post post) async {
    final uri = Uri.parse('$_base/posts');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              // Tell the server we're sending JSON
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(post.toJson()),
          )
          .timeout(_timeout);

      _assertSuccess(response, 'POST /posts', expectedCode: 201);

      final created = Post.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
      return (post: created, statusCode: response.statusCode);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('POST /posts failed: $e', 0);
    }
  }

  // --------------------------------------------------------------------------
  // PUT — Replace/update an existing post
  // --------------------------------------------------------------------------

  /// Sends a PUT request to replace the post at [id] with [post].
  ///
  /// PUT replaces the ENTIRE resource. Use PATCH for partial updates.
  /// JSONPlaceholder returns HTTP 200 with the updated post.
  static Future<({Post post, int statusCode})> updatePost(
      int id, Post post) async {
    final uri = Uri.parse('$_base/posts/$id');

    try {
      final response = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(post.copyWith(id: id).toJson()),
          )
          .timeout(_timeout);

      _assertSuccess(response, 'PUT /posts/$id');

      final updated = Post.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
      return (post: updated, statusCode: response.statusCode);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('PUT /posts/$id failed: $e', 0);
    }
  }

  // --------------------------------------------------------------------------
  // DELETE — Remove a post by ID
  // --------------------------------------------------------------------------

  /// Sends DELETE /posts/{id}.
  ///
  /// JSONPlaceholder returns HTTP 200 with an empty body `{}`.
  /// Returns the HTTP status code for the caller to display.
  static Future<int> deletePost(int id) async {
    final uri = Uri.parse('$_base/posts/$id');

    try {
      final response =
          await http.delete(uri).timeout(_timeout);
      _assertSuccess(response, 'DELETE /posts/$id');
      return response.statusCode;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('DELETE /posts/$id failed: $e', 0);
    }
  }

  // --------------------------------------------------------------------------
  // Private helper
  // --------------------------------------------------------------------------

  /// Throws [ApiException] if the response is not a success status.
  static void _assertSuccess(
    http.Response response,
    String endpoint, {
    int? expectedCode,
  }) {
    final code = response.statusCode;
    final isOk = expectedCode != null
        ? code == expectedCode
        : code >= 200 && code < 300;
    if (!isOk) {
      throw ApiException(
        '$endpoint returned HTTP $code: ${response.reasonPhrase}',
        code,
      );
    }
  }
}

// ---------------------------------------------------------------------------
// ApiException
// ---------------------------------------------------------------------------

/// Typed exception thrown by [ApiService] for non-success HTTP responses
/// or network-level errors.
///
/// Implements [Exception] so it integrates with Dart's standard try/catch
/// and can be distinguished from other error types in error handlers.
class ApiException implements Exception {
  /// Human-readable description of the failure.
  final String message;

  /// HTTP status code (0 if a network error occurred before getting a response).
  final int statusCode;

  const ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

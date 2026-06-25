// =============================================================================
// post_repository.dart
// -----------------------------------------------------------------------------
// Repository layer handling data retrieval, offline caching, and persistence.
//
// Encapsulates logic for SharedPreferences caching:
//   • Serves cached content first.
//   • Fetches fresh data online and merges lists to prevent duplicates.
//   • Provides fallback offline search & pagination slices over cached data.
//   • Manages key-value state hydration for all 10 counter pages.
// =============================================================================

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';

class PostRepository {
  PostRepository._(); // Private constructor
  static final PostRepository instance = PostRepository._();

  static const String _postsCacheKey = 'cached_posts_list';
  static const String _counterKeyPrefix = 'counter_val_';

  SharedPreferences? _prefs;

  /// Lazy initialisation of SharedPreferences
  Future<SharedPreferences> get _getPrefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // --------------------------------------------------------------------------
  // Counter State Hydration (Auto-Save & Restore)
  // --------------------------------------------------------------------------

  /// Persists the counter value for a given technique.
  Future<void> saveCounter(String technique, int count) async {
    final prefs = await _getPrefs;
    await prefs.setInt('$_counterKeyPrefix$technique', count);
  }

  /// Restores the counter value for a given technique (defaults to 0).
  Future<int> loadCounter(String technique) async {
    final prefs = await _getPrefs;
    return prefs.getInt('$_counterKeyPrefix$technique') ?? 0;
  }

  // --------------------------------------------------------------------------
  // Posts CRUD with Caching & Offline Fallbacks
  // --------------------------------------------------------------------------

  /// Retrieves posts page-by-page.
  ///
  /// If [forceRefresh] is false, it returns cached records matching the page/query.
  /// Otherwise, it performs a live network fetch, merges results into local cache,
  /// and returns the fresh items. On network failure, it falls back to the cache.
  Future<({List<Post> posts, bool isFromCache})> getPosts({
    int page = 1,
    int limit = 10,
    String? query,
    bool forceRefresh = false,
  }) async {
    final prefs = await _getPrefs;

    // 1. If not forcing refresh, try loading from cache first
    if (!forceRefresh) {
      final cachedJson = prefs.getString(_postsCacheKey);
      if (cachedJson != null) {
        final List<Post> filteredCache = _processLocalCache(cachedJson, query, page, limit);
        if (filteredCache.isNotEmpty) {
          return (posts: filteredCache, isFromCache: true);
        }
      }
    }

    // 2. Fetch fresh data from ApiService
    try {
      final networkPosts = await ApiService.getPosts(
        page: page,
        limit: limit,
        query: query,
      );

      // Save/Merge network posts to disk cache
      await _writeToDiskCache(prefs, networkPosts);

      return (posts: networkPosts, isFromCache: false);
    } catch (e) {
      // 3. Network failed: Fallback to local cache
      final cachedJson = prefs.getString(_postsCacheKey);
      if (cachedJson != null) {
        final List<Post> filteredCache = _processLocalCache(cachedJson, query, page, limit);
        return (posts: filteredCache, isFromCache: true);
      }
      rethrow; // No cache and no network -> propagate error
    }
  }

  // --------------------------------------------------------------------------
  // Disk Cache Merging & Processing Helpers
  // --------------------------------------------------------------------------

  /// Reads disk cache, merges new records by ID, and saves the list back.
  Future<void> _writeToDiskCache(SharedPreferences prefs, List<Post> newPosts) async {
    List<Post> currentCache = [];
    final cachedJson = prefs.getString(_postsCacheKey);
    if (cachedJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(cachedJson) as List;
        currentCache = decoded.map((json) => Post.fromJson(json as Map<String, dynamic>)).toList();
      } catch (_) {
        currentCache = [];
      }
    }

    // Merge logic: avoid duplicate IDs
    final Map<int, Post> mergedMap = {for (var post in currentCache) post.id ?? -1: post};
    for (var post in newPosts) {
      if (post.id != null) {
        mergedMap[post.id!] = post;
      }
    }

    final updatedCacheList = mergedMap.values.toList();
    await prefs.setString(_postsCacheKey, jsonEncode(updatedCacheList.map((p) => p.toJson()).toList()));
  }

  /// Parses cached JSON string, filters matching search query, and slices by page/limit.
  List<Post> _processLocalCache(String cachedJson, String? query, int page, int limit) {
    try {
      final List<dynamic> decoded = jsonDecode(cachedJson) as List;
      var posts = decoded.map((json) => Post.fromJson(json as Map<String, dynamic>)).toList();

      // Apply search query filter locally
      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        posts = posts.where((post) {
          return post.title.toLowerCase().contains(q) || post.body.toLowerCase().contains(q);
        }).toList();
      }

      // Apply pagination indexing
      final startIndex = (page - 1) * limit;
      if (startIndex >= posts.length) {
        return [];
      }
      final endIndex = (startIndex + limit) > posts.length ? posts.length : (startIndex + limit);
      return posts.sublist(startIndex, endIndex);
    } catch (_) {
      return [];
    }
  }

  /// Clears the posts cache on disk.
  Future<void> clearCache() async {
    final prefs = await _getPrefs;
    await prefs.remove(_postsCacheKey);
  }
}

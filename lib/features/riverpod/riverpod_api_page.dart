// =============================================================================
// riverpod_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 7 API DEMO — Riverpod + CRUD API Calls
//
// Shows how Riverpod's ConsumerWidget subscribes to async Notifier states:
//   1. Extends ConsumerStatefulWidget to manage local UI controllers (Scroll, Search).
//   2. ref.watch(postsApiRiverpodProvider) subscribes to updates.
//   3. ref.read(postsApiRiverpodProvider.notifier) fetches methods in button actions.
//   4. Clean structure — no BuildContext is required for notifier actions.
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'riverpod_api_notifier.dart';

// ---------------------------------------------------------------------------
// RiverpodApiPage
// ---------------------------------------------------------------------------

/// Demonstrates Riverpod managing async API state.
class RiverpodApiPage extends ConsumerStatefulWidget {
  const RiverpodApiPage({super.key});

  @override
  ConsumerState<RiverpodApiPage> createState() => _RiverpodApiPageState();
}

class _RiverpodApiPageState extends ConsumerState<RiverpodApiPage> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Initial load
    scheduleMicrotask(() {
      if (mounted) {
        ref.read(postsApiRiverpodProvider.notifier).fetchPosts();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // Scroll Listener for Pagination
  // --------------------------------------------------------------------------
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(postsApiRiverpodProvider.notifier).fetchNextPage();
    }
  }

  // --------------------------------------------------------------------------
  // Search Handlers
  // --------------------------------------------------------------------------
  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        ref.read(postsApiRiverpodProvider.notifier).fetchPosts(query: query);
      }
    });
    setState(() {}); // Rebuild to update suffix clear icon
  }

  void _onSearchCleared() {
    ref.read(postsApiRiverpodProvider.notifier).fetchPosts(query: '');
  }

  @override
  Widget build(BuildContext context) {
    // Watch the provider state to rebuild the widget on state changes.
    final apiState = ref.watch(postsApiRiverpodProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Riverpod — API')),
      drawer: const NavDrawer(currentRoute: '/riverpod-api'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Static header container
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info banner
                ApiInfoBanner(
                  title: 'Riverpod — CRUD API',
                  description:
                      'PostsApiNotifier extends Notifier<PostsApiState>.\n'
                      'Supports local controllers with scroll-listener pagination and search debouncing.\n'
                      'Uses PostRepository for cache-first offline support.',
                  gradientStart: AppColors.riverpodStart,
                  gradientEnd: AppColors.riverpodEnd,
                  icon: Icons.shield_rounded,
                ),
                const SizedBox(height: 12),

                // HTTP Method buttons — use ref.read inside callbacks
                OperationButtons(
                  isLoading: apiState.isLoading,
                  onGetAll: () => ref
                      .read(postsApiRiverpodProvider.notifier)
                      .fetchPosts(forceRefresh: true),
                  onGetOne: () =>
                      ref.read(postsApiRiverpodProvider.notifier).fetchPost(),
                  onPost: () => ref.read(postsApiRiverpodProvider.notifier).createPost(),
                  onPut: () => ref.read(postsApiRiverpodProvider.notifier).updatePost(),
                  onDelete: () =>
                      ref.read(postsApiRiverpodProvider.notifier).deletePost(),
                ),
                const SizedBox(height: 4),

                // Search Input
                ApiSearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onClear: _onSearchCleared,
                ),
                const SizedBox(height: 4),

                // Status badge
                StatusBadge(status: apiState.status),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Scrollable Response Area
          Expanded(
            child: ApiResponsePanel(
              state: apiState,
              scrollController: _scrollController,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// mobx_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 9 API DEMO — MobX + CRUD API Calls
//
// Shows how MobX uses the Observer widget to automatically track updates:
//   1. Instantiates PostsApiStore for the lifecycle of the page.
//   2. Wraps the interactive sections of the page in `Observer(builder: (_) => ...)`.
//   3. MobX intercepts reads to `_store.apiState` and triggers reactive rebuilds
//      only when the observables change.
//   4. Pure action methods are called directly on the store without context.
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'mobx_api_store.dart';

// ---------------------------------------------------------------------------
// MobxApiPage
// ---------------------------------------------------------------------------

/// Demonstrates MobX managing async API state.
class MobxApiPage extends StatefulWidget {
  const MobxApiPage({super.key});

  @override
  State<MobxApiPage> createState() => _MobxApiPageState();
}

class _MobxApiPageState extends State<MobxApiPage> {
  late final PostsApiStore _store;
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _store = PostsApiStore();
    _searchController = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);

    // Initial load
    scheduleMicrotask(() {
      if (mounted) {
        _store.fetchPosts();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _store.dispose(); // Cleans up MobX reactions
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // Scroll Listener for Pagination
  // --------------------------------------------------------------------------
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _store.fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MobX — API')),
      drawer: const NavDrawer(currentRoute: '/mobx-api'),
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
                  title: 'MobX — CRUD API',
                  description:
                      'PostsApiStore uses @observable for state tracking.\n'
                      'UI uses scroll controllers and auto-debounces input via MobX reaction.\n'
                      'MobX automatically detects read observables and updates UI.\n'
                      'Uses PostRepository for cache-first offline support.',
                  gradientStart: AppColors.mobxStart,
                  gradientEnd: AppColors.mobxEnd,
                  icon: Icons.calculate_rounded,
                ),
                const SizedBox(height: 12),

                // HTTP Method buttons — use Observer to get reactive disabled state
                Observer(
                  builder: (_) {
                    final state = _store.apiState;
                    return OperationButtons(
                      isLoading: state.isLoading,
                      onGetAll: () => _store.fetchPosts(forceRefresh: true),
                      onGetOne: _store.fetchPost,
                      onPost: _store.createPost,
                      onPut: _store.updatePost,
                      onDelete: _store.deletePost,
                    );
                  },
                ),
                const SizedBox(height: 4),

                // Search Input
                ApiSearchBar(
                  controller: _searchController,
                  onChanged: (val) {
                    _store.searchQuery = val;
                  },
                  onClear: () {
                    _searchController.clear();
                    _store.searchQuery = '';
                  },
                ),
                const SizedBox(height: 4),

                // Status badge
                Observer(
                  builder: (_) => StatusBadge(status: _store.apiState.status),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Scrollable Response Area
          Expanded(
            child: Observer(
              builder: (_) => ApiResponsePanel(
                state: _store.apiState,
                scrollController: _scrollController,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

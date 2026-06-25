// =============================================================================
// bloc_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 6 API DEMO — BLoC + CRUD API Calls
//
// Shows how BLoC handles async operations:
//   1. PostsApiBloc is scoped to this page using BlocProvider.
//   2. UI dispatches events like FetchPostsEvent using context.read<PostsApiBloc>().add().
//   3. The BLoC maps events to state flows (Initial -> Loading -> Success/Error).
//   4. BlocBuilder listens to state emissions and rebuilds the UI.
//   5. We convert the BLoC-specific state to the shared PostsApiState using toApiState().
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'bloc_api.dart';

// ---------------------------------------------------------------------------
// BlocApiPage
// ---------------------------------------------------------------------------

/// Demonstrates BLoC managing async API state.
class BlocApiPage extends StatelessWidget {
  const BlocApiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PostsApiBloc>(
      create: (_) => PostsApiBloc(),
      child: Scaffold(
        appBar: AppBar(title: const Text('BLoC — API')),
        drawer: const NavDrawer(currentRoute: '/bloc-api'),
        body: const _BlocApiBody(),
      ),
    );
  }
}

class _BlocApiBody extends StatefulWidget {
  const _BlocApiBody();

  @override
  State<_BlocApiBody> createState() => _BlocApiBodyState();
}

class _BlocApiBodyState extends State<_BlocApiBody> {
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
        context.read<PostsApiBloc>().add(const FetchPostsEvent());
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
      context.read<PostsApiBloc>().add(const FetchNextPageEvent());
    }
  }

  // --------------------------------------------------------------------------
  // Search Handlers
  // --------------------------------------------------------------------------
  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<PostsApiBloc>().add(FetchPostsEvent(query: query));
      }
    });
    setState(() {}); // Rebuild to update suffix clear icon
  }

  void _onSearchCleared() {
    context.read<PostsApiBloc>().add(const FetchPostsEvent(query: ''));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostsApiBloc, PostsApiBlocState>(
      builder: (context, state) {
        final apiState = state.toApiState();

        return Column(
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
                    title: 'BLoC — CRUD API',
                    description:
                        'PostsApiBloc maps events to streams of states.\n'
                        'Supports event-based query filtering and lazy next-page pagination.\n'
                        'Uses PostRepository for cache-first offline support.',
                    gradientStart: AppColors.blocStart,
                    gradientEnd: AppColors.blocEnd,
                    icon: Icons.swap_horiz_rounded,
                  ),
                  const SizedBox(height: 12),

                  // HTTP Method buttons — dispatch events on onPressed
                  OperationButtons(
                    isLoading: apiState.isLoading,
                    onGetAll: () => context
                        .read<PostsApiBloc>()
                        .add(const FetchPostsEvent(forceRefresh: true)),
                    onGetOne: () => context
                        .read<PostsApiBloc>()
                        .add(const FetchPostEvent(1)),
                    onPost: () => context.read<PostsApiBloc>().add(
                          const CreatePostEvent(
                            Post(
                              userId: 1,
                              title: 'New Post from BLoC',
                              body: 'Created using BLoC + async/await events.',
                            ),
                          ),
                        ),
                    onPut: () => context.read<PostsApiBloc>().add(
                          const UpdatePostEvent(
                            1,
                            Post(
                              userId: 1,
                              title: 'Updated by BLoC',
                              body: 'Full replacement via PUT in BLoC state stream.',
                            ),
                          ),
                        ),
                    onDelete: () => context
                        .read<PostsApiBloc>()
                        .add(const DeletePostEvent(1)),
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
        );
      },
    );
  }
}

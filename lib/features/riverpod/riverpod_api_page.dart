// =============================================================================
// riverpod_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 7 API DEMO — Riverpod + CRUD API Calls
//
// Shows how Riverpod's ConsumerWidget subscribes to async Notifier states:
//   1. Extends ConsumerWidget to get access to `WidgetRef ref`.
//   2. ref.watch(postsApiRiverpodProvider) subscribes to updates.
//   3. ref.read(postsApiRiverpodProvider.notifier) fetches methods in button actions.
//   4. Clean structure — no BuildContext is required for notifier actions.
// =============================================================================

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
class RiverpodApiPage extends ConsumerWidget {
  const RiverpodApiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch subscribes this widget to changes in state.
    final apiState = ref.watch(postsApiRiverpodProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Riverpod — API')),
      drawer: const NavDrawer(currentRoute: '/riverpod-api'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            ApiInfoBanner(
              title: 'Riverpod — CRUD API',
              description:
                  'PostsApiNotifier extends Notifier<PostsApiState>.\n'
                  'UI reads state using ref.watch(postsApiRiverpodProvider).\n'
                  'Notifier state update triggers automatic reactive rebuilds.\n'
                  'ref.read(provider.notifier) is used for callbacks.',
              gradientStart: AppColors.riverpodStart,
              gradientEnd: AppColors.riverpodEnd,
              icon: Icons.shield_rounded,
            ),
            const SizedBox(height: 12),

            // HTTP Method buttons — use ref.read inside callbacks
            OperationButtons(
              isLoading: apiState.isLoading,
              onGetAll: () =>
                  ref.read(postsApiRiverpodProvider.notifier).fetchPosts(),
              onGetOne: () =>
                  ref.read(postsApiRiverpodProvider.notifier).fetchPost(),
              onPost: () =>
                  ref.read(postsApiRiverpodProvider.notifier).createPost(),
              onPut: () =>
                  ref.read(postsApiRiverpodProvider.notifier).updatePost(),
              onDelete: () =>
                  ref.read(postsApiRiverpodProvider.notifier).deletePost(),
            ),
            const SizedBox(height: 12),

            // Status badge
            StatusBadge(status: apiState.status),
            const SizedBox(height: 12),

            // Response display
            ApiResponsePanel(state: apiState),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

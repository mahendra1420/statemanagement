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

  @override
  void initState() {
    super.initState();
    _store = PostsApiStore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MobX — API')),
      drawer: const NavDrawer(currentRoute: '/mobx-api'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            ApiInfoBanner(
              title: 'MobX — CRUD API',
              description:
                  'PostsApiStore uses @observable for state tracking.\n'
                  'UI reads state inside Observer(builder: (_) => ...).\n'
                  'MobX automatically detects read observables and updates UI.\n'
                  'Methods are wrapped in @action to batch changes.',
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
                  onGetAll: _store.fetchPosts,
                  onGetOne: _store.fetchPost,
                  onPost: _store.createPost,
                  onPut: _store.updatePost,
                  onDelete: _store.deletePost,
                );
              },
            ),
            const SizedBox(height: 12),

            // Status badge
            Observer(
              builder: (_) => StatusBadge(status: _store.apiState.status),
            ),
            const SizedBox(height: 12),

            // Response display
            Observer(
              builder: (_) => ApiResponsePanel(state: _store.apiState),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

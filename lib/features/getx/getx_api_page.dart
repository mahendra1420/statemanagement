// =============================================================================
// getx_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 8 API DEMO — GetX + CRUD API Calls
//
// Shows how GetX uses Obx to automatically subscribe to Rx observable states:
//   1. Inject the PostsGetxApiController using `Get.put`.
//   2. Wrap the dynamic page areas in `Obx(() => ...)`.
//   3. GetX automatically detects reads on `controller.apiState.value` and
//      rebuilds the page when the state shifts (loading -> success/error).
//   4. Direct method calls are invoked without context via the controller reference.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'getx_api_controller.dart';

// ---------------------------------------------------------------------------
// GetxApiPage
// ---------------------------------------------------------------------------

/// Demonstrates GetX managing async API state.
class GetxApiPage extends StatelessWidget {
  const GetxApiPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject the controller into GetX's dependency registry.
    // If it's already registered, Get.put returns it.
    final controller = Get.put(PostsGetxApiController());

    return Scaffold(
      appBar: AppBar(title: const Text('GetX — API')),
      drawer: const NavDrawer(currentRoute: '/getx-api'),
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
                  title: 'GetX — CRUD API',
                  description:
                      'PostsGetxApiController holds Rx<PostsApiState> observable.\n'
                      'UI uses the native GetX debounce worker and scroll controller.\n'
                      'Obx auto-tracks Rx reads and rebuilds on value shifts.\n'
                      'Uses PostRepository for cache-first offline support.',
                  gradientStart: AppColors.getxStart,
                  gradientEnd: AppColors.getxEnd,
                  icon: Icons.flash_on_rounded,
                ),
                const SizedBox(height: 12),

                // HTTP Method buttons — use controller reference
                Obx(() {
                  final state = controller.apiState.value;
                  return OperationButtons(
                    isLoading: state.isLoading,
                    onGetAll: () => controller.fetchPosts(forceRefresh: true),
                    onGetOne: controller.fetchPost,
                    onPost: controller.createPost,
                    onPut: controller.updatePost,
                    onDelete: controller.deletePost,
                  );
                }),
                const SizedBox(height: 4),

                // Search Input
                ApiSearchBar(
                  controller: controller.searchController,
                  onChanged: (val) => controller.searchQuery.value = val,
                  onClear: () {
                    controller.searchController.clear();
                    controller.searchQuery.value = '';
                  },
                ),
                const SizedBox(height: 4),

                // Status badge
                Obx(() => StatusBadge(status: controller.apiState.value.status)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Scrollable Response Area
          Expanded(
            child: Obx(
              () => ApiResponsePanel(
                state: controller.apiState.value,
                scrollController: controller.scrollController,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

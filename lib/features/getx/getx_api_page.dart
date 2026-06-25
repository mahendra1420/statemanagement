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
    final controller = Get.put(PostsGetxApiController());

    return Scaffold(
      appBar: AppBar(title: const Text('GetX — API')),
      drawer: const NavDrawer(currentRoute: '/getx-api'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            ApiInfoBanner(
              title: 'GetX — CRUD API',
              description:
                  'PostsGetxApiController holds Rx<PostsApiState> observable.\n'
                  'UI wraps reactive views in Obx(() => ...).\n'
                  'GetX auto-tracks Rx reads and rebuilds on value shifts.\n'
                  'Calls do not require context: controller.fetchPosts().',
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
                onGetAll: controller.fetchPosts,
                onGetOne: controller.fetchPost,
                onPost: controller.createPost,
                onPut: controller.updatePost,
                onDelete: controller.deletePost,
              );
            }),
            const SizedBox(height: 12),

            // Status badge
            Obx(() => StatusBadge(status: controller.apiState.value.status)),
            const SizedBox(height: 12),

            // Response display
            Obx(() => ApiResponsePanel(state: controller.apiState.value)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

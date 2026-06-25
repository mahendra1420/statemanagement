// =============================================================================
// api_widgets.dart
// -----------------------------------------------------------------------------
// Shared UI widgets used by ALL 10 state-management technique demo pages.
//
// Widget catalogue:
//   • [MethodChip]        — small colored chip labelling an HTTP method
//   • [StatusBadge]       — color-coded pill showing the current ApiStatus
//   • [PostCard]          — Material card displaying a single Post's fields
//   • [ApiResponsePanel]  — smart panel: spinner | error | list | single post
//   • [OperationButtons]  — row of 5 action buttons (GET All / GET One /
//                           POST / PUT / DELETE); each can be individually
//                           disabled by passing null for its callback.
//
// Design principles:
//   • Every widget is const-constructable where Flutter permits.
//   • Widgets depend only on shared models — zero coupling to any specific
//     state management library. Each technique just passes the same
//     [PostsApiState] snapshot.
//   • Colors match the HTTP-method convention used throughout the project.
// =============================================================================

import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../models/api_state.dart';

// =============================================================================
// HTTP Method color palette
// =============================================================================
//
// Consistent colors are used for HTTP methods across all technique pages.
// Defined once here so every widget references the same source of truth.

/// Color map from [ApiOperation] to its canonical UI color.
const Map<ApiOperation, Color> _methodColors = {
  ApiOperation.get:    Color(0xFF43E97B), // green
  ApiOperation.post:   Color(0xFF0061FF), // blue
  ApiOperation.put:    Color(0xFFFF8008), // orange
  ApiOperation.delete: Color(0xFFFF416C), // red
  ApiOperation.none:   Color(0xFF9E9E9E), // grey
};

/// Human-readable HTTP verb labels for each operation.
const Map<ApiOperation, String> _methodLabels = {
  ApiOperation.get:    'GET',
  ApiOperation.post:   'POST',
  ApiOperation.put:    'PUT',
  ApiOperation.delete: 'DELETE',
  ApiOperation.none:   '—',
};

// =============================================================================
// MethodChip
// =============================================================================

/// A small rounded chip that labels an HTTP method with its canonical color.
///
/// Usage:
/// ```dart
/// MethodChip(operation: ApiOperation.post) // blue "POST" chip
/// ```
class MethodChip extends StatelessWidget {
  /// The HTTP operation this chip represents.
  final ApiOperation operation;

  /// Optional font size override (default 11).
  final double fontSize;

  const MethodChip({
    super.key,
    required this.operation,
    this.fontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    // Resolve color and label from the operation type.
    final color = _methodColors[operation] ?? const Color(0xFF9E9E9E);
    final label = _methodLabels[operation] ?? '—';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        // Use a semi-transparent version of the method color as background.
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// =============================================================================
// StatusBadge
// =============================================================================

/// Color-coded pill widget that reflects the current [ApiStatus].
///
/// Status → color mapping:
///   initial → grey
///   loading → amber/yellow
///   success → green
///   error   → red
///
/// Usage:
/// ```dart
/// StatusBadge(status: state.status)
/// ```
class StatusBadge extends StatelessWidget {
  /// The status to visualise.
  final ApiStatus status;

  const StatusBadge({super.key, required this.status});

  /// Maps each [ApiStatus] to a display configuration.
  static const Map<ApiStatus, ({String label, Color color, IconData icon})>
      _config = {
    ApiStatus.initial: (
      label: 'Idle',
      color: Color(0xFF9E9E9E),
      icon: Icons.radio_button_unchecked,
    ),
    ApiStatus.loading: (
      label: 'Loading',
      color: Color(0xFFFFC107),
      icon: Icons.hourglass_top_rounded,
    ),
    ApiStatus.success: (
      label: 'Success',
      color: Color(0xFF43E97B),
      icon: Icons.check_circle_outline_rounded,
    ),
    ApiStatus.error: (
      label: 'Error',
      color: Color(0xFFFF416C),
      icon: Icons.error_outline_rounded,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final cfg = _config[status]!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: cfg.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cfg.color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(cfg.icon, size: 14, color: cfg.color),
          const SizedBox(width: 5),
          Text(
            cfg.label,
            style: TextStyle(
              color: cfg.color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// PostCard
// =============================================================================

/// Material card that renders a single [Post]'s fields.
///
/// Displays:
///   • Post ID and userId as chips in the header
///   • Title in a larger, bold font
///   • Body text in a smaller, muted font
///
/// Usage:
/// ```dart
/// PostCard(post: myPost)
/// ```
class PostCard extends StatelessWidget {
  /// The post to display.
  final Post post;

  /// Optional trailing widget (e.g., an icon button).
  final Widget? trailing;

  const PostCard({super.key, required this.post, this.trailing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      // Slight elevation to lift the card from the page background.
      elevation: 2,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Header row: ID / userId chips + optional trailing ---------
            Row(
              children: [
                _MetaChip(label: 'id: ${post.id ?? "—"}'),
                const SizedBox(width: 6),
                _MetaChip(label: 'user: ${post.userId}'),
                const Spacer(),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 10),

            // ---- Title -----------------------------------------------------
            Text(
              post.title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),

            // ---- Body ------------------------------------------------------
            Text(
              post.body,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Private helper chip used inside [PostCard] header.
class _MetaChip extends StatelessWidget {
  final String label;
  const _MetaChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}

// =============================================================================
// ApiResponsePanel
// =============================================================================

/// Smart display panel that switches between four states driven by
/// the current [PostsApiState]:
///
///   • [ApiStatus.initial]  → placeholder prompt
///   • [ApiStatus.loading]  → centered spinner + operation label
///   • [ApiStatus.error]    → red error card with message
///   • [ApiStatus.success]  → post list OR single post card (auto-detected)
///
/// This widget is the primary content body on every API demo page.
///
/// Usage:
/// ```dart
/// ApiResponsePanel(state: state)
/// ```
class ApiResponsePanel extends StatelessWidget {
  /// The current async state driving what to render.
  final PostsApiState state;

  /// Scroll controller to attach to ListView for infinite scroll pagination
  final ScrollController? scrollController;

  const ApiResponsePanel({
    super.key,
    required this.state,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      // Crossfade between states for a polished feel without extra packages.
      duration: const Duration(milliseconds: 300),
      child: _buildChild(context),
    );
  }

  Widget _buildChild(BuildContext context) {
    switch (state.status) {
      // ---- Initial: nothing requested yet ----------------------------------
      case ApiStatus.initial:
        return const _PlaceholderPrompt(key: ValueKey('initial'));

      // ---- Loading: spinner with operation label ---------------------------
      case ApiStatus.loading:
        return _LoadingIndicator(
          key: const ValueKey('loading'),
          operation: state.operation,
        );

      // ---- Error: prominent error card ------------------------------------
      case ApiStatus.error:
        return _ErrorCard(
          key: const ValueKey('error'),
          message: state.errorMessage ?? 'An unknown error occurred.',
          operation: state.operation,
        );

      // ---- Success: choose list vs. single post ---------------------------
      case ApiStatus.success:
        // DELETE returns no post data — show a confirmation banner.
        if (state.operation == ApiOperation.delete) {
          return _DeleteSuccessCard(
            key: const ValueKey('delete_success'),
            statusCode: state.statusCode ?? 200,
          );
        }
        // GET /posts returns a list.
        if (state.posts.isNotEmpty) {
          return _PostList(
            key: const ValueKey('post_list'),
            posts: state.posts,
            operation: state.operation,
            statusCode: state.statusCode,
            scrollController: scrollController,
            isLoadingMore: state.isLoadingMore,
            isFromCache: state.isFromCache,
          );
        }
        // GET /:id / POST / PUT return a single post.
        if (state.selectedPost != null) {
          return _SinglePostPanel(
            key: const ValueKey('single_post'),
            post: state.selectedPost!,
            operation: state.operation,
            statusCode: state.statusCode,
          );
        }
        // Fallback: success but no data (shouldn't normally happen).
        return const _PlaceholderPrompt(key: ValueKey('empty_success'));
    }
  }
}

// ---------------------------------------------------------------------------
// Private child widgets of ApiResponsePanel
// ---------------------------------------------------------------------------

/// Shown in the initial state before any API call is triggered.
class _PlaceholderPrompt extends StatelessWidget {
  const _PlaceholderPrompt({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.api_rounded,
            size: 56,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 12),
          Text(
            'Press a button above to call the API.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.4),
                ),
          ),
        ],
      ),
    );
  }
}

/// Shown while a request is in-flight. Displays a branded spinner and the
/// operation name so the user knows which verb is being executed.
class _LoadingIndicator extends StatelessWidget {
  final ApiOperation operation;
  const _LoadingIndicator({super.key, required this.operation});

  @override
  Widget build(BuildContext context) {
    final color =
        _methodColors[operation] ?? Theme.of(context).colorScheme.primary;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: color, strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            'Running ${_methodLabels[operation] ?? ''}...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

/// Shown when the API call fails. Presents the error in a visually distinct
/// red card with the operation label and full error message.
class _ErrorCard extends StatelessWidget {
  final String message;
  final ApiOperation operation;

  const _ErrorCard({
    super.key,
    required this.message,
    required this.operation,
  });

  @override
  Widget build(BuildContext context) {
    const errorColor = Color(0xFFFF416C);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: errorColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: errorColor.withValues(alpha: 0.4)),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: errorColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Request Failed',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                              color: errorColor,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(width: 8),
                      MethodChip(operation: operation),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: errorColor.withValues(alpha: 0.8),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown after a successful DELETE operation since there is no post body.
class _DeleteSuccessCard extends StatelessWidget {
  final int statusCode;
  const _DeleteSuccessCard({super.key, required this.statusCode});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF43E97B);
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: green.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: green.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_forever_rounded,
                color: green, size: 40),
            const SizedBox(height: 12),
            Text(
              'Deleted Successfully',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: green,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'HTTP $statusCode',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: green.withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a scrollable list of [PostCard]s for the GET-all result.
class _PostList extends StatelessWidget {
  final List<Post> posts;
  final ApiOperation operation;
  final int? statusCode;
  final ScrollController? scrollController;
  final bool isLoadingMore;
  final bool isFromCache;

  const _PostList({
    super.key,
    required this.posts,
    required this.operation,
    this.statusCode,
    this.scrollController,
    this.isLoadingMore = false,
    this.isFromCache = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---- Cache alert banner if offline/from cache ----
        if (isFromCache)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8008).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFF8008).withValues(alpha: 0.4)),
            ),
            child: Row(
              children: const [
                Icon(Icons.cloud_off_rounded, color: Color(0xFFFF8008), size: 16),
                SizedBox(width: 8),
                Text(
                  'Offline Mode: showing locally cached posts.',
                  style: TextStyle(color: Color(0xFFFF8008), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

        // ---- Header row: operation chip + result count + status code -------
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              MethodChip(operation: operation),
              const SizedBox(width: 8),
              Text(
                '${posts.length} posts',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              if (statusCode != null)
                _HttpCodeBadge(code: statusCode!),
            ],
          ),
        ),

        // ---- Scrollable post list ------------------------------------------
        Expanded(
          child: ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: posts.length + (isLoadingMore ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (index < posts.length) {
                return PostCard(post: posts[index]);
              } else {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}

/// Panel for displaying a single post result (GET /:id, POST, PUT).
class _SinglePostPanel extends StatelessWidget {
  final Post post;
  final ApiOperation operation;
  final int? statusCode;

  const _SinglePostPanel({
    super.key,
    required this.post,
    required this.operation,
    this.statusCode,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Response metadata ------------------------------------------
          Row(
            children: [
              MethodChip(operation: operation),
              const SizedBox(width: 8),
              if (statusCode != null) _HttpCodeBadge(code: statusCode!),
            ],
          ),
          const SizedBox(height: 12),

          // ---- The post card ----------------------------------------------
          PostCard(post: post),
        ],
      ),
    );
  }
}

/// Small badge showing the HTTP status code (200 green, 201 blue, others grey).
class _HttpCodeBadge extends StatelessWidget {
  final int code;
  const _HttpCodeBadge({required this.code});

  Color get _color {
    if (code == 200) return const Color(0xFF43E97B);
    if (code == 201) return const Color(0xFF0061FF);
    if (code >= 400) return const Color(0xFFFF416C);
    return const Color(0xFF9E9E9E);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.5)),
      ),
      child: Text(
        'HTTP $code',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _color,
        ),
      ),
    );
  }
}

// =============================================================================
// OperationButtons
// =============================================================================

/// A responsive row of 5 action buttons for the 5 CRUD operations.
///
/// Each button accepts a nullable [VoidCallback]:
///   • non-null → button is enabled and calls the handler on tap
///   • null     → button is visually disabled (loading guard pattern)
///
/// This lets the calling page disable ALL buttons during a load by simply
/// passing `null` for every callback when [state.isLoading] is true.
///
/// Usage:
/// ```dart
/// OperationButtons(
///   onGetAll:    state.isLoading ? null : () => controller.getPosts(),
///   onGetOne:    state.isLoading ? null : () => controller.getPost(1),
///   onPost:      state.isLoading ? null : () => controller.createPost(...),
///   onPut:       state.isLoading ? null : () => controller.updatePost(...),
///   onDelete:    state.isLoading ? null : () => controller.deletePost(1),
/// )
/// ```
class OperationButtons extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onGetAll;
  final VoidCallback? onGetOne;
  final VoidCallback? onPost;
  final VoidCallback? onPut;
  final VoidCallback? onDelete;

  const OperationButtons({
    super.key,
    required this.isLoading,
    required this.onGetAll,
    required this.onGetOne,
    required this.onPost,
    required this.onPut,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        // Wrap instead of Row so buttons reflow gracefully on narrow screens.
        spacing: 8,
        runSpacing: 8,
        children: [
          _MethodButton(
            label: 'GET All',
            operation: ApiOperation.get,
            onPressed: isLoading ? null : onGetAll,
          ),
          _MethodButton(
            label: 'GET One',
            operation: ApiOperation.get,
            onPressed: isLoading ? null : onGetOne,
          ),
          _MethodButton(
            label: 'POST',
            operation: ApiOperation.post,
            onPressed: isLoading ? null : onPost,
          ),
          _MethodButton(
            label: 'PUT',
            operation: ApiOperation.put,
            onPressed: isLoading ? null : onPut,
          ),
          _MethodButton(
            label: 'DELETE',
            operation: ApiOperation.delete,
            onPressed: isLoading ? null : onDelete,
          ),
        ],
      ),
    );
  }
}

/// Private button widget used inside [OperationButtons].
///
/// Renders a filled button with the method's canonical color.
/// When [onPressed] is null, the button dims to indicate disabled state.
class _MethodButton extends StatelessWidget {
  final String label;
  final ApiOperation operation;
  final VoidCallback? onPressed;

  const _MethodButton({
    required this.label,
    required this.operation,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Resolve the canonical color for this HTTP method.
    final color = _methodColors[operation] ?? const Color(0xFF9E9E9E);

    // Dim the color when disabled so users can see it's not interactive.
    final effectiveColor =
        onPressed == null ? color.withValues(alpha: 0.35) : color;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: effectiveColor.withValues(alpha: 0.15),
        foregroundColor: effectiveColor,
        side: BorderSide(color: effectiveColor.withValues(alpha: 0.6)),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        // Remove the splash that would otherwise bleed past the border radius.
        overlayColor: effectiveColor.withValues(alpha: 0.1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: effectiveColor,
        ),
      ),
    );
  }
}

// =============================================================================
// ApiInfoBanner
// =============================================================================

/// A header banner that displays the technique's details with a premium
/// gradient background, a title, a description, and an icon.
class ApiInfoBanner extends StatelessWidget {
  final String title;
  final String description;
  final Color gradientStart;
  final Color gradientEnd;
  final IconData icon;

  const ApiInfoBanner({
    super.key,
    required this.title,
    required this.description,
    required this.gradientStart,
    required this.gradientEnd,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gradientStart, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientStart.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// ApiSearchBar
// =============================================================================

/// A premium search bar widget that provides a text input field for filtering posts.
class ApiSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String hintText;

  const ApiSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.hintText = 'Search posts by title or content...',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: Colors.white),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.4)),
          prefixIcon: Icon(Icons.search, size: 20, color: colorScheme.onSurface.withValues(alpha: 0.6)),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, size: 18, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                  onPressed: () {
                    controller.clear();
                    onClear();
                  },
                )
              : null,
          fillColor: Colors.black26,
          filled: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.15)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: 0.8)),
          ),
        ),
      ),
    );
  }
}


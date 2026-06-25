// =============================================================================
// inherited_api_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 2 API DEMO — InheritedWidget + CRUD API Calls
//
// InheritedWidget is Flutter's native data propagation primitive.
// It acts as a "carrier" that allows descendant widgets to read state and
// register for rebuilds without constructor parameter threading (prop drilling).
//
// How it works:
//   1. PostsApiScope (StatefulWidget) owns the mutable PostsApiState.
//   2. It builds a public data carrier PostsApiScopeData containing state + callbacks.
//   3. It wraps descendants in _PostsApiInherited (InheritedWidget).
//   4. Widgets call PostsApiScope.of(context) to subscribe and execute callbacks.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/models/post_model.dart';
import '../../shared/models/api_state.dart';
import '../../shared/services/api_service.dart';
import '../../shared/widgets/api_widgets.dart';
import '../../shared/widgets/nav_drawer.dart';

// ---------------------------------------------------------------------------
// PostsApiScopeData (Public API container)
// ---------------------------------------------------------------------------

/// Holds the state snapshot and operations exposed by the [PostsApiScope].
class PostsApiScopeData {
  final PostsApiState state;
  final VoidCallback getAll;
  final VoidCallback getOne;
  final VoidCallback createPost;
  final VoidCallback updatePost;
  final VoidCallback deletePost;

  const PostsApiScopeData({
    required this.state,
    required this.getAll,
    required this.getOne,
    required this.createPost,
    required this.updatePost,
    required this.deletePost,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostsApiScopeData && other.state == state;

  @override
  int get hashCode => state.hashCode;
}

// ---------------------------------------------------------------------------
// PostsApiScope (State Owner)
// ---------------------------------------------------------------------------

/// State owner widget that builds the [_PostsApiInherited] tree.
class PostsApiScope extends StatefulWidget {
  final Widget child;

  const PostsApiScope({super.key, required this.child});

  /// Retrieves the [PostsApiScopeData] from the ancestor tree and subscribes.
  static PostsApiScopeData of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<_PostsApiInherited>();
    assert(scope != null, 'No PostsApiScope found in context');
    return scope!.data;
  }

  @override
  State<PostsApiScope> createState() => _PostsApiScopeState();
}

class _PostsApiScopeState extends State<PostsApiScope> {
  PostsApiState _state = const PostsApiState();

  // --------------------------------------------------------------------------
  // API Call implementations updating local scope state
  // --------------------------------------------------------------------------
  Future<void> _getAll() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.get));
    try {
      final posts = await ApiService.getPosts(limit: 5);
      setState(() => _state = PostsApiState.successList(posts, ApiOperation.get, 200));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.get));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get));
    }
  }

  Future<void> _getOne() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.get));
    try {
      final result = await ApiService.getPostById(1);
      setState(() => _state = PostsApiState.successSingle(
          result.post, ApiOperation.get, result.statusCode));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.get));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.get));
    }
  }

  Future<void> _createPost() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.post));
    try {
      const newPost = Post(
        userId: 1,
        title: 'New Post from InheritedWidget',
        body: 'Created using InheritedWidget + ScopeState + async/await.',
      );
      final result = await ApiService.createPost(newPost);
      setState(() => _state = PostsApiState.successSingle(
          result.post, ApiOperation.post, result.statusCode));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.post));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.post));
    }
  }

  Future<void> _updatePost() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.put));
    try {
      const updated = Post(
        userId: 1,
        title: 'Updated by InheritedWidget',
        body: 'Full replacement via PUT — state is propagated through context.',
      );
      final result = await ApiService.updatePost(1, updated);
      setState(() => _state = PostsApiState.successSingle(
          result.post, ApiOperation.put, result.statusCode));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.put));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.put));
    }
  }

  Future<void> _deletePost() async {
    setState(() => _state = PostsApiState.loading(ApiOperation.delete));
    try {
      final code = await ApiService.deletePost(1);
      setState(() => _state = PostsApiState.successDelete(code));
    } on ApiException catch (e) {
      setState(() => _state = PostsApiState.error(e.message, ApiOperation.delete));
    } catch (e) {
      setState(() => _state = PostsApiState.error(e.toString(), ApiOperation.delete));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = PostsApiScopeData(
      state: _state,
      getAll: _getAll,
      getOne: _getOne,
      createPost: _createPost,
      updatePost: _updatePost,
      deletePost: _deletePost,
    );

    return _PostsApiInherited(
      data: data,
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// _PostsApiInherited (Private Carrier Widget)
// ---------------------------------------------------------------------------

class _PostsApiInherited extends InheritedWidget {
  final PostsApiScopeData data;

  const _PostsApiInherited({
    required this.data,
    required super.child,
  });

  @override
  bool updateShouldNotify(_PostsApiInherited oldWidget) {
    return data.state != oldWidget.data.state;
  }
}

// ---------------------------------------------------------------------------
// InheritedApiPage
// ---------------------------------------------------------------------------

/// UI page demonstrating InheritedWidget reactivity.
class InheritedApiPage extends StatelessWidget {
  const InheritedApiPage({super.key});

  @override
  Widget build(BuildContext context) {
    // We wrap the entire page body in the PostsApiScope
    return PostsApiScope(
      child: Scaffold(
        appBar: AppBar(title: const Text('InheritedWidget — API')),
        drawer: const NavDrawer(currentRoute: '/inherited-api'),
        body: const _InheritedApiBody(),
      ),
    );
  }
}

class _InheritedApiBody extends StatelessWidget {
  const _InheritedApiBody();

  @override
  Widget build(BuildContext context) {
    // dependOnInheritedWidgetOfExactType makes this widget subscribe to scope changes.
    final scope = PostsApiScope.of(context);
    final state = scope.state;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          ApiInfoBanner(
            title: 'InheritedWidget — CRUD API',
            description:
                'PostsApiScope (StatefulWidget) owns the mutable PostsApiState.\n'
                'Descendants get state via PostsApiScope.of(context).\n'
                'Rebuilds only the descendants that call dependOnInheritedWidget.\n'
                'Zero external library packages needed.',
            gradientStart: AppColors.inheritedStart,
            gradientEnd: AppColors.inheritedEnd,
            icon: Icons.api_rounded,
          ),
          const SizedBox(height: 12),

          // HTTP Method buttons — callbacks are stored in the inherited scope
          OperationButtons(
            isLoading: state.isLoading,
            onGetAll: scope.getAll,
            onGetOne: scope.getOne,
            onPost: scope.createPost,
            onPut: scope.updatePost,
            onDelete: scope.deletePost,
          ),
          const SizedBox(height: 12),

          // Status badge
          StatusBadge(status: state.status),
          const SizedBox(height: 12),

          // Response display
          ApiResponsePanel(state: state),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

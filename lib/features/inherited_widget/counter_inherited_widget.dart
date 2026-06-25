// =============================================================================
// counter_inherited_widget.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 2 — InheritedWidget
//
// InheritedWidget is Flutter's NATIVE mechanism for propagating data
// down the widget tree without passing it explicitly through constructors
// (avoiding "prop drilling").
//
// How it works:
//   1. A StatefulWidget owns the mutable state and wraps children in an
//      InheritedWidget that carries the current data + a mutation callback.
//   2. Any descendant can call CounterScope.of(context) to read the data
//      and subscribe to changes — no constructor threading needed.
//   3. Flutter calls updateShouldNotify() to decide which descendants must
//      rebuild when the inherited widget is replaced.
//
// Provider, Riverpod, and many other packages are built ON TOP of this
// primitive. Understanding InheritedWidget = understanding Flutter state.
//
// When to use:
//   • Sharing data across a sub-tree (theme, locale, auth state, etc.).
//   • When you want zero package dependencies.
//
// When to upgrade:
//   • For large apps, use ChangeNotifier + Provider or Riverpod for
//     cleaner ergonomics and automatic listening.
// =============================================================================

import 'package:flutter/material.dart';
import '../../shared/models/counter_model.dart';

// ---------------------------------------------------------------------------
// CounterScopeData  (public interface — avoids private-type-in-public-API lint)
// ---------------------------------------------------------------------------

/// Public data interface returned by [CounterScope.of].
///
/// Exposing a public class (not the private State) satisfies the linter and
/// is also better API design — callers only see the surface they need.
class CounterScopeData {
  /// The current counter snapshot (immutable).
  final CounterModel counter;

  /// Increment the counter by one.
  final VoidCallback increment;

  /// Decrement the counter by one.
  final VoidCallback decrement;

  /// Reset the counter to zero.
  final VoidCallback reset;

  /// @nodoc — constructed only by [_CounterScopeState].
  const CounterScopeData({
    required this.counter,
    required this.increment,
    required this.decrement,
    required this.reset,
  });
}

// ---------------------------------------------------------------------------
// CounterScope  (StatefulWidget — owns the mutable state)
// ---------------------------------------------------------------------------

/// The stateful ancestor that OWNS the mutable [CounterModel] and
/// exposes mutation methods to its subtree via [CounterScope.of].
///
/// Place [CounterScope] above any widget that needs access to the counter.
/// Descendants call [CounterScope.of(context)] to subscribe.
class CounterScope extends StatefulWidget {
  /// The subtree that will have access to the counter state.
  final Widget child;

  const CounterScope({super.key, required this.child});

  // --------------------------------------------------------------------------
  // Static accessor — the idiomatic Flutter "of(context)" pattern
  // --------------------------------------------------------------------------

  /// Finds the nearest [CounterScope] in the widget tree and returns its
  /// [CounterScopeData] so descendants can read state and trigger mutations.
  ///
  /// By calling [dependOnInheritedWidgetOfExactType], the calling widget
  /// automatically registers to rebuild when the data changes.
  ///
  /// Throws an assertion error if no [CounterScope] is found above in the tree.
  static CounterScopeData of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_CounterInherited>();

    assert(
      inherited != null,
      'No CounterScope found in the widget tree.\n'
      'Make sure CounterScope wraps the widgets that need access to the counter.',
    );

    return inherited!.data;
  }

  @override
  State<CounterScope> createState() => _CounterScopeState();
}

// ---------------------------------------------------------------------------
// _CounterScopeState  (private — owns the actual mutable state)
// ---------------------------------------------------------------------------

class _CounterScopeState extends State<CounterScope> {
  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------

  /// The single source of truth for the counter inside this scope.
  CounterModel _counter = const CounterModel(label: 'InheritedWidget counter');

  // --------------------------------------------------------------------------
  // Mutation Methods
  // --------------------------------------------------------------------------

  /// Increments the counter and notifies all listening descendants.
  void _increment() {
    setState(() {
      _counter = _counter.increment();
    });
  }

  /// Decrements the counter and notifies all listening descendants.
  void _decrement() {
    setState(() {
      _counter = _counter.decrement();
    });
  }

  /// Resets the counter to zero and notifies all listening descendants.
  void _reset() {
    setState(() {
      _counter = _counter.reset();
    });
  }

  // --------------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // Bundle the current snapshot + callbacks into the public data object.
    final data = CounterScopeData(
      counter: _counter,
      increment: _increment,
      decrement: _decrement,
      reset: _reset,
    );

    // Wrap children in the InheritedWidget so they can access the data.
    return _CounterInherited(
      data: data,
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// _CounterInherited  (private InheritedWidget — the actual carrier)
// ---------------------------------------------------------------------------

/// The [InheritedWidget] that travels down the tree and carries a
/// [CounterScopeData] snapshot for descendants to consume.
///
/// This class is intentionally private — consumers interact through
/// [CounterScope.of(context)], not directly with this class.
class _CounterInherited extends InheritedWidget {
  /// The public data snapshot passed to all listening descendants.
  final CounterScopeData data;

  const _CounterInherited({
    required this.data,
    required super.child,
  });

  // --------------------------------------------------------------------------
  // updateShouldNotify — performance-critical method
  // --------------------------------------------------------------------------

  /// Flutter calls this after the parent rebuilds with a new [_CounterInherited].
  /// Return `true` to rebuild listening descendants; `false` to skip them.
  ///
  /// We rebuild whenever the counter value actually changed, not on every
  /// parent rebuild — avoiding unnecessary work.
  @override
  bool updateShouldNotify(_CounterInherited oldWidget) {
    // Compare the immutable CounterModel snapshot for value equality.
    return data.counter != oldWidget.data.counter;
  }
}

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
// =============================================================================

import 'package:flutter/material.dart';
import '../../shared/models/counter_model.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// CounterScopeData  (public interface — avoids private-type-in-public-API lint)
// ---------------------------------------------------------------------------

/// Public data interface returned by [CounterScope.of].
class CounterScopeData {
  /// The current counter snapshot (immutable).
  final CounterModel counter;

  /// Increment the counter by one.
  final VoidCallback increment;

  /// Decrement the counter by one.
  final VoidCallback decrement;

  /// Reset the counter to zero.
  final VoidCallback reset;

  // Time travel history properties
  final List<int> history;
  final int currentIndex;
  final VoidCallback undo;
  final VoidCallback redo;
  final ValueChanged<int> scrub;

  /// @nodoc — constructed only by [_CounterScopeState].
  const CounterScopeData({
    required this.counter,
    required this.increment,
    required this.decrement,
    required this.reset,
    required this.history,
    required this.currentIndex,
    required this.undo,
    required this.redo,
    required this.scrub,
  });
}

// ---------------------------------------------------------------------------
// CounterScope  (StatefulWidget — owns the mutable state)
// ---------------------------------------------------------------------------

/// The stateful ancestor that OWNS the mutable [CounterModel] and
/// exposes mutation methods to its subtree via [CounterScope.of].
class CounterScope extends StatefulWidget {
  /// The subtree that will have access to the counter state.
  final Widget child;

  const CounterScope({super.key, required this.child});

  // --------------------------------------------------------------------------
  // Static accessor — the idiomatic Flutter "of(context)" pattern
  // --------------------------------------------------------------------------

  /// Finds the nearest [CounterScope] in the widget tree and returns its
  /// [CounterScopeData] so descendants can read state and trigger mutations.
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

  /// History stack for time travel
  List<int> _history = [0];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final val = await PostRepository.instance.loadCounter('inherited_widget');
    setState(() {
      _counter = _counter.copyWith(count: val);
      _history = [val];
      _currentIndex = 0;
    });
  }

  void _updateHistory(int newValue) {
    _history = _history.sublist(0, _currentIndex + 1);
    _history.add(newValue);
    if (_history.length > 20) {
      _history.removeAt(0);
    }
    _currentIndex = _history.length - 1;
    PostRepository.instance.saveCounter('inherited_widget', newValue);
  }

  // --------------------------------------------------------------------------
  // Mutation Methods
  // --------------------------------------------------------------------------

  /// Increments the counter and notifies all listening descendants.
  void _increment() {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'Increment counter');
    setState(() {
      _counter = _counter.increment();
      _updateHistory(_counter.count);
    });
    StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Decrements the counter and notifies all listening descendants.
  void _decrement() {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'Decrement counter');
    setState(() {
      _counter = _counter.decrement();
      _updateHistory(_counter.count);
    });
    StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Resets the counter to zero and notifies all listening descendants.
  void _reset() {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'Reset counter');
    setState(() {
      _counter = _counter.reset();
      _updateHistory(_counter.count);
    });
    StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'Value: ${_counter.count}');
  }

  // --------------------------------------------------------------------------
  // Time Travel Methods
  // --------------------------------------------------------------------------

  void _undo() {
    if (_currentIndex > 0) {
      StateLogger.instance.log('InheritedWidget', LogType.action, 'Undo state');
      setState(() {
        _currentIndex--;
        _counter = _counter.copyWith(count: _history[_currentIndex]);
        PostRepository.instance.saveCounter('inherited_widget', _counter.count);
      });
      StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void _redo() {
    if (_currentIndex < _history.length - 1) {
      StateLogger.instance.log('InheritedWidget', LogType.action, 'Redo state');
      setState(() {
        _currentIndex++;
        _counter = _counter.copyWith(count: _history[_currentIndex]);
        PostRepository.instance.saveCounter('inherited_widget', _counter.count);
      });
      StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void _scrub(int index) {
    StateLogger.instance.log('InheritedWidget', LogType.action, 'Scrub to history index $index');
    setState(() {
      _currentIndex = index;
      _counter = _counter.copyWith(count: _history[_currentIndex]);
      PostRepository.instance.saveCounter('inherited_widget', _counter.count);
    });
    StateLogger.instance.log('InheritedWidget', LogType.stateChange, 'Value: ${_counter.count}');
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
      history: _history,
      currentIndex: _currentIndex,
      undo: _undo,
      redo: _redo,
      scrub: _scrub,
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

class _CounterInherited extends InheritedWidget {
  /// The public data snapshot passed to all listening descendants.
  final CounterScopeData data;

  const _CounterInherited({
    required this.data,
    required super.child,
  });

  @override
  bool updateShouldNotify(_CounterInherited oldWidget) {
    return data.counter != oldWidget.data.counter ||
        data.currentIndex != oldWidget.data.currentIndex ||
        data.history != oldWidget.data.history;
  }
}

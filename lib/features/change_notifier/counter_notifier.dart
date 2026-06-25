// =============================================================================
// counter_notifier.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 3 — ChangeNotifier
//
// [ChangeNotifier] is Flutter's built-in reactive object. It maintains a list
// of listener callbacks and calls notifyListeners() when state changes.
// =============================================================================

import 'package:flutter/foundation.dart';
import '../../shared/models/counter_model.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

/// Reactive state holder for the counter.
class CounterNotifier extends ChangeNotifier {
  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------

  /// Internal mutable state. Private — only exposed via the getter below.
  CounterModel _counter = const CounterModel(label: 'ChangeNotifier counter');

  /// State history stack for time travel
  List<int> history = [0];
  int currentIndex = 0;

  // --------------------------------------------------------------------------
  // Hydration
  // --------------------------------------------------------------------------

  Future<void> loadState() async {
    final val = await PostRepository.instance.loadCounter('change_notifier');
    _counter = _counter.copyWith(count: val);
    history = [val];
    currentIndex = 0;
    notifyListeners();
  }

  void _updateHistory(int newValue) {
    history = history.sublist(0, currentIndex + 1);
    history.add(newValue);
    if (history.length > 20) {
      history.removeAt(0);
    }
    currentIndex = history.length - 1;
    PostRepository.instance.saveCounter('change_notifier', newValue);
  }

  // --------------------------------------------------------------------------
  // Public Getter
  // --------------------------------------------------------------------------

  /// Read-only access to the current [CounterModel].
  CounterModel get counter => _counter;

  // --------------------------------------------------------------------------
  // Mutation Methods — each calls notifyListeners() to trigger UI rebuilds
  // --------------------------------------------------------------------------

  /// Increments the counter by [step] (default 1) and notifies listeners.
  void increment({int step = 1}) {
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'Increment counter');
    _counter = _counter.increment(step: step);
    _updateHistory(_counter.count);
    notifyListeners();
    StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Decrements the counter by [step] (default 1) and notifies listeners.
  void decrement({int step = 1}) {
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'Decrement counter');
    _counter = _counter.decrement(step: step);
    _updateHistory(_counter.count);
    notifyListeners();
    StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Resets the counter to zero and notifies listeners.
  void reset() {
    if (_counter.isZero) return;
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'Reset counter');
    _counter = _counter.reset();
    _updateHistory(_counter.count);
    notifyListeners();
    StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'Value: ${_counter.count}');
  }

  // --------------------------------------------------------------------------
  // Time Travel Methods
  // --------------------------------------------------------------------------

  void undo() {
    if (currentIndex > 0) {
      StateLogger.instance.log('ChangeNotifier', LogType.action, 'Undo state');
      currentIndex--;
      _counter = _counter.copyWith(count: history[currentIndex]);
      PostRepository.instance.saveCounter('change_notifier', _counter.count);
      notifyListeners();
      StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void redo() {
    if (currentIndex < history.length - 1) {
      StateLogger.instance.log('ChangeNotifier', LogType.action, 'Redo state');
      currentIndex++;
      _counter = _counter.copyWith(count: history[currentIndex]);
      PostRepository.instance.saveCounter('change_notifier', _counter.count);
      notifyListeners();
      StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void scrub(int index) {
    StateLogger.instance.log('ChangeNotifier', LogType.action, 'Scrub to history index $index');
    currentIndex = index;
    _counter = _counter.copyWith(count: history[currentIndex]);
    PostRepository.instance.saveCounter('change_notifier', _counter.count);
    notifyListeners();
    StateLogger.instance.log('ChangeNotifier', LogType.stateChange, 'Value: ${_counter.count}');
  }



  @override
  String toString() => 'CounterNotifier($_counter)';
}

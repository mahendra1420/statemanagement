// =============================================================================
// counter_provider.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 5 — Provider (package:provider)
//
// Provider is a wrapper around InheritedWidget that makes it much easier to
// use and test.
// =============================================================================

import 'package:flutter/foundation.dart';
import '../../shared/models/counter_model.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// CounterProvider  (ChangeNotifier — the state model)
// ---------------------------------------------------------------------------

/// Reactive state model for the Provider technique.
class CounterProvider extends ChangeNotifier {
  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------

  /// Internal immutable counter snapshot. Always replaced, never mutated in-place.
  CounterModel _counter = const CounterModel(label: 'Provider counter');

  /// State history stack for time travel
  List<int> history = [0];
  int currentIndex = 0;

  // --------------------------------------------------------------------------
  // Hydration
  // --------------------------------------------------------------------------

  Future<void> loadState() async {
    final val = await PostRepository.instance.loadCounter('provider');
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
    PostRepository.instance.saveCounter('provider', newValue);
  }

  // --------------------------------------------------------------------------
  // Public Getter
  // --------------------------------------------------------------------------

  /// The current counter state. Read-only from outside this class.
  CounterModel get counter => _counter;

  // --------------------------------------------------------------------------
  // Mutations — each updates state and notifies the Provider widget tree
  // --------------------------------------------------------------------------

  /// Increments the counter by [step] and triggers a rebuild in listening widgets.
  void increment({int step = 1}) {
    StateLogger.instance.log('Provider', LogType.action, 'Increment counter');
    _counter = _counter.increment(step: step);
    _updateHistory(_counter.count);
    notifyListeners();
    StateLogger.instance.log('Provider', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Decrements the counter by [step] and triggers a rebuild in listening widgets.
  void decrement({int step = 1}) {
    StateLogger.instance.log('Provider', LogType.action, 'Decrement counter');
    _counter = _counter.decrement(step: step);
    _updateHistory(_counter.count);
    notifyListeners();
    StateLogger.instance.log('Provider', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Resets the counter to zero.
  void reset() {
    if (_counter.isZero) return;
    StateLogger.instance.log('Provider', LogType.action, 'Reset counter');
    _counter = _counter.reset();
    _updateHistory(_counter.count);
    notifyListeners();
    StateLogger.instance.log('Provider', LogType.stateChange, 'Value: ${_counter.count}');
  }

  // --------------------------------------------------------------------------
  // Time Travel Methods
  // --------------------------------------------------------------------------

  void undo() {
    if (currentIndex > 0) {
      StateLogger.instance.log('Provider', LogType.action, 'Undo state');
      currentIndex--;
      _counter = _counter.copyWith(count: history[currentIndex]);
      PostRepository.instance.saveCounter('provider', _counter.count);
      notifyListeners();
      StateLogger.instance.log('Provider', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void redo() {
    if (currentIndex < history.length - 1) {
      StateLogger.instance.log('Provider', LogType.action, 'Redo state');
      currentIndex++;
      _counter = _counter.copyWith(count: history[currentIndex]);
      PostRepository.instance.saveCounter('provider', _counter.count);
      notifyListeners();
      StateLogger.instance.log('Provider', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void scrub(int index) {
    StateLogger.instance.log('Provider', LogType.action, 'Scrub to history index $index');
    currentIndex = index;
    _counter = _counter.copyWith(count: history[currentIndex]);
    PostRepository.instance.saveCounter('provider', _counter.count);
    notifyListeners();
    StateLogger.instance.log('Provider', LogType.stateChange, 'Value: ${_counter.count}');
  }

  @override
  String toString() => 'CounterProvider($_counter)';
}

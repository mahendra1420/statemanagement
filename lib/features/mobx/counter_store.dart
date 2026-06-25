// =============================================================================
// counter_store.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 9 — MobX (package:mobx + flutter_mobx)
// =============================================================================

import 'package:mobx/mobx.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

part 'counter_store.g.dart';

// ignore_for_file: library_private_types_in_public_api
class CounterStore = _CounterStore with _$CounterStore;

abstract class _CounterStore with Store {
  // --------------------------------------------------------------------------
  // @observable — reactive state fields
  // --------------------------------------------------------------------------

  @observable
  int count = 0;

  @observable
  String lastAction = 'Initial';

  @observable
  List<int> history = [0];

  @observable
  int currentIndex = 0;

  // --------------------------------------------------------------------------
  // @computed — derived reactive values (cached, auto-updated)
  // --------------------------------------------------------------------------

  @computed
  bool get isZero => count == 0;

  @computed
  bool get isPositive => count > 0;

  // --------------------------------------------------------------------------
  // Hydration
  // --------------------------------------------------------------------------

  @action
  Future<void> loadState() async {
    final val = await PostRepository.instance.loadCounter('mobx');
    count = val;
    history = [val];
    currentIndex = 0;
  }

  void _updateHistory(int newValue) {
    history = history.sublist(0, currentIndex + 1);
    history.add(newValue);
    if (history.length > 20) {
      history.removeAt(0);
    }
    currentIndex = history.length - 1;
    PostRepository.instance.saveCounter('mobx', newValue);
  }

  // --------------------------------------------------------------------------
  // @action — mutation methods (batch notifications)
  // --------------------------------------------------------------------------

  /// Increments the counter.
  @action
  void increment({int step = 1}) {
    StateLogger.instance.log('MobX', LogType.action, 'Increment counter');
    count += step;
    lastAction = 'Incremented by $step';
    _updateHistory(count);
    StateLogger.instance.log('MobX', LogType.stateChange, 'Value: $count');
  }

  /// Decrements the counter.
  @action
  void decrement({int step = 1}) {
    StateLogger.instance.log('MobX', LogType.action, 'Decrement counter');
    count -= step;
    lastAction = 'Decremented by $step';
    _updateHistory(count);
    StateLogger.instance.log('MobX', LogType.stateChange, 'Value: $count');
  }

  /// Resets the counter to zero.
  @action
  void reset() {
    if (count == 0) return;
    StateLogger.instance.log('MobX', LogType.action, 'Reset counter');
    count = 0;
    lastAction = 'Reset';
    _updateHistory(0);
    StateLogger.instance.log('MobX', LogType.stateChange, 'Value: $count');
  }

  // --------------------------------------------------------------------------
  // Time Travel
  // --------------------------------------------------------------------------

  @action
  void undo() {
    if (currentIndex > 0) {
      StateLogger.instance.log('MobX', LogType.action, 'Undo state');
      currentIndex--;
      count = history[currentIndex];
      lastAction = 'Undo to $count';
      PostRepository.instance.saveCounter('mobx', count);
      StateLogger.instance.log('MobX', LogType.stateChange, 'Value: $count');
    }
  }

  @action
  void redo() {
    if (currentIndex < history.length - 1) {
      StateLogger.instance.log('MobX', LogType.action, 'Redo state');
      currentIndex++;
      count = history[currentIndex];
      lastAction = 'Redo to $count';
      PostRepository.instance.saveCounter('mobx', count);
      StateLogger.instance.log('MobX', LogType.stateChange, 'Value: $count');
    }
  }

  @action
  void scrub(int index) {
    StateLogger.instance.log('MobX', LogType.action, 'Scrub to history index $index');
    currentIndex = index;
    count = history[currentIndex];
    lastAction = 'Scrubbed to $count';
    PostRepository.instance.saveCounter('mobx', count);
    StateLogger.instance.log('MobX', LogType.stateChange, 'Value: $count');
  }
}

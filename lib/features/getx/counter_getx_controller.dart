// =============================================================================
// counter_getx_controller.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 8 — GetX (package:get)
// =============================================================================

import 'package:get/get.dart';
import '../../shared/models/counter_model.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// CounterGetxController
// ---------------------------------------------------------------------------

/// GetX reactive controller for the counter.
class CounterGetxController extends GetxController {
  // --------------------------------------------------------------------------
  // Reactive State  (Rx<T> observables)
  // --------------------------------------------------------------------------

  /// The counter model, wrapped in an observable using .obs extension.
  final counter = Rx<CounterModel>(const CounterModel(label: 'GetX counter'));

  /// State history stack for time travel scrubbing.
  final history = <int>[0].obs;
  final currentIndex = 0.obs;

  // --------------------------------------------------------------------------
  // Derived Observables
  // --------------------------------------------------------------------------

  /// The raw integer count, derived reactively.
  int get count => counter.value.count;

  // --------------------------------------------------------------------------
  // Hydration
  // --------------------------------------------------------------------------

  @override
  void onInit() {
    super.onInit();
    _loadState();
  }

  Future<void> _loadState() async {
    final val = await PostRepository.instance.loadCounter('getx');
    counter.value = counter.value.copyWith(count: val);
    history.value = [val];
    currentIndex.value = 0;
  }

  void _updateHistory(int newValue) {
    history.value = history.sublist(0, currentIndex.value + 1);
    history.add(newValue);
    if (history.length > 20) {
      history.removeAt(0);
    }
    currentIndex.value = history.length - 1;
    PostRepository.instance.saveCounter('getx', newValue);
  }

  // --------------------------------------------------------------------------
  // Mutations — update the Rx value to trigger Obx rebuilds
  // --------------------------------------------------------------------------

  /// Increments the counter. Assigning .value notifies all Obx listeners.
  void increment({int step = 1}) {
    StateLogger.instance.log('GetX', LogType.action, 'Increment counter');
    counter.value = counter.value.increment(step: step);
    _updateHistory(counter.value.count);
    StateLogger.instance.log('GetX', LogType.stateChange, 'Value: ${counter.value.count}');
  }

  /// Decrements the counter.
  void decrement({int step = 1}) {
    StateLogger.instance.log('GetX', LogType.action, 'Decrement counter');
    counter.value = counter.value.decrement(step: step);
    _updateHistory(counter.value.count);
    StateLogger.instance.log('GetX', LogType.stateChange, 'Value: ${counter.value.count}');
  }

  /// Resets the counter.
  void reset() {
    if (counter.value.isZero) return;
    StateLogger.instance.log('GetX', LogType.action, 'Reset counter');
    counter.value = counter.value.reset();
    _updateHistory(counter.value.count);
    StateLogger.instance.log('GetX', LogType.stateChange, 'Value: ${counter.value.count}');
  }

  // --------------------------------------------------------------------------
  // Time Travel
  // --------------------------------------------------------------------------

  void undo() {
    if (currentIndex.value > 0) {
      StateLogger.instance.log('GetX', LogType.action, 'Undo state');
      currentIndex.value--;
      final nextCount = history[currentIndex.value];
      counter.value = counter.value.copyWith(count: nextCount);
      PostRepository.instance.saveCounter('getx', nextCount);
      StateLogger.instance.log('GetX', LogType.stateChange, 'Value: $nextCount');
    }
  }

  void redo() {
    if (currentIndex.value < history.length - 1) {
      StateLogger.instance.log('GetX', LogType.action, 'Redo state');
      currentIndex.value++;
      final nextCount = history[currentIndex.value];
      counter.value = counter.value.copyWith(count: nextCount);
      PostRepository.instance.saveCounter('getx', nextCount);
      StateLogger.instance.log('GetX', LogType.stateChange, 'Value: $nextCount');
    }
  }

  void scrub(int index) {
    StateLogger.instance.log('GetX', LogType.action, 'Scrub to history index $index');
    currentIndex.value = index;
    final nextCount = history[currentIndex.value];
    counter.value = counter.value.copyWith(count: nextCount);
    PostRepository.instance.saveCounter('getx', nextCount);
    StateLogger.instance.log('GetX', LogType.stateChange, 'Value: $nextCount');
  }


}

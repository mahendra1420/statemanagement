// =============================================================================
// counter_riverpod_notifier.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 7 — Riverpod (package:flutter_riverpod)
//
// Riverpod is a complete rewrite of Provider by the same author.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/counter_model.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

/// State representation for the Riverpod counter including time-travel history.
class RiverpodCounterState {
  final CounterModel counter;
  final List<int> history;
  final int currentIndex;

  const RiverpodCounterState({
    required this.counter,
    this.history = const [0],
    this.currentIndex = 0,
  });

  RiverpodCounterState copyWith({
    CounterModel? counter,
    List<int>? history,
    int? currentIndex,
  }) {
    return RiverpodCounterState(
      counter: counter ?? this.counter,
      history: history ?? this.history,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }
}

// ---------------------------------------------------------------------------
// CounterNotifierRiverpod  (Notifier subclass — the state logic)
// ---------------------------------------------------------------------------

/// The Riverpod [Notifier] that owns and mutates the counter state.
class CounterNotifierRiverpod extends Notifier<RiverpodCounterState> {
  @override
  RiverpodCounterState build() {
    return const RiverpodCounterState(
      counter: CounterModel(label: 'Riverpod counter'),
    );
  }

  // --------------------------------------------------------------------------
  // Hydration
  // --------------------------------------------------------------------------

  Future<void> loadState() async {
    final val = await PostRepository.instance.loadCounter('riverpod');
    state = RiverpodCounterState(
      counter: state.counter.copyWith(count: val),
      history: [val],
      currentIndex: 0,
    );
  }

  void _updateHistory(int newValue) {
    final historyList = List<int>.from(state.history.sublist(0, state.currentIndex + 1));
    historyList.add(newValue);
    if (historyList.length > 20) {
      historyList.removeAt(0);
    }
    state = state.copyWith(
      counter: state.counter.copyWith(count: newValue),
      history: historyList,
      currentIndex: historyList.length - 1,
    );
    PostRepository.instance.saveCounter('riverpod', newValue);
  }

  // --------------------------------------------------------------------------
  // Mutations — assign to [state] to trigger UI rebuilds
  // --------------------------------------------------------------------------

  /// Increments the counter.
  void increment({int step = 1}) {
    StateLogger.instance.log('Riverpod', LogType.action, 'Increment counter');
    final nextVal = state.counter.count + step;
    _updateHistory(nextVal);
    StateLogger.instance.log('Riverpod', LogType.stateChange, 'Value: $nextVal');
  }

  /// Decrements the counter.
  void decrement({int step = 1}) {
    StateLogger.instance.log('Riverpod', LogType.action, 'Decrement counter');
    final nextVal = state.counter.count - step;
    _updateHistory(nextVal);
    StateLogger.instance.log('Riverpod', LogType.stateChange, 'Value: $nextVal');
  }

  /// Resets the counter to zero.
  void reset() {
    if (state.counter.count == 0) return;
    StateLogger.instance.log('Riverpod', LogType.action, 'Reset counter');
    _updateHistory(0);
    StateLogger.instance.log('Riverpod', LogType.stateChange, 'Value: 0');
  }

  // --------------------------------------------------------------------------
  // Time Travel
  // --------------------------------------------------------------------------

  void undo() {
    if (state.currentIndex > 0) {
      StateLogger.instance.log('Riverpod', LogType.action, 'Undo state');
      final nextIndex = state.currentIndex - 1;
      final nextCount = state.history[nextIndex];
      state = state.copyWith(
        counter: state.counter.copyWith(count: nextCount),
        currentIndex: nextIndex,
      );
      PostRepository.instance.saveCounter('riverpod', nextCount);
      StateLogger.instance.log('Riverpod', LogType.stateChange, 'Value: $nextCount');
    }
  }

  void redo() {
    if (state.currentIndex < state.history.length - 1) {
      StateLogger.instance.log('Riverpod', LogType.action, 'Redo state');
      final nextIndex = state.currentIndex + 1;
      final nextCount = state.history[nextIndex];
      state = state.copyWith(
        counter: state.counter.copyWith(count: nextCount),
        currentIndex: nextIndex,
      );
      PostRepository.instance.saveCounter('riverpod', nextCount);
      StateLogger.instance.log('Riverpod', LogType.stateChange, 'Value: $nextCount');
    }
  }

  void scrub(int index) {
    StateLogger.instance.log('Riverpod', LogType.action, 'Scrub to history index $index');
    final nextCount = state.history[index];
    state = state.copyWith(
      counter: state.counter.copyWith(count: nextCount),
      currentIndex: index,
    );
    PostRepository.instance.saveCounter('riverpod', nextCount);
    StateLogger.instance.log('Riverpod', LogType.stateChange, 'Value: $nextCount');
  }
}

// ---------------------------------------------------------------------------
// counterProvider — the global provider definition
// ---------------------------------------------------------------------------

/// The [NotifierProvider] that exposes [CounterNotifierRiverpod].
final counterRiverpodProvider =
    NotifierProvider<CounterNotifierRiverpod, RiverpodCounterState>(
  CounterNotifierRiverpod.new,
);

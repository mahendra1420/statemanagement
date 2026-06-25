// =============================================================================
// counter_bloc.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 6 — BLoC (Business Logic Component)
// =============================================================================

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

part 'counter_event.dart';
part 'counter_state.dart';

// ---------------------------------------------------------------------------
// CounterBloc
// ---------------------------------------------------------------------------

/// The BLoC that converts [CounterEvent]s into [CounterState]s.
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  CounterBloc() : super(const CounterState()) {
    on<CounterIncremented>(_onIncremented);
    on<CounterDecremented>(_onDecremented);
    on<CounterReset>(_onReset);
    on<CounterLoadHydrated>(_onLoadHydrated);
    on<CounterUndo>(_onUndo);
    on<CounterRedo>(_onRedo);
    on<CounterScrub>(_onScrub);
  }

  // --------------------------------------------------------------------------
  // Event Handlers
  // --------------------------------------------------------------------------

  Future<void> _onLoadHydrated(
    CounterLoadHydrated event,
    Emitter<CounterState> emit,
  ) async {
    final val = await PostRepository.instance.loadCounter('bloc');
    emit(CounterState(
      count: val,
      lastAction: 'Hydrated',
      history: [val],
      currentIndex: 0,
    ));
  }

  void _updateHistory(int newValue, String lastAction, Emitter<CounterState> emit) {
    final historyList = List<int>.from(state.history.sublist(0, state.currentIndex + 1));
    historyList.add(newValue);
    if (historyList.length > 20) {
      historyList.removeAt(0);
    }
    final nextIndex = historyList.length - 1;
    emit(state.copyWith(
      count: newValue,
      lastAction: lastAction,
      history: historyList,
      currentIndex: nextIndex,
    ));
    PostRepository.instance.saveCounter('bloc', newValue);
  }

  void _onIncremented(
    CounterIncremented event,
    Emitter<CounterState> emit,
  ) {
    StateLogger.instance.log('bloc', LogType.action, 'Increment counter');
    final nextVal = state.count + event.step;
    _updateHistory(nextVal, 'Incremented by ${event.step}', emit);
    StateLogger.instance.log('bloc', LogType.stateChange, 'Value: $nextVal');
  }

  void _onDecremented(
    CounterDecremented event,
    Emitter<CounterState> emit,
  ) {
    StateLogger.instance.log('bloc', LogType.action, 'Decrement counter');
    final nextVal = state.count - event.step;
    _updateHistory(nextVal, 'Decremented by ${event.step}', emit);
    StateLogger.instance.log('bloc', LogType.stateChange, 'Value: $nextVal');
  }

  void _onReset(
    CounterReset event,
    Emitter<CounterState> emit,
  ) {
    if (state.count == 0) return;
    StateLogger.instance.log('bloc', LogType.action, 'Reset counter');
    _updateHistory(0, 'Reset', emit);
    StateLogger.instance.log('bloc', LogType.stateChange, 'Value: 0');
  }

  void _onUndo(
    CounterUndo event,
    Emitter<CounterState> emit,
  ) {
    if (state.currentIndex > 0) {
      StateLogger.instance.log('bloc', LogType.action, 'Undo state');
      final nextIndex = state.currentIndex - 1;
      final nextCount = state.history[nextIndex];
      emit(state.copyWith(
        count: nextCount,
        lastAction: 'Undo to $nextCount',
        currentIndex: nextIndex,
      ));
      PostRepository.instance.saveCounter('bloc', nextCount);
      StateLogger.instance.log('bloc', LogType.stateChange, 'Value: $nextCount');
    }
  }

  void _onRedo(
    CounterRedo event,
    Emitter<CounterState> emit,
  ) {
    if (state.currentIndex < state.history.length - 1) {
      StateLogger.instance.log('bloc', LogType.action, 'Redo state');
      final nextIndex = state.currentIndex + 1;
      final nextCount = state.history[nextIndex];
      emit(state.copyWith(
        count: nextCount,
        lastAction: 'Redo to $nextCount',
        currentIndex: nextIndex,
      ));
      PostRepository.instance.saveCounter('bloc', nextCount);
      StateLogger.instance.log('bloc', LogType.stateChange, 'Value: $nextCount');
    }
  }

  void _onScrub(
    CounterScrub event,
    Emitter<CounterState> emit,
  ) {
    StateLogger.instance.log('bloc', LogType.action, 'Scrub to history index ${event.index}');
    final nextCount = state.history[event.index];
    emit(state.copyWith(
      count: nextCount,
      lastAction: 'Scrubbed to $nextCount',
      currentIndex: event.index,
    ));
    PostRepository.instance.saveCounter('bloc', nextCount);
    StateLogger.instance.log('bloc', LogType.stateChange, 'Value: $nextCount');
  }
}

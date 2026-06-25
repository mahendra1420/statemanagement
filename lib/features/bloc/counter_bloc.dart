// =============================================================================
// counter_bloc.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 6 — BLoC (Business Logic Component)
// package: flutter_bloc (https://pub.dev/packages/flutter_bloc)
//
// BLoC is an architecture pattern that enforces strict separation:
//
//   UI         →  dispatches Events  →  BLoC
//   BLoC       →  emits    States   →  UI rebuilds
//
// Flow:
//   1. UI calls bloc.add(CounterIncremented())
//   2. BLoC receives the event in the on<Event> handler
//   3. BLoC calls emit(newState) to push a new state
//   4. BlocBuilder detects the new state and rebuilds
//
// Key classes:
//   • [Bloc<Event, State>]  — maps events to states using on<E> handlers
//   • [Cubit<State>]        — simplified BLoC without events (just methods)
//   • [BlocBuilder]         — rebuilds UI when state changes
//   • [BlocListener]        — side effects (navigation, snackbar) on state change
//   • [BlocConsumer]        — combination of Builder + Listener
//
// This file uses the `part` directive to keep Event and State in separate files
// while sharing the same library scope (needed for `part of` to work).
// =============================================================================

import 'package:bloc/bloc.dart';

// Pull in event and state files as parts of this library.
// This is the standard BLoC file organisation pattern.
part 'counter_event.dart';
part 'counter_state.dart';

// ---------------------------------------------------------------------------
// CounterBloc
// ---------------------------------------------------------------------------

/// The BLoC that converts [CounterEvent]s into [CounterState]s.
///
/// All business logic lives here — the UI only dispatches events and
/// reads states. The BLoC has no knowledge of widgets or BuildContext.
///
/// Lifecycle:
///   • Created via [BlocProvider].
///   • Disposed automatically when the [BlocProvider] is removed from tree.
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  // --------------------------------------------------------------------------
  // Constructor — register event handlers in initializer
  // --------------------------------------------------------------------------

  /// Creates a [CounterBloc] starting with [CounterState] defaults (count: 0).
  ///
  /// Each [on<EventType>] registers a handler function that is called when
  /// an event of that type is added. Handlers receive the event + an [Emitter]
  /// used to emit new states.
  CounterBloc() : super(const CounterState()) {
    // Handler for CounterIncremented event
    on<CounterIncremented>(_onIncremented);

    // Handler for CounterDecremented event
    on<CounterDecremented>(_onDecremented);

    // Handler for CounterReset event
    on<CounterReset>(_onReset);
  }

  // --------------------------------------------------------------------------
  // Event Handlers (private — UI never calls these directly)
  // --------------------------------------------------------------------------

  /// Handles [CounterIncremented] — emits a new state with count + step.
  ///
  /// [emit] pushes the new state to the stream. BlocBuilder will detect it
  /// and rebuild because CounterState.== checks the count value.
  void _onIncremented(
    CounterIncremented event,
    Emitter<CounterState> emit,
  ) {
    emit(state.copyWith(
      count: state.count + event.step,
      lastAction: 'Incremented by ${event.step}',
    ));
  }

  /// Handles [CounterDecremented] — emits a new state with count − step.
  void _onDecremented(
    CounterDecremented event,
    Emitter<CounterState> emit,
  ) {
    emit(state.copyWith(
      count: state.count - event.step,
      lastAction: 'Decremented by ${event.step}',
    ));
  }

  /// Handles [CounterReset] — emits a reset state.
  void _onReset(
    CounterReset event,
    Emitter<CounterState> emit,
  ) {
    // Guard: only emit if we're not already at zero (avoids duplicate states)
    if (state.count == 0) return;
    emit(state.copyWith(count: 0, lastAction: 'Reset'));
  }
}

// =============================================================================
// bloc_observer.dart
// -----------------------------------------------------------------------------
// Global BLoC Observer for capturing state transitions.
//
// Automatically intercepts every event, state transition, and error across
// all BLoC instances (CounterBloc and PostsApiBloc) and sends them to StateLogger.
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/services/state_logger.dart';

class GlobalBlocObserver extends BlocObserver {
  const GlobalBlocObserver();

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    // Log the event dispatch
    StateLogger.instance.log(
      'BLoC',
      LogType.action,
      'Event: $event dispatched to ${bloc.runtimeType}',
    );
  }

  @override
  void onTransition(
      Bloc<dynamic, dynamic> bloc, Transition<dynamic, dynamic> transition) {
    super.onTransition(bloc, transition);
    // Log the transition state shift
    StateLogger.instance.log(
      'BLoC',
      LogType.stateChange,
      'Transition: ${transition.currentState.runtimeType} -> ${transition.nextState.runtimeType}\n'
      'Value: ${transition.nextState}',
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    // Log any errors captured in the streams
    StateLogger.instance.log(
      'BLoC',
      LogType.error,
      'Error in ${bloc.runtimeType}: $error',
    );
  }
}

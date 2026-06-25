// =============================================================================
// redux_middleware.dart
// -----------------------------------------------------------------------------
// Redux Middleware for capturing dispatched actions and state updates.
// =============================================================================

import 'package:redux/redux.dart';
import 'redux_state.dart';
import 'counter_actions.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

/// Redux logging middleware that captures dispatched actions and resulting states.
void reduxLoggingMiddleware(
  Store<AppState> store,
  dynamic action,
  NextDispatcher next,
) {
  // 1. Log the incoming action
  StateLogger.instance.log(
    'Redux',
    LogType.action,
    'Action dispatched: ${action.runtimeType}\n'
    'Payload: $action',
  );

  // 2. Pass action along to the next dispatcher / reducer
  next(action);

  // 3. Log the resulting state snapshot
  StateLogger.instance.log(
    'Redux',
    LogType.stateChange,
    'State updated:\n'
    'Value: ${store.state}',
  );
}

/// Redux persistence middleware to save counter values to SharedPreferences.
void reduxCounterPersistenceMiddleware(
  Store<AppState> store,
  dynamic action,
  NextDispatcher next,
) {
  next(action);

  if (action is IncrementAction ||
      action is DecrementAction ||
      action is ResetAction ||
      action is UndoAction ||
      action is RedoAction ||
      action is ScrubAction) {
    PostRepository.instance.saveCounter('redux', store.state.count);
  }
}

// =============================================================================
// riverpod_observer.dart
// -----------------------------------------------------------------------------
// Global Riverpod Observer for capturing provider state transitions.
//
// Automatically intercepts updates on any Riverpod providers and sends
// the logs containing the name, old state, and new state values to StateLogger.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/services/state_logger.dart';

final class GlobalProviderObserver extends ProviderObserver {
  const GlobalProviderObserver();

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    super.didUpdateProvider(context, previousValue, newValue);
    final provider = context.provider;
    final name = provider.name ?? provider.runtimeType.toString();
    
    StateLogger.instance.log(
      'Riverpod',
      LogType.stateChange,
      'Provider ($name) updated:\n'
      'Value: $newValue',
    );
  }
}

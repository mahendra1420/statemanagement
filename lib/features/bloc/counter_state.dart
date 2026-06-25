// =============================================================================
// counter_state.dart
// -----------------------------------------------------------------------------
// BLoC STATE — Technique 6: BLoC (Business Logic Component)
// =============================================================================

part of 'counter_bloc.dart';

/// Represents the entire state of the counter feature.
final class CounterState {
  final int count;
  final String lastAction;
  final List<int> history;
  final int currentIndex;

  const CounterState({
    this.count = 0,
    this.lastAction = 'Initial',
    this.history = const [0],
    this.currentIndex = 0,
  });

  CounterState copyWith({
    int? count,
    String? lastAction,
    List<int>? history,
    int? currentIndex,
  }) {
    return CounterState(
      count: count ?? this.count,
      lastAction: lastAction ?? this.lastAction,
      history: history ?? this.history,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CounterState &&
        other.count == count &&
        other.lastAction == lastAction &&
        other.currentIndex == currentIndex &&
        listEquals(other.history, history);
  }

  @override
  int get hashCode => Object.hash(
        count,
        lastAction,
        currentIndex,
        Object.hashAll(history),
      );

  @override
  String toString() => 'CounterState(count: $count, lastAction: $lastAction, currentIndex: $currentIndex)';
}

// =============================================================================
// counter_store.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 9 — MobX (package:mobx + flutter_mobx)
//
// MobX is a transparent reactive programming library inspired by React's MobX.
// Core concepts:
//
//   @observable   — reactive state; tracked automatically when read inside reactions
//   @action       — wraps mutation methods; batches notifications
//   @computed     — derived values that auto-recompute when observables change
//   Observer      — Flutter widget that rebuilds when observables inside it change
//
// Normally MobX uses code generation (mobx_codegen + build_runner) to
// reduce boilerplate. The generated file (*.g.dart) implements the reactive
// plumbing. Run: dart run build_runner build --delete-conflicting-outputs
//
// This file uses the MANUAL (non-generated) API via Observable<T> and
// Action to demonstrate the concepts without requiring a build step.
// In real projects, always use annotations + code gen for cleaner code.
// =============================================================================

import 'package:mobx/mobx.dart';

// The generated part file (created by mobx_codegen).
// Run: dart run build_runner build --delete-conflicting-outputs
part 'counter_store.g.dart';

// ---------------------------------------------------------------------------
// CounterStore
// ---------------------------------------------------------------------------

/// MobX store for the counter feature.
///
/// Uses the `Store` mixin (injected by code generation via the `_CounterStore`
/// abstract base). In the annotated style:
///   • @observable fields become tracked reactive values.
///   • @action methods batch mutations into a single notification.
///   • @computed getters auto-recompute when dependencies change.
///
/// The generated `_CounterStore` mixin (in counter_store.g.dart) provides
/// the reactive infrastructure. Our class mixes it in via `with _$CounterStore`.
class CounterStore = _CounterStore with _$CounterStore;

// ignore_for_file: library_private_types_in_public_api
abstract class _CounterStore with Store {
  // --------------------------------------------------------------------------
  // @observable — reactive state fields
  // --------------------------------------------------------------------------

  /// The current count. MobX tracks reads of this field inside reactions/Observer.
  @observable
  int count = 0;

  /// Label tracking the last mutation for display purposes.
  @observable
  String lastAction = 'Initial';

  // --------------------------------------------------------------------------
  // @computed — derived reactive values (cached, auto-updated)
  // --------------------------------------------------------------------------

  /// True when count is zero. Recomputes only when [count] changes.
  @computed
  bool get isZero => count == 0;

  /// True when count is positive.
  @computed
  bool get isPositive => count > 0;

  // --------------------------------------------------------------------------
  // @action — mutation methods (batch notifications)
  // --------------------------------------------------------------------------

  /// Increments the counter.
  ///
  /// @action ensures that if you mutate multiple @observable fields,
  /// MobX batches the notifications and only triggers ONE reaction cycle.
  @action
  void increment({int step = 1}) {
    count += step;
    lastAction = 'Incremented by $step';
  }

  /// Decrements the counter.
  @action
  void decrement({int step = 1}) {
    count -= step;
    lastAction = 'Decremented by $step';
  }

  /// Resets the counter to zero.
  @action
  void reset() {
    if (count == 0) return;
    count = 0;
    lastAction = 'Reset';
  }
}

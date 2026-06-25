// =============================================================================
// counter_getx_controller.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 8 — GetX (package:get)
//
// GetX is an all-in-one Flutter package combining:
//   • State management   — GetxController + Obx/GetBuilder
//   • Route management   — Get.to(), Get.back(), Get.named()
//   • Dependency injection — Get.put(), Get.find(), Get.lazyPut()
//
// State management approaches in GetX:
//   1. Reactive (Rx) — uses Rx<T> observables + Obx() widget.
//      State changes are detected automatically via == comparison.
//      Workers (ever, once, interval, debounce) can react to changes.
//
//   2. Simple (GetBuilder) — like setState but smarter.
//      Calls update() manually, rebuilds only tagged GetBuilder widgets.
//
// This demo uses the REACTIVE approach (most common).
//
// How it works:
//   1. Extend [GetxController].
//   2. Declare fields as Rx<T>: var count = 0.obs (or RxInt(0)).
//   3. Read .value to get/set; GetX tracks reads automatically.
//   4. Wrap UI in Obx(() => Text('${count.value}')) — auto-rebuild.
//   5. Inject via Get.put(MyController()) and find via Get.find().
// =============================================================================

import 'package:get/get.dart';
import '../../shared/models/counter_model.dart';

// ---------------------------------------------------------------------------
// CounterGetxController
// ---------------------------------------------------------------------------

/// GetX reactive controller for the counter.
///
/// [GetxController] provides lifecycle hooks:
///   • onInit()   — called when first Get.put / Get.find
///   • onReady()  — called after the first frame
///   • onClose()  — called when disposed (analogous to dispose())
class CounterGetxController extends GetxController {
  // --------------------------------------------------------------------------
  // Reactive State  (Rx<T> observables)
  // --------------------------------------------------------------------------

  /// The counter model, wrapped in an observable using .obs extension.
  ///
  /// `.obs` creates an `Rx<CounterModel>` — GetX tracks reads of this
  /// observable and automatically notifies [Obx] widgets when it changes.
  ///
  /// Alternative: `Rx<CounterModel>(const CounterModel())` is equivalent.
  final counter = Rx<CounterModel>(const CounterModel(label: 'GetX counter'));

  // --------------------------------------------------------------------------
  // Derived Observables
  // --------------------------------------------------------------------------

  /// The raw integer count, derived reactively.
  /// Any Obx that reads this auto-rebuilds when counter changes.
  int get count => counter.value.count;

  // --------------------------------------------------------------------------
  // Mutations — update the Rx value to trigger Obx rebuilds
  // --------------------------------------------------------------------------

  /// Increments the counter. Assigning .value notifies all Obx listeners.
  void increment({int step = 1}) {
    // Updating .value triggers GetX's reactive system.
    counter.value = counter.value.increment(step: step);
  }

  /// Decrements the counter.
  void decrement({int step = 1}) {
    counter.value = counter.value.decrement(step: step);
  }

  /// Resets the counter.
  void reset() {
    if (counter.value.isZero) return;
    counter.value = counter.value.reset();
  }

  // --------------------------------------------------------------------------
  // GetX Lifecycle hooks
  // --------------------------------------------------------------------------

  // onInit() — override this to set up GetX Workers, e.g.:
  //   ever(counter, (_) => print('Counter changed!'));
  //   debounce(counter, (_) => save(), time: const Duration(seconds: 1));
  // We leave it un-overridden here since we have no setup to do.

  @override
  void onClose() {
    // Clean up resources here (streams, timers, etc.)
    super.onClose();
  }
}

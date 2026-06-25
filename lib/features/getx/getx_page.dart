// =============================================================================
// getx_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 8 — GetX — UI Layer
//
// GetX UI patterns:
//
//  INJECTION (put the controller in the tree):
//   final ctrl = Get.put(CounterGetxController())
//   or use GetPage routes with binding for automatic lifecycle
//
//  REACTIVE REBUILD:
//   Obx(() => Text('${ctrl.count}'))
//   — Obx automatically tracks which Rx values are read inside the closure
//   — Rebuilds ONLY when those Rx values change
//
//  FIND EXISTING INSTANCE:
//   final ctrl = Get.find<CounterGetxController>()
//   — Works from any widget or class without context
//
//  ALTERNATIVES:
//   GetBuilder<T>(builder: (ctrl) => ...) — simple state (update() based)
//   GetX<T>(builder: (ctrl) => ...)       — reactive (like Obx but typed)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'counter_getx_controller.dart';

// ---------------------------------------------------------------------------
// GetxPage
// ---------------------------------------------------------------------------

/// Demonstrates GetX reactive state with [Get.put] and [Obx].
class GetxPage extends StatelessWidget {
  const GetxPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get.put() — registers the controller in GetX's DI system.
    // If already registered, Get.put() returns the existing instance.
    // GetX auto-disposes when the widget is removed (if permanent: false).
    final ctrl = Get.put(CounterGetxController());

    return Scaffold(
      appBar: AppBar(title: const Text('GetX')),
      drawer: const NavDrawer(currentRoute: '/getx'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GetxInfoBanner(),

            // Obx — the reactive rebuilder. Takes a builder closure.
            // GetX tracks ALL Rx reads inside the closure and rebuilds
            // this widget whenever any of them change.
            Obx(() => TechniqueCard(
                  count: ctrl.count,        // reads ctrl.counter.value.count
                  gradientStart: AppColors.getxStart,
                  gradientEnd: AppColors.getxEnd,
                  techniqueName: 'GetX',
                  description:
                      'Obx() auto-tracks Rx reads inside the closure.\n'
                      'No boilerplate — just read .value and rebuild happens.',
                  onIncrement: ctrl.increment,
                  onDecrement: ctrl.decrement,
                  onReset: ctrl.reset,
                )),

            _GetxWorkersPanel(ctrl: ctrl),
            _GetxCodePanel(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _GetxWorkersPanel (private)
// ---------------------------------------------------------------------------

/// Shows GetX "workers" — reactive side-effect helpers.
/// Workers let you respond to Rx changes without rebuilding UI.
class _GetxWorkersPanel extends StatelessWidget {
  final CounterGetxController ctrl;

  const _GetxWorkersPanel({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = ctrl.count;
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.getxStart.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: AppColors.getxStart.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.flash_on_rounded, color: AppColors.getxStart, size: 20),
              const SizedBox(width: 8),
              Text('GetX DI — Get.find() from anywhere',
                  style: TextStyle(
                      color: AppColors.getxStart,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ]),
            const SizedBox(height: 10),
            Text(
              'Current count: $count\n'
              'Get.find<CounterGetxController>() works globally — '
              'no BuildContext required. Perfect for non-widget classes.',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      );
    });
  }
}

// ---------------------------------------------------------------------------
// _GetxInfoBanner (private)
// ---------------------------------------------------------------------------

class _GetxInfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.getxStart.withValues(alpha: 0.15),
            AppColors.getxEnd.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.getxStart.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: techniqueGradient(AppColors.getxStart, AppColors.getxEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.flash_on_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GetX', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'All-in-one: state + DI + navigation. '
                  'Reactive Rx observables rebuild Obx() widgets automatically. '
                  'Get.find() retrieves controllers without BuildContext.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _GetxCodePanel (private)
// ---------------------------------------------------------------------------

class _GetxCodePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0C12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            ...['#FF5F57', '#FFBD2E', '#28C840'].map(
              (hex) => Container(
                width: 12, height: 12,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: Color(int.parse('0xFF${hex.substring(1)}')),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('Example Code', style: Theme.of(context).textTheme.labelSmall),
          ]),
          const SizedBox(height: 16),
          const Text(
            '''// 1. Controller with Rx observables
class CounterCtrl extends GetxController {
  final count = 0.obs;           // RxInt
  void increment() => count++;   // auto-notifies
}

// 2. Inject (anywhere in widget or initState)
final ctrl = Get.put(CounterCtrl());

// 3. Reactive rebuild with Obx
Obx(() => Text('\${ctrl.count}'))

// 4. Find from anywhere (no context needed!)
Get.find<CounterCtrl>().increment()

// 5. Workers — reactive side effects
ever(ctrl.count, (val) => print('Changed: \$val'));
debounce(ctrl.count, (_) => save(), time: 1.seconds);''',
            style: TextStyle(
              fontFamily: 'monospace',
              color: Color(0xFF89DDFF),
              fontSize: 12,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

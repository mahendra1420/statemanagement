// =============================================================================
// inherited_widget_page.dart
// -----------------------------------------------------------------------------
// The UI page that demonstrates the InheritedWidget technique.
//
// Key demonstration:
//   • [CounterScope] (the StatefulWidget owner) wraps the entire page body.
//   • The buttons and counter display are in SEPARATE child widgets.
//   • Neither child receives the counter through constructor arguments.
//   • Both call CounterScope.of(context) — demonstrating how InheritedWidget
//     "teleports" data through the widget tree.
//   • When the counter changes, ONLY the widgets that called
//     dependOnInheritedWidgetOfExactType (via CounterScope.of) rebuild.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import 'counter_inherited_widget.dart';

// ---------------------------------------------------------------------------
// InheritedWidgetPage
// ---------------------------------------------------------------------------

/// Demonstration of the [InheritedWidget] state pattern.
///
/// This widget itself is stateless — all state lives inside [CounterScope].
class InheritedWidgetPage extends StatelessWidget {
  const InheritedWidgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('InheritedWidget')),
      drawer: const NavDrawer(currentRoute: '/inherited-widget'),
      body: CounterScope(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // -- Info banner -----------------------------------------------
                    _InheritedInfoBanner(),

                    // -- The counter card (reads from CounterScope) ----------------
                    _CounterDisplay(),

                    // -- Proof of propagation: a separate child widget -------------
                    _TreeProofWidget(),

                    // -- Code panel ------------------------------------------------
                    _InheritedCodePanel(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Builder(
              builder: (context) {
                final scope = CounterScope.of(context);
                return TimeTravelConsole(
                  history: scope.history,
                  currentIndex: scope.currentIndex,
                  canUndo: scope.currentIndex > 0,
                  canRedo: scope.currentIndex < scope.history.length - 1,
                  onUndo: scope.undo,
                  onRedo: scope.redo,
                  onIndexChanged: scope.scrub,
                  gradientStart: AppColors.inheritedStart,
                  gradientEnd: AppColors.inheritedEnd,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _CounterDisplay (private — consumes CounterScope)
// ---------------------------------------------------------------------------

/// Reads the counter from [CounterScope] and renders the [TechniqueCard].
class _CounterDisplay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scope = CounterScope.of(context);

    return RebuildVisualizer(
      label: 'InheritedWidget Card',
      child: TechniqueCard(
        count: scope.counter.count,
        gradientStart: AppColors.inheritedStart,
        gradientEnd: AppColors.inheritedEnd,
        techniqueName: 'InheritedWidget',
        description:
            'No constructor drilling! This card accesses the counter\n'
            'directly from the widget tree via CounterScope.of(context).',
        onIncrement: scope.increment,
        onDecrement: scope.decrement,
        onReset: scope.reset,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _TreeProofWidget (private — also reads CounterScope independently)
// ---------------------------------------------------------------------------

class _TreeProofWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scope = CounterScope.of(context);
    final count = scope.counter.count;

    return RebuildVisualizer(
      label: 'Inherited Sibling',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.inheritedStart.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.inheritedStart.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.device_hub_rounded,
                color: AppColors.inheritedStart, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '↑ Separate sibling widget — also subscribed!',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'It reads the same counter ($count) from '
                    'CounterScope.of(context) without receiving any props.',
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _InheritedInfoBanner (private)
// ---------------------------------------------------------------------------

class _InheritedInfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.inheritedStart.withOpacity(0.15),
            AppColors.inheritedEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppColors.inheritedStart.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: techniqueGradient(
                  AppColors.inheritedStart, AppColors.inheritedEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_tree_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('InheritedWidget', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Data flows DOWN the tree without prop drilling. '
                  'Descendants subscribe via context.dependOnInheritedWidgetOfExactType. '
                  'Provider is built on this exact mechanism.',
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
// _InheritedCodePanel (private)
// ---------------------------------------------------------------------------

class _InheritedCodePanel extends StatelessWidget {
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
          Row(
            children: [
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
              Text('Example Code',
                  style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '''// 1. The InheritedWidget carries the data reference
class _CounterInherited extends InheritedWidget {
  final _ScopeState state; // mutable state ref
  
  @override
  bool updateShouldNotify(_CounterInherited old) =>
      state.counter != old.state.counter; // smart rebuild
}

// 2. Any descendant subscribes with a single line
final scope = CounterScope.of(context);
Text('\${scope.counter.count}') // reactive!''',
            style: TextStyle(
              fontFamily: 'monospace',
              color: Color(0xFF89DDFF),
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// change_notifier_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 3 — ChangeNotifier + ListenableBuilder
//
// How this page wires up:
//   1. [_ChangeNotifierPageState] creates a [CounterNotifier] instance.
//   2. The notifier is passed DOWN to child widgets (keeping this simple;
//      in a real app you'd combine with InheritedWidget or a DI package).
//   3. [ListenableBuilder] wraps only the parts of the UI that need to
//      rebuild, giving SURGICAL rebuilds — not the entire page.
//   4. The widget calls notifier.dispose() in its dispose() override so
//      ChangeNotifier's listener list is properly cleaned up.
//
// Key advantage over setState:
//   • Business logic (CounterNotifier) is SEPARATE from UI code.
//   • Easy to unit-test CounterNotifier without a widget tree.
//   • Fine-grained rebuilds: wrap only what changes in ListenableBuilder.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'counter_notifier.dart';

// ---------------------------------------------------------------------------
// ChangeNotifierPage
// ---------------------------------------------------------------------------

/// Demonstrates [ChangeNotifier] + [ListenableBuilder] for reactive state.
///
/// Uses [StatefulWidget] only to manage the lifecycle of [CounterNotifier]
/// (create in initState, dispose in dispose). The actual business logic
/// lives entirely inside [CounterNotifier].
class ChangeNotifierPage extends StatefulWidget {
  const ChangeNotifierPage({super.key});

  @override
  State<ChangeNotifierPage> createState() => _ChangeNotifierPageState();
}

// ---------------------------------------------------------------------------
// _ChangeNotifierPageState
// ---------------------------------------------------------------------------

class _ChangeNotifierPageState extends State<ChangeNotifierPage> {
  // --------------------------------------------------------------------------
  // Notifier lifecycle
  // --------------------------------------------------------------------------

  /// The reactive state model. Created once, disposed with the widget.
  ///
  /// Using `late final` ensures:
  ///   • It is initialized lazily on first access (but we init in initState).
  ///   • It cannot be reassigned (immutable reference, mutable contents).
  late final CounterNotifier _notifier;

  @override
  void initState() {
    super.initState();
    // Create the notifier when the widget enters the tree.
    _notifier = CounterNotifier();
  }

  @override
  void dispose() {
    // MUST dispose to prevent memory leaks — ChangeNotifier holds listener refs.
    _notifier.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ChangeNotifier')),
      drawer: const NavDrawer(currentRoute: '/change-notifier'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -- Info banner -------------------------------------------------
            _ChangeNotifierInfoBanner(),

            // -- Live counter (uses ListenableBuilder inside) ----------------
            _NotifierCounterDisplay(notifier: _notifier),

            // -- Listener count panel ----------------------------------------
            _ListenerInfoPanel(notifier: _notifier),

            // -- Code panel --------------------------------------------------
            _ChangeNotifierCodePanel(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _NotifierCounterDisplay (private)
// ---------------------------------------------------------------------------

/// Wraps only the [TechniqueCard] in a [ListenableBuilder] so ONLY this
/// widget rebuilds on notifier changes — not the parent scaffold.
class _NotifierCounterDisplay extends StatelessWidget {
  final CounterNotifier notifier;

  const _NotifierCounterDisplay({required this.notifier});

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder is Flutter's native way to listen to ChangeNotifier.
    // The `child` parameter accepts widgets that DON'T need rebuilding —
    // Flutter reuses them without recreating, for better performance.
    return ListenableBuilder(
      listenable: notifier, // Subscribe to notifier changes
      builder: (context, child) {
        // This builder runs EVERY time notifier.notifyListeners() is called.
        return TechniqueCard(
          count: notifier.counter.count,
          gradientStart: AppColors.notifierStart,
          gradientEnd: AppColors.notifierEnd,
          techniqueName: 'ChangeNotifier',
          description:
              'Business logic lives in CounterNotifier (separate class).\n'
              'ListenableBuilder surgically rebuilds only this card.',
          onIncrement: notifier.increment,
          onDecrement: notifier.decrement,
          onReset: notifier.reset,
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _ListenerInfoPanel (private)
// ---------------------------------------------------------------------------

/// Shows a live "listener count" label — a small proof that the notifier
/// has active listeners while widgets are mounted.
class _ListenerInfoPanel extends StatelessWidget {
  final CounterNotifier notifier;

  const _ListenerInfoPanel({required this.notifier});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.notifierStart.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: AppColors.notifierStart.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.sensors_rounded,
                  color: AppColors.notifierStart, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'CounterNotifier is ACTIVE — notifyListeners() called '
                  '${notifier.counter.count < 0 ? 'on every decrement' : 'on every increment'} '
                  'to trigger surgical rebuilds.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _ChangeNotifierInfoBanner (private)
// ---------------------------------------------------------------------------

class _ChangeNotifierInfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.notifierStart.withValues(alpha: 0.15),
            AppColors.notifierEnd.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.notifierStart.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: techniqueGradient(
                  AppColors.notifierStart, AppColors.notifierEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_active_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ChangeNotifier',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Separates business logic from UI. '
                  'The notifier holds state and notifies listeners via '
                  'notifyListeners(). ListenableBuilder rebuilds only what changed. '
                  'Provider wraps this pattern with DI.',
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
// _ChangeNotifierCodePanel (private)
// ---------------------------------------------------------------------------

class _ChangeNotifierCodePanel extends StatelessWidget {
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
            '''// 1. Notifier (pure Dart — no widgets)
class CounterNotifier extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    _count++;
    notifyListeners(); // ← triggers rebuilds
  }
}

// 2. UI: surgically listen with ListenableBuilder
ListenableBuilder(
  listenable: myNotifier,
  builder: (context, child) {
    return Text('\${myNotifier.count}');
  },
)''',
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

// =============================================================================
// mobx_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 9 — MobX — UI Layer
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import 'counter_store.dart';

// ---------------------------------------------------------------------------
// MobxPage
// ---------------------------------------------------------------------------

/// Demonstrates MobX transparent reactivity with [Observer] widget.
class MobxPage extends StatefulWidget {
  const MobxPage({super.key});

  @override
  State<MobxPage> createState() => _MobxPageState();
}

// ---------------------------------------------------------------------------
// _MobxPageState
// ---------------------------------------------------------------------------

class _MobxPageState extends State<MobxPage> {
  // --------------------------------------------------------------------------
  // Store lifecycle
  // --------------------------------------------------------------------------

  /// The MobX store. Created once, lives for the page's lifetime.
  late final CounterStore _store;

  @override
  void initState() {
    super.initState();
    _store = CounterStore();
    _store.loadState(); // Hydrate state
  }

  // --------------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MobX')),
      drawer: const NavDrawer(currentRoute: '/mobx'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoBannerWrapper(),

                  // Observer auto-tracks @observable reads inside the builder.
                  Observer(
                    builder: (_) => RebuildVisualizer(
                      label: 'MobX Card',
                      child: TechniqueCard(
                        count: _store.count,
                        gradientStart: AppColors.mobxStart,
                        gradientEnd: AppColors.mobxEnd,
                        techniqueName: 'MobX',
                        description:
                            'Observer auto-tracks @observable reads.\n'
                            'Transparent reactivity — no manual subscriptions.',
                        onIncrement: _store.increment,
                        onDecrement: _store.decrement,
                        onReset: _store.reset,
                      ),
                    ),
                  ),

                  // Separate Observer for derived @computed state
                  _ComputedPanel(store: _store),

                  _MobxCodePanel(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Observer(
            builder: (_) => TimeTravelConsole(
              history: _store.history,
              currentIndex: _store.currentIndex,
              canUndo: _store.currentIndex > 0,
              canRedo: _store.currentIndex < _store.history.length - 1,
              onUndo: _store.undo,
              onRedo: _store.redo,
              onIndexChanged: _store.scrub,
              gradientStart: AppColors.mobxStart,
              gradientEnd: AppColors.mobxEnd,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ComputedPanel (private)
// ---------------------------------------------------------------------------

class _ComputedPanel extends StatelessWidget {
  final CounterStore store;

  const _ComputedPanel({required this.store});

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        return RebuildVisualizer(
          label: 'MobX Computed',
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.mobxStart.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AppColors.mobxStart.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.calculate_rounded,
                      color: AppColors.mobxStart, size: 20),
                  const SizedBox(width: 8),
                  Text('@computed & @observable',
                      style: TextStyle(
                          color: AppColors.mobxStart,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ]),
                const SizedBox(height: 10),
                Text(
                  'Last action: "${store.lastAction}"\n'
                  'Is zero (@computed): ${store.isZero}\n'
                  'Is positive (@computed): ${store.isPositive}',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.7),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _InfoBannerWrapper (private)
// ---------------------------------------------------------------------------

class _InfoBannerWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.mobxStart.withOpacity(0.15),
            AppColors.mobxEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.mobxStart.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient:
                  techniqueGradient(AppColors.mobxStart, AppColors.mobxEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calculate_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MobX', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Transparent reactive programming. '
                  '@observable fields are tracked automatically. '
                  '@action batches mutations. @computed caches derived values. '
                  'Observer() rebuilds only when its tracked observables change.',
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
// _MobxCodePanel (private)
// ---------------------------------------------------------------------------

class _MobxCodePanel extends StatelessWidget {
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
            '''// 1. Define store with annotations
part 'counter_store.g.dart'; // generated
class CounterStore = _CounterStore with \$CounterStore;

abstract class _CounterStore with Store {
  @observable int count = 0;

  @computed bool get isZero => count == 0;

  @action void increment() => count++;
}

// 2. Use Observer in UI (auto-tracks reads)
final store = CounterStore();

Observer(
  builder: (_) => Text('\${store.count}'),
)

// 3. Run code generation
// dart run build_runner build''',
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

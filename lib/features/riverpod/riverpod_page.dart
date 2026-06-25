// =============================================================================
// riverpod_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 7 — Riverpod — UI Layer
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import 'counter_riverpod_notifier.dart';

// ---------------------------------------------------------------------------
// RiverpodPage
// ---------------------------------------------------------------------------

/// Demonstrates Riverpod's [ConsumerStatefulWidget] and [ref.watch]/[ref.read] APIs.
class RiverpodPage extends ConsumerStatefulWidget {
  const RiverpodPage({super.key});

  @override
  ConsumerState<RiverpodPage> createState() => _RiverpodPageState();
}

class _RiverpodPageState extends ConsumerState<RiverpodPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(counterRiverpodProvider.notifier).loadState();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch — subscribes this widget to the provider.
    final state = ref.watch(counterRiverpodProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Riverpod')),
      drawer: const NavDrawer(currentRoute: '/riverpod'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RiverpodInfoBanner(),

                  // Counter card — uses data from ref.watch above
                  RebuildVisualizer(
                    label: 'Riverpod Card',
                    child: TechniqueCard(
                      count: state.counter.count,
                      gradientStart: AppColors.riverpodStart,
                      gradientEnd: AppColors.riverpodEnd,
                      techniqueName: 'Riverpod',
                      description:
                          'ref.watch(provider) subscribes this ConsumerWidget.\n'
                          'ref.read(provider.notifier) calls methods in callbacks.',
                      onIncrement: () => ref
                          .read(counterRiverpodProvider.notifier)
                          .increment(),
                      onDecrement: () => ref
                          .read(counterRiverpodProvider.notifier)
                          .decrement(),
                      onReset: () =>
                          ref.read(counterRiverpodProvider.notifier).reset(),
                    ),
                  ),

                  // Demonstrates Consumer widget for granular rebuilds
                  _GranularConsumerPanel(),

                  _RiverpodCodePanel(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          TimeTravelConsole(
            history: state.history,
            currentIndex: state.currentIndex,
            canUndo: state.currentIndex > 0,
            canRedo: state.currentIndex < state.history.length - 1,
            onUndo: () => ref.read(counterRiverpodProvider.notifier).undo(),
            onRedo: () => ref.read(counterRiverpodProvider.notifier).redo(),
            onIndexChanged: (idx) => ref.read(counterRiverpodProvider.notifier).scrub(idx),
            gradientStart: AppColors.riverpodStart,
            gradientEnd: AppColors.riverpodEnd,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _GranularConsumerPanel (private)
// ---------------------------------------------------------------------------

class _GranularConsumerPanel extends StatelessWidget {
  const _GranularConsumerPanel();

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        // Selective watch: only subscribe to the count integer
        final count = ref.watch(
          counterRiverpodProvider.select((state) => state.counter.count),
        );

        return RebuildVisualizer(
          label: 'Riverpod Select',
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.riverpodStart.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppColors.riverpodStart.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_rounded,
                    color: AppColors.riverpodStart, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Consumer with .select() — compile-safe granular rebuild.\n'
                    'Selected count: $count',
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5),
                  ),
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
// _RiverpodInfoBanner (private)
// ---------------------------------------------------------------------------

class _RiverpodInfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.riverpodStart.withOpacity(0.15),
            AppColors.riverpodEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppColors.riverpodStart.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: techniqueGradient(
                  AppColors.riverpodStart, AppColors.riverpodEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shield_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Riverpod', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Modern, compile-safe DI & state management. '
                  'Providers are global — no ProviderNotFoundException at runtime. '
                  'ref.watch = subscribe, ref.read = one-shot read, '
                  'ref.listen = side effects.',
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
// _RiverpodCodePanel (private)
// ---------------------------------------------------------------------------

class _RiverpodCodePanel extends StatelessWidget {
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
            '''// 1. Define Notifier + global provider
class CounterNotifier extends Notifier<int> {
  @override int build() => 0;
  void increment() => state++;
}
final counterProvider = NotifierProvider<CounterNotifier, int>(
  CounterNotifier.new,
);

// 2. Wrap app in ProviderScope (main.dart)
runApp(ProviderScope(child: MyApp()))

// 3. Use ConsumerWidget for ref access
class MyPage extends ConsumerWidget {
  Widget build(ctx, ref) {
    final count = ref.watch(counterProvider);
    return Text('\$count');
  }
}

// 4. Call methods in callbacks
ref.read(counterProvider.notifier).increment()''',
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

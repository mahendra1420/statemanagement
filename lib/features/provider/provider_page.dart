// =============================================================================
// provider_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 5 — Provider (package:provider)
//
// Provider is the most popular Flutter state management solution.
// It is built on top of InheritedWidget but with much simpler API.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import 'counter_provider.dart';

// ---------------------------------------------------------------------------
// ProviderPage
// ---------------------------------------------------------------------------

/// Demonstrates the [Provider] package via [ChangeNotifierProvider].
class ProviderPage extends StatelessWidget {
  const ProviderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CounterProvider>(
      create: (_) => CounterProvider()..loadState(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Provider')),
        drawer: const NavDrawer(currentRoute: '/provider'),
        body: const _ProviderBody(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ProviderBody (private)
// ---------------------------------------------------------------------------

class _ProviderBody extends StatelessWidget {
  const _ProviderBody();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CounterProvider>();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _ProviderInfoBanner(),
                _ProviderCounterCard(),
                _WatchVsReadPanel(),
                _ProviderCodePanel(),
                SizedBox(height: 24),
              ],
            ),
          ),
        ),
        TimeTravelConsole(
          history: provider.history,
          currentIndex: provider.currentIndex,
          canUndo: provider.currentIndex > 0,
          canRedo: provider.currentIndex < provider.history.length - 1,
          onUndo: () => context.read<CounterProvider>().undo(),
          onRedo: () => context.read<CounterProvider>().redo(),
          onIndexChanged: (idx) => context.read<CounterProvider>().scrub(idx),
          gradientStart: AppColors.providerStart,
          gradientEnd: AppColors.providerEnd,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// _ProviderCounterCard (private)
// ---------------------------------------------------------------------------

class _ProviderCounterCard extends StatelessWidget {
  const _ProviderCounterCard();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CounterProvider>();

    return RebuildVisualizer(
      label: 'Provider Card',
      child: TechniqueCard(
        count: provider.counter.count,
        gradientStart: AppColors.providerStart,
        gradientEnd: AppColors.providerEnd,
        techniqueName: 'Provider',
        description:
            'context.watch<CounterProvider>() subscribes this widget.\n'
            'context.read<CounterProvider>() is used in callbacks.',
        onIncrement: () => context.read<CounterProvider>().increment(),
        onDecrement: () => context.read<CounterProvider>().decrement(),
        onReset: () => context.read<CounterProvider>().reset(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _WatchVsReadPanel (private)
// ---------------------------------------------------------------------------

class _WatchVsReadPanel extends StatelessWidget {
  const _WatchVsReadPanel();

  @override
  Widget build(BuildContext context) {
    final count = context.select<CounterProvider, int>(
      (p) => p.counter.count,
    );

    return RebuildVisualizer(
      label: 'Provider Select',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.providerStart.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: AppColors.providerStart.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.tune_rounded, color: AppColors.providerStart, size: 20),
              const SizedBox(width: 8),
              Text('context.select — granular rebuild',
                  style: TextStyle(
                      color: AppColors.providerStart,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ]),
            const SizedBox(height: 10),
            Text(
              'This panel uses context.select<CounterProvider, int>(...) '
              'and only rebuilds when the count integer changes. '
              'Current selected count: $count',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ProviderInfoBanner (private)
// ---------------------------------------------------------------------------

class _ProviderInfoBanner extends StatelessWidget {
  const _ProviderInfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.providerStart.withOpacity(0.15),
            AppColors.providerEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.providerStart.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient:
                  techniqueGradient(AppColors.providerStart, AppColors.providerEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.hub_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Provider', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'A DI + state management package built on InheritedWidget. '
                  'ChangeNotifierProvider creates, injects, and disposes the model automatically. '
                  'Use context.watch, context.read, or context.select.',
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
// _ProviderCodePanel (private)
// ---------------------------------------------------------------------------

class _ProviderCodePanel extends StatelessWidget {
  const _ProviderCodePanel();

  @override
  Widget build(BuildContext context) {
    return _buildCodePanel(context, '''// 1. Wrap tree with ChangeNotifierProvider
ChangeNotifierProvider(
  create: (_) => CounterProvider(),
  child: MyApp(),
)

// 2. Subscribe & rebuild (in build method)
final p = context.watch<CounterProvider>();
Text('\${p.counter.count}')

// 3. Call methods (in callbacks — no rebuild)
onPressed: () => context.read<CounterProvider>().increment()

// 4. Granular subscription (only selected field)
final count = context.select<CounterProvider, int>(
  (p) => p.counter.count,
)''');
  }
}

// ---------------------------------------------------------------------------
// Shared code panel helper (used across multiple files)
// ---------------------------------------------------------------------------

Widget _buildCodePanel(BuildContext context, String code) {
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
            Text('Example Code', style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          code,
          style: const TextStyle(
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

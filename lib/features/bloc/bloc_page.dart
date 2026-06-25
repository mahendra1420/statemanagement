// =============================================================================
// bloc_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 6 — BLoC (Business Logic Component) — UI Layer
//
// UI responsibilities in BLoC:
//   1. Dispatch events: bloc.add(CounterIncremented())
//   2. Listen to states: BlocBuilder<BLoC, State>(builder: (ctx, state) { ... })
//   3. Side effects:     BlocListener (navigate, show snackbar, etc.)
//
// Widgets from flutter_bloc:
//   • BlocProvider<B>       — creates + injects + disposes the BLoC
//   • BlocBuilder<B,S>      — rebuilds on new state (same as ValueListenableBuilder)
//   • BlocListener<B,S>     — side effects only, no rebuild
//   • BlocConsumer<B,S>     — builder + listener combined
//   • context.read<B>()     — get BLoC reference without subscribing
//   • context.watch<B>()    — subscribe (use BlocBuilder instead for safety)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import 'counter_bloc.dart';

// ---------------------------------------------------------------------------
// BlocPage
// ---------------------------------------------------------------------------

/// Demonstrates the full BLoC pattern: event dispatch + state listening.
class BlocPage extends StatelessWidget {
  const BlocPage({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocProvider creates the BLoC, injects it into the subtree,
    // and automatically calls bloc.close() when removed from the tree.
    return BlocProvider<CounterBloc>(
      create: (_) => CounterBloc(),
      child: Scaffold(
        appBar: AppBar(title: const Text('BLoC')),
        drawer: const NavDrawer(currentRoute: '/bloc'),
        body: const _BlocBody(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _BlocBody (private)
// ---------------------------------------------------------------------------

class _BlocBody extends StatelessWidget {
  const _BlocBody();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _BlocInfoBanner(),
          _BlocCounterCard(),
          _LastActionPanel(),
          _BlocCodePanel(),
          SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _BlocCounterCard (private)
// ---------------------------------------------------------------------------

/// Uses [BlocBuilder] to rebuild only this card when [CounterState] changes.
class _BlocCounterCard extends StatelessWidget {
  const _BlocCounterCard();

  @override
  Widget build(BuildContext context) {
    // BlocBuilder<BLoC type, State type>
    // Rebuilds the builder function every time a new state is emitted.
    // `buildWhen` (optional) can further limit rebuilds to specific state changes.
    return BlocBuilder<CounterBloc, CounterState>(
      builder: (context, state) {
        return TechniqueCard(
          count: state.count,
          gradientStart: AppColors.blocStart,
          gradientEnd: AppColors.blocEnd,
          techniqueName: 'BLoC',
          description:
              'Events flow IN → BLoC maps to States → States flow OUT.\n'
              'Strict separation: UI never contains business logic.',
          // UI dispatches events — never calls logic directly
          onIncrement: () =>
              context.read<CounterBloc>().add(const CounterIncremented()),
          onDecrement: () =>
              context.read<CounterBloc>().add(const CounterDecremented()),
          onReset: () =>
              context.read<CounterBloc>().add(const CounterReset()),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _LastActionPanel (private)
// ---------------------------------------------------------------------------

/// Shows the `lastAction` field from CounterState, proving that states carry
/// rich information, not just a single integer.
class _LastActionPanel extends StatelessWidget {
  const _LastActionPanel();

  @override
  Widget build(BuildContext context) {
    // BlocSelector — even more granular than BlocBuilder.
    // Extracts only the needed field; rebuilds only when THAT field changes.
    final lastAction = context.select<CounterBloc, String>(
      (bloc) => bloc.state.lastAction,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.blocStart.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blocStart.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.history_rounded, color: AppColors.blocStart, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Last State Transition',
                    style: TextStyle(
                        color: AppColors.blocStart,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  '"$lastAction"\n'
                  'State carries metadata — BLoC knows what triggered each change.',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5),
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
// _BlocInfoBanner (private)
// ---------------------------------------------------------------------------

class _BlocInfoBanner extends StatelessWidget {
  const _BlocInfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.blocStart.withValues(alpha: 0.15),
            AppColors.blocEnd.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.blocStart.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: techniqueGradient(AppColors.blocStart, AppColors.blocEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.swap_horiz_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BLoC', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Business Logic Component. Strict unidirectional flow: '
                  'UI dispatches Events → BLoC maps to States → BlocBuilder rebuilds UI. '
                  'No business logic in widgets. Fully testable.',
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
// _BlocCodePanel (private)
// ---------------------------------------------------------------------------

class _BlocCodePanel extends StatelessWidget {
  const _BlocCodePanel();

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
            '''// 1. Define sealed events
sealed class CounterEvent {}
final class CounterIncremented extends CounterEvent {}

// 2. Define immutable state
final class CounterState {
  final int count;
  const CounterState({this.count = 0});
}

// 3. BLoC maps events → states
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  CounterBloc() : super(const CounterState()) {
    on<CounterIncremented>((event, emit) {
      emit(state.copyWith(count: state.count + 1));
    });
  }
}

// 4. UI dispatches events
context.read<CounterBloc>().add(const CounterIncremented())

// 5. BlocBuilder rebuilds on new state
BlocBuilder<CounterBloc, CounterState>(
  builder: (ctx, state) => Text('\${state.count}'),
)''',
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

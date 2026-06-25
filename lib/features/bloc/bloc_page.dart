// =============================================================================
// bloc_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 6 — BLoC (Business Logic Component) — UI Layer
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import 'counter_bloc.dart';

// ---------------------------------------------------------------------------
// BlocPage
// ---------------------------------------------------------------------------

/// Demonstrates the full BLoC pattern: event dispatch + state listening.
class BlocPage extends StatelessWidget {
  const BlocPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CounterBloc>(
      create: (_) => CounterBloc()..add(const CounterLoadHydrated()),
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
    return BlocBuilder<CounterBloc, CounterState>(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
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
              ),
            ),
            TimeTravelConsole(
              history: state.history,
              currentIndex: state.currentIndex,
              canUndo: state.currentIndex > 0,
              canRedo: state.currentIndex < state.history.length - 1,
              onUndo: () => context.read<CounterBloc>().add(const CounterUndo()),
              onRedo: () => context.read<CounterBloc>().add(const CounterRedo()),
              onIndexChanged: (idx) => context.read<CounterBloc>().add(CounterScrub(idx)),
              gradientStart: AppColors.blocStart,
              gradientEnd: AppColors.blocEnd,
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _BlocCounterCard (private)
// ---------------------------------------------------------------------------

class _BlocCounterCard extends StatelessWidget {
  const _BlocCounterCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CounterBloc, CounterState>(
      builder: (context, state) {
        return RebuildVisualizer(
          label: 'BLoC Card',
          child: TechniqueCard(
            count: state.count,
            gradientStart: AppColors.blocStart,
            gradientEnd: AppColors.blocEnd,
            techniqueName: 'BLoC',
            description:
                'Events flow IN → BLoC maps to States → States flow OUT.\n'
                'Strict separation: UI never contains business logic.',
            onIncrement: () =>
                context.read<CounterBloc>().add(const CounterIncremented()),
            onDecrement: () =>
                context.read<CounterBloc>().add(const CounterDecremented()),
            onReset: () =>
                context.read<CounterBloc>().add(const CounterReset()),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _LastActionPanel (private)
// ---------------------------------------------------------------------------

class _LastActionPanel extends StatelessWidget {
  const _LastActionPanel();

  @override
  Widget build(BuildContext context) {
    final lastAction = context.select<CounterBloc, String>(
      (bloc) => bloc.state.lastAction,
    );

    return RebuildVisualizer(
      label: 'BLoC Selector',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.blocStart.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.blocStart.withOpacity(0.3)),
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
            AppColors.blocStart.withOpacity(0.15),
            AppColors.blocEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.blocStart.withOpacity(0.3)),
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

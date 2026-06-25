// =============================================================================
// value_notifier_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 4 — ValueNotifier<T>
//
// [ValueNotifier<T>] is a specialized, lightweight [ChangeNotifier] that
// holds exactly ONE value. It automatically calls notifyListeners() whenever
// its `.value` property is set to a different object (uses == comparison).
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// ValueNotifierPage
// ---------------------------------------------------------------------------

/// Demonstrates [ValueNotifier] + [ValueListenableBuilder] for single-value
/// reactive state with minimal boilerplate.
class ValueNotifierPage extends StatefulWidget {
  const ValueNotifierPage({super.key});

  @override
  State<ValueNotifierPage> createState() => _ValueNotifierPageState();
}

// ---------------------------------------------------------------------------
// _ValueNotifierPageState
// ---------------------------------------------------------------------------

class _ValueNotifierPageState extends State<ValueNotifierPage> {
  // --------------------------------------------------------------------------
  // ValueNotifier instances
  // --------------------------------------------------------------------------

  /// The main counter value. `ValueNotifier<int>` tracks a single integer.
  late final ValueNotifier<int> _counterNotifier;

  /// A second notifier that tracks whether the counter is "highlighted".
  late final ValueNotifier<bool> _isHighlighted;

  /// History stack variables for time travel scrubbing.
  List<int> _history = [0];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _counterNotifier = ValueNotifier<int>(0);
    _isHighlighted = ValueNotifier<bool>(false);
    _loadState();
  }

  @override
  void dispose() {
    _counterNotifier.dispose();
    _isHighlighted.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final val = await PostRepository.instance.loadCounter('value_notifier');
    _counterNotifier.value = val;
    _isHighlighted.value = val % 5 == 0 && val != 0;
    setState(() {
      _history = [val];
      _currentIndex = 0;
    });
  }

  void _updateHistory(int newValue) {
    _history = _history.sublist(0, _currentIndex + 1);
    _history.add(newValue);
    if (_history.length > 20) {
      _history.removeAt(0);
    }
    setState(() {
      _currentIndex = _history.length - 1;
    });
    PostRepository.instance.saveCounter('value_notifier', newValue);
  }

  // --------------------------------------------------------------------------
  // State Mutation
  // --------------------------------------------------------------------------

  /// Increments the counter. Setting .value triggers ValueListenableBuilder.
  void _increment() {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'Increment counter');
    _counterNotifier.value++;
    // Auto-highlight when a multiple of 5 is reached
    _isHighlighted.value = _counterNotifier.value % 5 == 0 &&
        _counterNotifier.value != 0;
    _updateHistory(_counterNotifier.value);
    StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'Value: ${_counterNotifier.value}');
  }

  /// Decrements the counter.
  void _decrement() {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'Decrement counter');
    _counterNotifier.value--;
    _isHighlighted.value = _counterNotifier.value % 5 == 0 &&
        _counterNotifier.value != 0;
    _updateHistory(_counterNotifier.value);
    StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'Value: ${_counterNotifier.value}');
  }

  /// Resets both notifiers.
  void _reset() {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'Reset counter');
    _counterNotifier.value = 0;
    _isHighlighted.value = false;
    _updateHistory(0);
    StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'Value: ${_counterNotifier.value}');
  }

  // --------------------------------------------------------------------------
  // Time Travel Handlers
  // --------------------------------------------------------------------------

  void _undo() {
    if (_currentIndex > 0) {
      StateLogger.instance.log('ValueNotifier', LogType.action, 'Undo state');
      setState(() {
        _currentIndex--;
        _counterNotifier.value = _history[_currentIndex];
        _isHighlighted.value = _counterNotifier.value % 5 == 0 && _counterNotifier.value != 0;
        PostRepository.instance.saveCounter('value_notifier', _counterNotifier.value);
      });
      StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'Value: ${_counterNotifier.value}');
    }
  }

  void _redo() {
    if (_currentIndex < _history.length - 1) {
      StateLogger.instance.log('ValueNotifier', LogType.action, 'Redo state');
      setState(() {
        _currentIndex++;
        _counterNotifier.value = _history[_currentIndex];
        _isHighlighted.value = _counterNotifier.value % 5 == 0 && _counterNotifier.value != 0;
        PostRepository.instance.saveCounter('value_notifier', _counterNotifier.value);
      });
      StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'Value: ${_counterNotifier.value}');
    }
  }

  void _scrub(int index) {
    StateLogger.instance.log('ValueNotifier', LogType.action, 'Scrub to history index $index');
    setState(() {
      _currentIndex = index;
      _counterNotifier.value = _history[_currentIndex];
      _isHighlighted.value = _counterNotifier.value % 5 == 0 && _counterNotifier.value != 0;
      PostRepository.instance.saveCounter('value_notifier', _counterNotifier.value);
    });
    StateLogger.instance.log('ValueNotifier', LogType.stateChange, 'Value: ${_counterNotifier.value}');
  }

  // --------------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ValueNotifier')),
      drawer: const NavDrawer(currentRoute: '/value-notifier'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -- Info banner -------------------------------------------------
                  _ValueNotifierInfoBanner(),

                  // -- Counter display via ValueListenableBuilder ------------------
                  _ValueNotifierCounterDisplay(
                    counterNotifier: _counterNotifier,
                    isHighlighted: _isHighlighted,
                    onIncrement: _increment,
                    onDecrement: _decrement,
                    onReset: _reset,
                  ),

                  // -- Multiple notifiers demo panel -------------------------------
                  _MultipleNotifiersPanel(isHighlighted: _isHighlighted),

                  // -- Code panel --------------------------------------------------
                  _ValueNotifierCodePanel(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          TimeTravelConsole(
            history: _history,
            currentIndex: _currentIndex,
            canUndo: _currentIndex > 0,
            canRedo: _currentIndex < _history.length - 1,
            onUndo: _undo,
            onRedo: _redo,
            onIndexChanged: _scrub,
            gradientStart: AppColors.valueNotifierStart,
            gradientEnd: AppColors.valueNotifierEnd,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ValueNotifierCounterDisplay (private)
// ---------------------------------------------------------------------------

class _ValueNotifierCounterDisplay extends StatelessWidget {
  final ValueNotifier<int> counterNotifier;
  final ValueNotifier<bool> isHighlighted;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;

  const _ValueNotifierCounterDisplay({
    required this.counterNotifier,
    required this.isHighlighted,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: counterNotifier,
      builder: (context, count, child) {
        return RebuildVisualizer(
          label: 'ValueNotifier Card',
          child: TechniqueCard(
            count: count,
            gradientStart: AppColors.valueNotifierStart,
            gradientEnd: AppColors.valueNotifierEnd,
            techniqueName: 'ValueNotifier',
            description: 'Zero boilerplate! ValueNotifier<int> auto-notifies\n'
                'when .value changes. Reach a multiple of 5 for a bonus!',
            onIncrement: onIncrement,
            onDecrement: onDecrement,
            onReset: onReset,
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _MultipleNotifiersPanel (private)
// ---------------------------------------------------------------------------

class _MultipleNotifiersPanel extends StatelessWidget {
  final ValueNotifier<bool> isHighlighted;

  const _MultipleNotifiersPanel({required this.isHighlighted});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isHighlighted,
      builder: (context, highlighted, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: highlighted
                ? AppColors.valueNotifierStart.withOpacity(0.18)
                : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlighted
                  ? AppColors.valueNotifierStart.withOpacity(0.6)
                  : AppColors.divider,
              width: highlighted ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  highlighted ? Icons.star_rounded : Icons.star_border_rounded,
                  key: ValueKey(highlighted),
                  color: highlighted
                      ? AppColors.valueNotifierStart
                      : AppColors.textHint,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      highlighted
                          ? '🎉 Multiple of 5 reached!'
                          : 'Highlight Notifier — independent',
                      style: TextStyle(
                        color: highlighted
                            ? AppColors.valueNotifierStart
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This panel uses a SEPARATE ValueNotifier<bool>. '
                      'It only rebuilds when the highlight state changes, '
                      'not on every counter tick.',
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
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// _ValueNotifierInfoBanner (private)
// ---------------------------------------------------------------------------

class _ValueNotifierInfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.valueNotifierStart.withOpacity(0.15),
            AppColors.valueNotifierEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppColors.valueNotifierStart.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: techniqueGradient(
                  AppColors.valueNotifierStart, AppColors.valueNotifierEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bolt_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ValueNotifier<T>',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'A specialized ChangeNotifier that holds one typed value. '
                  'Setting .value automatically notifies listeners when the value '
                  'changes. Pair with ValueListenableBuilder for zero boilerplate.',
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
// _ValueNotifierCodePanel (private)
// ---------------------------------------------------------------------------

class _ValueNotifierCodePanel extends StatelessWidget {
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
            '''// 1. Create a typed notifier — no custom class needed
final counter = ValueNotifier<int>(0);

// 2. Mutate — auto-notifies listeners!
counter.value++; // triggers rebuild
counter.value = 10; // also triggers rebuild

// 3. Listen with ValueListenableBuilder
ValueListenableBuilder<int>(
  valueListenable: counter,
  builder: (context, value, child) {
    return Text('\$value'); // typed, no cast needed
  },
)

// 4. Always dispose
@override
void dispose() {
  counter.dispose();
  super.dispose();
}''',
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

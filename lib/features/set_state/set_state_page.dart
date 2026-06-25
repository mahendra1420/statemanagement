// =============================================================================
// set_state_page.dart
// -----------------------------------------------------------------------------
// TECHNIQUE 1 — setState
//
// setState is Flutter's simplest and most fundamental state management tool.
// It is built directly into StatefulWidget and is perfect for:
//   • Local, ephemeral UI state (toggles, text input, animations).
//   • State that does NOT need to be shared across widgets.
//
// How it works:
//   1. The widget extends StatefulWidget.
//   2. Mutable state lives as fields inside the _State class.
//   3. Calling setState(() { ... }) schedules a rebuild of THIS widget.
//   4. Flutter's framework efficiently re-runs build() and patches the UI.
//
// When to avoid:
//   • When multiple, unrelated widgets need the same data.
//   • When state needs to survive page navigation.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/models/counter_model.dart';
import '../../shared/widgets/technique_card.dart';
import '../../shared/widgets/nav_drawer.dart';
import '../../shared/widgets/rebuild_visualizer.dart';
import '../../shared/widgets/time_travel_console.dart';
import '../../shared/repositories/post_repository.dart';
import '../../shared/services/state_logger.dart';

// ---------------------------------------------------------------------------
// SetStatePage
// ---------------------------------------------------------------------------

/// Demonstrates Flutter's built-in [setState] mechanism.
///
/// This page is a [StatefulWidget] because it owns mutable local state.
class SetStatePage extends StatefulWidget {
  const SetStatePage({super.key});

  @override
  State<SetStatePage> createState() => _SetStatePageState();
}

// ---------------------------------------------------------------------------
// _SetStatePageState
// ---------------------------------------------------------------------------

class _SetStatePageState extends State<SetStatePage> {
  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------

  /// The counter state object. We use the immutable [CounterModel] and
  /// replace it on every change (rather than mutating a raw int) to show
  /// best-practice immutable state even with setState.
  CounterModel _counter = const CounterModel(label: 'setState counter');

  /// State history stack for time travel.
  List<int> _history = [0];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final val = await PostRepository.instance.loadCounter('setState');
    setState(() {
      _counter = _counter.copyWith(count: val);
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
    _currentIndex = _history.length - 1;
    PostRepository.instance.saveCounter('setState', newValue);
  }

  // --------------------------------------------------------------------------
  // Event Handlers
  // --------------------------------------------------------------------------

  /// Increments the counter.
  void _increment() {
    StateLogger.instance.log('setState', LogType.action, 'Increment counter');
    setState(() {
      _counter = _counter.increment();
      _updateHistory(_counter.count);
    });
    StateLogger.instance.log('setState', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Decrements the counter.
  void _decrement() {
    StateLogger.instance.log('setState', LogType.action, 'Decrement counter');
    setState(() {
      _counter = _counter.decrement();
      _updateHistory(_counter.count);
    });
    StateLogger.instance.log('setState', LogType.stateChange, 'Value: ${_counter.count}');
  }

  /// Resets the counter to zero.
  void _reset() {
    StateLogger.instance.log('setState', LogType.action, 'Reset counter');
    setState(() {
      _counter = _counter.reset();
      _updateHistory(_counter.count);
    });
    StateLogger.instance.log('setState', LogType.stateChange, 'Value: ${_counter.count}');
  }

  // --------------------------------------------------------------------------
  // Time Travel Handlers
  // --------------------------------------------------------------------------

  void _undo() {
    if (_currentIndex > 0) {
      StateLogger.instance.log('setState', LogType.action, 'Undo state');
      setState(() {
        _currentIndex--;
        _counter = _counter.copyWith(count: _history[_currentIndex]);
        PostRepository.instance.saveCounter('setState', _counter.count);
      });
      StateLogger.instance.log('setState', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void _redo() {
    if (_currentIndex < _history.length - 1) {
      StateLogger.instance.log('setState', LogType.action, 'Redo state');
      setState(() {
        _currentIndex++;
        _counter = _counter.copyWith(count: _history[_currentIndex]);
        PostRepository.instance.saveCounter('setState', _counter.count);
      });
      StateLogger.instance.log('setState', LogType.stateChange, 'Value: ${_counter.count}');
    }
  }

  void _scrub(int index) {
    StateLogger.instance.log('setState', LogType.action, 'Scrub to history index $index');
    setState(() {
      _currentIndex = index;
      _counter = _counter.copyWith(count: _history[_currentIndex]);
      PostRepository.instance.saveCounter('setState', _counter.count);
    });
    StateLogger.instance.log('setState', LogType.stateChange, 'Value: ${_counter.count}');
  }

  // --------------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('setState')),
      drawer: const NavDrawer(currentRoute: '/set-state'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -- Info banner -------------------------------------------------
                  _InfoBanner(
                    gradientStart: AppColors.setStateStart,
                    gradientEnd: AppColors.setStateEnd,
                    icon: Icons.refresh_rounded,
                    title: 'setState',
                    description:
                        'The simplest Flutter state tool. State lives inside '
                        'the widget\'s State object. Calling setState() triggers '
                        'a local rebuild.',
                  ),

                  // -- Live counter card -------------------------------------------
                  RebuildVisualizer(
                    label: 'setState Card',
                    child: TechniqueCard(
                      count: _counter.count,
                      gradientStart: AppColors.setStateStart,
                      gradientEnd: AppColors.setStateEnd,
                      techniqueName: 'setState',
                      description: 'State is local to this widget.\n'
                          'Only this widget rebuilds when the counter changes.',
                      onIncrement: _increment,
                      onDecrement: _decrement,
                      onReset: _reset,
                    ),
                  ),

                  // -- Code explanation panel --------------------------------------
                  _CodePanel(
                    code: '''// 1. Extend StatefulWidget
class MyPage extends StatefulWidget { ... }

// 2. Keep mutable state in the State class
class _MyPageState extends State<MyPage> {
  int _count = 0;

// 3. Mutate inside setState() to trigger rebuild
  void _increment() {
    setState(() {
      _count++;
    });
  }
}''',
                  ),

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
            gradientStart: AppColors.setStateStart,
            gradientEnd: AppColors.setStateEnd,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _InfoBanner (file-private reusable widget)
// ---------------------------------------------------------------------------

class _InfoBanner extends StatelessWidget {
  final Color gradientStart;
  final Color gradientEnd;
  final IconData icon;
  final String title;
  final String description;

  const _InfoBanner({
    required this.gradientStart,
    required this.gradientEnd,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            gradientStart.withOpacity(0.15),
            gradientEnd.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gradientStart.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon badge
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: techniqueGradient(gradientStart, gradientEnd),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(description,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _CodePanel (file-private)
// ---------------------------------------------------------------------------

class _CodePanel extends StatelessWidget {
  final String code;

  const _CodePanel({required this.code});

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
          // Header row
          Row(
            children: [
              // Fake traffic-light dots
              ...['#FF5F57', '#FFBD2E', '#28C840'].map(
                (hex) => Container(
                  width: 12,
                  height: 12,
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
          // Code text — monospace
          Text(
            code,
            style: const TextStyle(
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

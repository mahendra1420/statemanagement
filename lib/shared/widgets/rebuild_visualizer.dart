// =============================================================================
// rebuild_visualizer.dart
// -----------------------------------------------------------------------------
// Rebuild Visualizer Wrapper Widget.
//
// Wraps a child widget and increments an internal counter on every build cycle.
// Triggers a brief, glow-border highlight animation using a post-frame callback
// to safely avoid infinite layout/rebuild loops.
// =============================================================================

import 'package:flutter/material.dart';
import '../services/profiler_settings.dart';

class RebuildVisualizer extends StatefulWidget {
  final Widget child;
  final String label;

  const RebuildVisualizer({
    super.key,
    required this.child,
    required this.label,
  });

  @override
  State<RebuildVisualizer> createState() => _RebuildVisualizerState();
}

class _RebuildVisualizerState extends State<RebuildVisualizer> with SingleTickerProviderStateMixin {
  int _buildCount = 0;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _buildCount++;

    // Trigger the border flash animation if highlighting is enabled globally
    if (ProfilerSettings.instance.highlightRebuilds.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_controller.isAnimating) {
          _controller.forward(from: 0.0);
        }
      });
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Glow border decoration container
        ValueListenableBuilder<bool>(
          valueListenable: ProfilerSettings.instance.highlightRebuilds,
          builder: (context, highlightEnabled, _) {
            return AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                final isAnimating = _controller.isAnimating;
                final flashColor = Colors.cyanAccent.withValues(alpha: 0.7 * (1.0 - _animation.value));

                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: (highlightEnabled && isAnimating) ? flashColor : Colors.transparent,
                      width: 2.0,
                    ),
                    boxShadow: (highlightEnabled && isAnimating)
                        ? [
                            BoxShadow(
                              color: flashColor.withValues(alpha: 0.35),
                              blurRadius: 8,
                              spreadRadius: 0.5,
                            )
                          ]
                        : null,
                  ),
                  child: widget.child,
                );
              },
            );
          },
        ),

        // Build count badge overlay
        ValueListenableBuilder<bool>(
          valueListenable: ProfilerSettings.instance.showBuildCounters,
          builder: (context, showCount, _) {
            if (!showCount) return const SizedBox.shrink();

            return Positioned(
              top: -6,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F131E),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.4), width: 0.8),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 4,
                      offset: Offset(0, 1.5),
                    )
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.label} rebuilds: ',
                      style: const TextStyle(
                        color: Color(0xFF8A94A6),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$_buildCount',
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontFamily: 'monospace',
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

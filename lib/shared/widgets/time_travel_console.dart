// =============================================================================
// time_travel_console.dart
// -----------------------------------------------------------------------------
// A premium, futuristic Glassmorphic Time Travel Dashboard Overlay.
// Provides scrubbing and undo/redo controls for the state transition history.
// =============================================================================

import 'dart:ui';
import 'package:flutter/material.dart';

/// A reusable console overlay for scrubbing through state history.
class TimeTravelConsole extends StatelessWidget {
  /// List of historical values.
  final List<int> history;

  /// Index of the currently active historical state.
  final int currentIndex;

  /// Whether the user can undo (go backward in history).
  final bool canUndo;

  /// Whether the user can redo (go forward in history).
  final bool canRedo;

  /// Callback when undo is clicked.
  final VoidCallback? onUndo;

  /// Callback when redo is clicked.
  final VoidCallback? onRedo;

  /// Callback when the history index slider is scrubbed.
  final ValueChanged<int> onIndexChanged;

  /// The gradient colors representing the state manager.
  final Color gradientStart;
  final Color gradientEnd;

  const TimeTravelConsole({
    super.key,
    required this.history,
    required this.currentIndex,
    required this.canUndo,
    required this.canRedo,
    required this.onUndo,
    required this.onRedo,
    required this.onIndexChanged,
    this.gradientStart = const Color(0xFF0061FF),
    this.gradientEnd = const Color(0xFF43E97B),
  });

  @override
  Widget build(BuildContext context) {
    // If there is no history or only 1 item, don't show console
    if (history.length <= 1) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final darkCardColor = Color.lerp(theme.cardColor, Colors.black, 0.45)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: darkCardColor.withOpacity(0.85),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header displaying title & status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [gradientStart, gradientEnd],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: gradientStart.withOpacity(0.5),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'TIME TRAVEL CONSOLE',
                          style: theme.textTheme.labelMedium?.copyWith(
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Step ${currentIndex + 1}/${history.length} (Value: ${history[currentIndex]})',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: gradientStart.withOpacity(0.9),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Controls row
                Row(
                  children: [
                    // Undo Button
                    _IconButton(
                      icon: Icons.undo_rounded,
                      onPressed: canUndo ? onUndo : null,
                      glowColor: gradientStart,
                    ),
                    const SizedBox(width: 8),

                    // Scrubber Slider
                    Expanded(
                      child: SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: gradientStart,
                          inactiveTrackColor: Colors.white.withOpacity(0.1),
                          thumbColor: Colors.white,
                          overlayColor: gradientStart.withOpacity(0.2),
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 16,
                          ),
                          trackHeight: 4,
                          tickMarkShape: SliderTickMarkShape.noTickMark,
                        ),
                        child: Slider(
                          value: currentIndex.toDouble(),
                          min: 0,
                          max: (history.length - 1).toDouble(),
                          divisions: history.length - 1,
                          onChanged: (val) => onIndexChanged(val.toInt()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Redo Button
                    _IconButton(
                      icon: Icons.redo_rounded,
                      onPressed: canRedo ? onRedo : null,
                      glowColor: gradientEnd,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color glowColor;

  const _IconButton({
    required this.icon,
    required this.onPressed,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isEnabled
                ? glowColor.withOpacity(0.12)
                : Colors.white.withOpacity(0.02),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isEnabled
                  ? glowColor.withOpacity(0.3)
                  : Colors.white.withOpacity(0.04),
            ),
            boxShadow: isEnabled
                ? [
                    BoxShadow(
                      color: glowColor.withOpacity(0.15),
                      blurRadius: 8,
                      spreadRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 18,
            color: isEnabled ? Colors.white : Colors.white.withOpacity(0.2),
          ),
        ),
      ),
    );
  }
}

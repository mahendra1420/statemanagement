// =============================================================================
// technique_card.dart
// -----------------------------------------------------------------------------
// A reusable, visually rich card that displays the counter value and
// action buttons. It is shared across ALL state-management technique pages.
//
// Design goals:
//  • Accepts gradient colors so each technique page feels distinct.
//  • Animates the counter number when it changes.
//  • Exposes callbacks so the parent drives all state changes.
//  • Uses const constructors wherever possible for performance.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

// ---------------------------------------------------------------------------
// TechniqueCard
// ---------------------------------------------------------------------------

/// A rich counter display card with animated counter, gradient header,
/// and increment / decrement / reset buttons.
///
/// **This widget is stateless** — all state is owned by the parent page.
/// Callbacks are provided via [onIncrement], [onDecrement], [onReset].
///
/// ```dart
/// TechniqueCard(
///   count: _counter,
///   gradientStart: AppColors.setStateStart,
///   gradientEnd: AppColors.setStateEnd,
///   techniqueName: 'setState',
///   onIncrement: () => setState(() => _counter++),
///   onDecrement: () => setState(() => _counter--),
///   onReset: () => setState(() => _counter = 0),
/// )
/// ```
class TechniqueCard extends StatelessWidget {
  // --------------------------------------------------------------------------
  // Properties
  // --------------------------------------------------------------------------

  /// Current counter value displayed in the card.
  final int count;

  /// Start color of the gradient header accent.
  final Color gradientStart;

  /// End color of the gradient header accent.
  final Color gradientEnd;

  /// Display name of the technique (shown as a badge).
  final String techniqueName;

  /// Short description text shown below the counter.
  final String description;

  /// Called when the user taps "+".
  final VoidCallback onIncrement;

  /// Called when the user taps "−".
  final VoidCallback onDecrement;

  /// Called when the user taps "Reset".
  final VoidCallback onReset;

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------

  const TechniqueCard({
    super.key,
    required this.count,
    required this.gradientStart,
    required this.gradientEnd,
    required this.techniqueName,
    required this.description,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
  });

  // --------------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        // Subtle glow effect matching the technique accent color
        boxShadow: [
          BoxShadow(
            color: gradientStart.withValues(alpha: 0.25),
            blurRadius: 32,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // -- Gradient header band -------------------------------------------
          _GradientHeader(
            gradientStart: gradientStart,
            gradientEnd: gradientEnd,
            techniqueName: techniqueName,
          ),

          // -- Counter display -----------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
            child: Column(
              children: [
                // Animated counter number
                _AnimatedCounter(count: count, color: gradientStart),
                const SizedBox(height: 12),
                // Description text
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          // -- Action buttons ------------------------------------------------
          Padding(
            padding: const EdgeInsets.only(left: 24, right: 24, bottom: 28),
            child: _ActionButtons(
              gradientStart: gradientStart,
              gradientEnd: gradientEnd,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
              onReset: onReset,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _GradientHeader (private)
// ---------------------------------------------------------------------------

/// Top gradient banner that shows the technique name as a pill badge.
class _GradientHeader extends StatelessWidget {
  final Color gradientStart;
  final Color gradientEnd;
  final String techniqueName;

  const _GradientHeader({
    required this.gradientStart,
    required this.gradientEnd,
    required this.techniqueName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: techniqueGradient(gradientStart, gradientEnd),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            techniqueName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _AnimatedCounter (private)
// ---------------------------------------------------------------------------

/// Displays the counter value with an [AnimatedSwitcher] so that when the
/// count changes the number fades + scales in smoothly.
class _AnimatedCounter extends StatelessWidget {
  final int count;
  final Color color;

  const _AnimatedCounter({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      // Duration of the cross-fade + scale animation
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        // Combine a fade with a slight scale for a "pop" feel
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        );
      },
      child: Text(
        // Using count as key forces AnimatedSwitcher to animate on every change
        '$count',
        key: ValueKey<int>(count),
        style: TextStyle(
          color: color,
          fontSize: 80,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ActionButtons (private)
// ---------------------------------------------------------------------------

/// Row of three action buttons: decrement, reset, increment.
class _ActionButtons extends StatelessWidget {
  final Color gradientStart;
  final Color gradientEnd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onReset;

  const _ActionButtons({
    required this.gradientStart,
    required this.gradientEnd,
    required this.onIncrement,
    required this.onDecrement,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Decrement
        _CircleButton(
          icon: Icons.remove_rounded,
          color: gradientStart,
          onTap: onDecrement,
          tooltip: 'Decrement',
        ),

        // Reset — text button style
        TextButton(
          onPressed: onReset,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.divider),
            ),
          ),
          child: const Text('Reset'),
        ),

        // Increment
        _CircleButton(
          icon: Icons.add_rounded,
          color: gradientEnd,
          onTap: onIncrement,
          tooltip: 'Increment',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// _CircleButton (private)
// ---------------------------------------------------------------------------

/// A gradient circular icon button with a ripple effect.
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String tooltip;

  const _CircleButton({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(32),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
      ),
    );
  }
}

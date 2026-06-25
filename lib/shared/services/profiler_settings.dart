// =============================================================================
// profiler_settings.dart
// -----------------------------------------------------------------------------
// Global Configuration Service for the Rebuild Visualizer & Profiler.
//
// Exposes ValueNotifiers that allow developer options (flashing borders
// and numerical counters) to be toggled globally across all pages.
// =============================================================================

import 'package:flutter/foundation.dart';

class ProfilerSettings {
  ProfilerSettings._(); // Private constructor

  static final ProfilerSettings instance = ProfilerSettings._();

  /// Whether to flash colorful borders around widgets when they rebuild.
  final ValueNotifier<bool> highlightRebuilds = ValueNotifier<bool>(true);

  /// Whether to display a floating badge containing the build count next to widgets.
  final ValueNotifier<bool> showBuildCounters = ValueNotifier<bool>(true);
}

// =============================================================================
// nav_drawer.dart
// -----------------------------------------------------------------------------
// Navigation Drawer — lists all 10 state management techniques.
// Each item shows a gradient-colored icon and highlights the active route.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../services/profiler_settings.dart';

// ---------------------------------------------------------------------------
// AppRoutes — single source of truth for all named route strings
// ---------------------------------------------------------------------------

/// Named route constants for every technique page.
/// Using constants prevents typos and makes IDE refactoring safe.
class AppRoutes {
  AppRoutes._(); // Prevent instantiation — static-only class.

  // Built-in Flutter state management (Counter)
  static const String setState       = '/set-state';
  static const String inheritedWidget = '/inherited-widget';
  static const String changeNotifier  = '/change-notifier';
  static const String valueNotifier   = '/value-notifier';

  // Package-based state management (Counter)
  static const String provider  = '/provider';
  static const String bloc      = '/bloc';
  static const String riverpod  = '/riverpod';
  static const String getx      = '/getx';
  static const String mobx      = '/mobx';
  static const String redux     = '/redux';

  // Built-in Flutter state management (CRUD API)
  static const String setStateApi       = '/set-state-api';
  static const String inheritedWidgetApi = '/inherited-widget-api';
  static const String changeNotifierApi  = '/change-notifier-api';
  static const String valueNotifierApi   = '/value-notifier-api';

  // Package-based state management (CRUD API)
  static const String providerApi  = '/provider-api';
  static const String blocApi      = '/bloc-api';
  static const String riverpodApi  = '/riverpod-api';
  static const String getxApi      = '/getx-api';
  static const String mobxApi      = '/mobx-api';
  static const String reduxApi     = '/redux-api';

  // Global State Inspector Dashboard
  static const String inspector    = '/inspector';
}

// ---------------------------------------------------------------------------
// NavDrawer Widget
// ---------------------------------------------------------------------------

/// App-wide navigation drawer listing all 10 state management techniques.
///
/// Pass [currentRoute] so the widget highlights the active entry.
class NavDrawer extends StatelessWidget {
  /// The named route of the currently active page.
  final String currentRoute;

  const NavDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Decorative gradient header
          _DrawerHeader(),

          // Scrollable menu list
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // ----------------------------------------------------------
                // Section 1: Built-in Flutter
                // ----------------------------------------------------------
                _buildSectionLabel('BUILT-IN FLUTTER'),

                _NavItem(
                  icon: Icons.refresh_rounded,
                  label: 'setState',
                  subtitle: 'Local widget state',
                  gradientStart: AppColors.setStateStart,
                  gradientEnd: AppColors.setStateEnd,
                  route: AppRoutes.setState,
                  isActive: currentRoute == AppRoutes.setState,
                  onTap: () => _navigate(context, AppRoutes.setState),
                ),

                _NavItem(
                  icon: Icons.account_tree_rounded,
                  label: 'InheritedWidget',
                  subtitle: 'Down-the-tree propagation',
                  gradientStart: AppColors.inheritedStart,
                  gradientEnd: AppColors.inheritedEnd,
                  route: AppRoutes.inheritedWidget,
                  isActive: currentRoute == AppRoutes.inheritedWidget,
                  onTap: () => _navigate(context, AppRoutes.inheritedWidget),
                ),

                _NavItem(
                  icon: Icons.notifications_active_rounded,
                  label: 'ChangeNotifier',
                  subtitle: 'Reactive model + ListenableBuilder',
                  gradientStart: AppColors.notifierStart,
                  gradientEnd: AppColors.notifierEnd,
                  route: AppRoutes.changeNotifier,
                  isActive: currentRoute == AppRoutes.changeNotifier,
                  onTap: () => _navigate(context, AppRoutes.changeNotifier),
                ),

                _NavItem(
                  icon: Icons.bolt_rounded,
                  label: 'ValueNotifier',
                  subtitle: 'Lightweight reactive primitive',
                  gradientStart: AppColors.valueNotifierStart,
                  gradientEnd: AppColors.valueNotifierEnd,
                  route: AppRoutes.valueNotifier,
                  isActive: currentRoute == AppRoutes.valueNotifier,
                  onTap: () => _navigate(context, AppRoutes.valueNotifier),
                ),

                const Divider(height: 24),

                // ----------------------------------------------------------
                // Section 2: Package-based
                // ----------------------------------------------------------
                _buildSectionLabel('PACKAGE-BASED'),

                _NavItem(
                  icon: Icons.hub_rounded,
                  label: 'Provider',
                  subtitle: 'ChangeNotifierProvider + context.watch',
                  gradientStart: AppColors.providerStart,
                  gradientEnd: AppColors.providerEnd,
                  route: AppRoutes.provider,
                  isActive: currentRoute == AppRoutes.provider,
                  onTap: () => _navigate(context, AppRoutes.provider),
                ),

                _NavItem(
                  icon: Icons.swap_horiz_rounded,
                  label: 'BLoC',
                  subtitle: 'Event → BLoC → State stream',
                  gradientStart: AppColors.blocStart,
                  gradientEnd: AppColors.blocEnd,
                  route: AppRoutes.bloc,
                  isActive: currentRoute == AppRoutes.bloc,
                  onTap: () => _navigate(context, AppRoutes.bloc),
                ),

                _NavItem(
                  icon: Icons.shield_rounded,
                  label: 'Riverpod',
                  subtitle: 'Compile-safe DI & NotifierProvider',
                  gradientStart: AppColors.riverpodStart,
                  gradientEnd: AppColors.riverpodEnd,
                  route: AppRoutes.riverpod,
                  isActive: currentRoute == AppRoutes.riverpod,
                  onTap: () => _navigate(context, AppRoutes.riverpod),
                ),

                _NavItem(
                  icon: Icons.flash_on_rounded,
                  label: 'GetX',
                  subtitle: 'Rx observables + Get.put DI',
                  gradientStart: AppColors.getxStart,
                  gradientEnd: AppColors.getxEnd,
                  route: AppRoutes.getx,
                  isActive: currentRoute == AppRoutes.getx,
                  onTap: () => _navigate(context, AppRoutes.getx),
                ),

                _NavItem(
                  icon: Icons.calculate_rounded,
                  label: 'MobX',
                  subtitle: '@observable + Observer transparent reactivity',
                  gradientStart: AppColors.mobxStart,
                  gradientEnd: AppColors.mobxEnd,
                  route: AppRoutes.mobx,
                  isActive: currentRoute == AppRoutes.mobx,
                  onTap: () => _navigate(context, AppRoutes.mobx),
                ),

                _NavItem(
                  icon: Icons.loop_rounded,
                  label: 'Redux',
                  subtitle: 'Action → Reducer → Store → UI',
                  gradientStart: AppColors.reduxStart,
                  gradientEnd: AppColors.reduxEnd,
                  route: AppRoutes.redux,
                  isActive: currentRoute == AppRoutes.redux,
                  onTap: () => _navigate(context, AppRoutes.redux),
                ),

                const Divider(height: 24),

                // ----------------------------------------------------------
                // Section 3: Built-in Flutter (API)
                // ----------------------------------------------------------
                _buildSectionLabel('BUILT-IN FLUTTER (CRUD API)'),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'setState — API',
                  subtitle: 'setState API calls',
                  gradientStart: AppColors.setStateStart,
                  gradientEnd: AppColors.setStateEnd,
                  route: AppRoutes.setStateApi,
                  isActive: currentRoute == AppRoutes.setStateApi,
                  onTap: () => _navigate(context, AppRoutes.setStateApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'InheritedWidget — API',
                  subtitle: 'InheritedWidget API calls',
                  gradientStart: AppColors.inheritedStart,
                  gradientEnd: AppColors.inheritedEnd,
                  route: AppRoutes.inheritedWidgetApi,
                  isActive: currentRoute == AppRoutes.inheritedWidgetApi,
                  onTap: () => _navigate(context, AppRoutes.inheritedWidgetApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'ChangeNotifier — API',
                  subtitle: 'ChangeNotifier API calls',
                  gradientStart: AppColors.notifierStart,
                  gradientEnd: AppColors.notifierEnd,
                  route: AppRoutes.changeNotifierApi,
                  isActive: currentRoute == AppRoutes.changeNotifierApi,
                  onTap: () => _navigate(context, AppRoutes.changeNotifierApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'ValueNotifier — API',
                  subtitle: 'ValueNotifier API calls',
                  gradientStart: AppColors.valueNotifierStart,
                  gradientEnd: AppColors.valueNotifierEnd,
                  route: AppRoutes.valueNotifierApi,
                  isActive: currentRoute == AppRoutes.valueNotifierApi,
                  onTap: () => _navigate(context, AppRoutes.valueNotifierApi),
                ),

                const Divider(height: 24),

                // ----------------------------------------------------------
                // Section 4: Package-based (API)
                // ----------------------------------------------------------
                _buildSectionLabel('PACKAGE-BASED (CRUD API)'),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'Provider — API',
                  subtitle: 'Provider API calls',
                  gradientStart: AppColors.providerStart,
                  gradientEnd: AppColors.providerEnd,
                  route: AppRoutes.providerApi,
                  isActive: currentRoute == AppRoutes.providerApi,
                  onTap: () => _navigate(context, AppRoutes.providerApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'BLoC — API',
                  subtitle: 'BLoC API calls',
                  gradientStart: AppColors.blocStart,
                  gradientEnd: AppColors.blocEnd,
                  route: AppRoutes.blocApi,
                  isActive: currentRoute == AppRoutes.blocApi,
                  onTap: () => _navigate(context, AppRoutes.blocApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'Riverpod — API',
                  subtitle: 'Riverpod API calls',
                  gradientStart: AppColors.riverpodStart,
                  gradientEnd: AppColors.riverpodEnd,
                  route: AppRoutes.riverpodApi,
                  isActive: currentRoute == AppRoutes.riverpodApi,
                  onTap: () => _navigate(context, AppRoutes.riverpodApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'GetX — API',
                  subtitle: 'GetX API calls',
                  gradientStart: AppColors.getxStart,
                  gradientEnd: AppColors.getxEnd,
                  route: AppRoutes.getxApi,
                  isActive: currentRoute == AppRoutes.getxApi,
                  onTap: () => _navigate(context, AppRoutes.getxApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'MobX — API',
                  subtitle: 'MobX API calls',
                  gradientStart: AppColors.mobxStart,
                  gradientEnd: AppColors.mobxEnd,
                  route: AppRoutes.mobxApi,
                  isActive: currentRoute == AppRoutes.mobxApi,
                  onTap: () => _navigate(context, AppRoutes.mobxApi),
                ),

                _NavItem(
                  icon: Icons.api_rounded,
                  label: 'Redux — API',
                  subtitle: 'Redux API calls',
                  gradientStart: AppColors.reduxStart,
                  gradientEnd: AppColors.reduxEnd,
                  route: AppRoutes.reduxApi,
                  isActive: currentRoute == AppRoutes.reduxApi,
                  onTap: () => _navigate(context, AppRoutes.reduxApi),
                ),

                const Divider(height: 24),

                _buildSectionLabel('DEBUG TOOL'),

                _NavItem(
                  icon: Icons.terminal_rounded,
                  label: 'State History Inspector',
                  subtitle: 'Live debug state history logs',
                  gradientStart: const Color(0xFFF12711),
                  gradientEnd: const Color(0xFFF5AF19),
                  route: AppRoutes.inspector,
                  isActive: currentRoute == AppRoutes.inspector,
                  onTap: () => _navigate(context, AppRoutes.inspector),
                ),

                const Divider(height: 24),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Text(
                    '10 techniques — from built-in to packages.',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Helpers
  // --------------------------------------------------------------------------

  /// Closes the drawer then navigates to [route] (replacing current route).
  void _navigate(BuildContext context, String route) {
    Navigator.of(context).pop(); // Close drawer first
    if (route != currentRoute) {
      Navigator.of(context).pushReplacementNamed(route);
    }
  }

  /// Small uppercase section label above a group of items.
  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textHint,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _DrawerHeader (private)
// ---------------------------------------------------------------------------

class _DrawerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 20, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1F35), Color(0xFF0D0F14)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: techniqueGradient(
                    AppColors.setStateStart,
                    AppColors.notifierStart,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.layers_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'State Management',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '10 Techniques — Flutter Demo',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          ValueListenableBuilder<bool>(
            valueListenable: ProfilerSettings.instance.highlightRebuilds,
            builder: (context, highlight, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.animation, color: AppColors.textSecondary, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Highlight Rebuilds',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 28,
                    child: Switch(
                      value: highlight,
                      activeThumbColor: const Color(0xFF43E97B),
                      onChanged: (val) {
                        ProfilerSettings.instance.highlightRebuilds.value = val;
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<bool>(
            valueListenable: ProfilerSettings.instance.showBuildCounters,
            builder: (context, showCounters, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.looks_one_outlined, color: AppColors.textSecondary, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Show Build Counters',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 28,
                    child: Switch(
                      value: showCounters,
                      activeThumbColor: const Color(0xFF43E97B),
                      onChanged: (val) {
                        ProfilerSettings.instance.showBuildCounters.value = val;
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _NavItem (private)
// ---------------------------------------------------------------------------

/// A single navigation entry: gradient icon + label + subtitle + active dot.
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color gradientStart;
  final Color gradientEnd;
  final String route;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.gradientStart,
    required this.gradientEnd,
    required this.route,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: isActive
            ? gradientStart.withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                // Gradient icon box
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: techniqueGradient(gradientStart, gradientEnd),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 19),
                ),
                const SizedBox(width: 12),

                // Label + subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: isActive ? gradientStart : AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 10.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Active indicator dot
                if (isActive)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: gradientStart,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

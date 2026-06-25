// =============================================================================
// state_inspector_page.dart
// -----------------------------------------------------------------------------
// Global State History Inspector Dashboard
//
// Renders a monospace developer-console terminal listing all dispatched events,
// state updates, API operations, and errors across all 10 techniques in real-time.
//
// Features:
//   • Choice chips to filter logs by state management technique.
//   • Choice chips to filter logs by LogType (Actions, State Changes, API, Errors).
//   • Real-time updates via ValueListenableBuilder on StateLogger.
//   • Automatic scroll-to-bottom on new log entries.
//   • Quick statistics badge summary (totals by type).
//   • Monospace formatting with theme-matched color accents.
// =============================================================================

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../shared/services/state_logger.dart';
import '../../shared/widgets/nav_drawer.dart';

class StateInspectorPage extends StatefulWidget {
  const StateInspectorPage({super.key});

  @override
  State<StateInspectorPage> createState() => _StateInspectorPageState();
}

class _StateInspectorPageState extends State<StateInspectorPage> {
  final ScrollController _scrollController = ScrollController();
  
  // Filtering state
  String _selectedTechnique = 'All';
  LogType? _selectedType;

  // Available techniques for filtering
  final List<String> _techniques = [
    'All',
    'setState',
    'InheritedWidget',
    'ChangeNotifier',
    'ValueNotifier',
    'Provider',
    'BLoC',
    'Riverpod',
    'GetX',
    'MobX',
    'Redux',
  ];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Maps a technique name to its corresponding start color from AppTheme.
  Color _getTechniqueColor(String technique) {
    switch (technique) {
      case 'setState':        return AppColors.setStateStart;
      case 'InheritedWidget': return AppColors.inheritedStart;
      case 'ChangeNotifier':  return AppColors.notifierStart;
      case 'ValueNotifier':   return AppColors.valueNotifierStart;
      case 'Provider':        return AppColors.providerStart;
      case 'BLoC':            return AppColors.blocStart;
      case 'Riverpod':        return AppColors.riverpodStart;
      case 'GetX':            return AppColors.getxStart;
      case 'MobX':            return AppColors.mobxStart;
      case 'Redux':           return AppColors.reduxStart;
      default:                return AppColors.textSecondary;
    }
  }

  /// Maps a log type to its monospace display color.
  Color _getLogTypeColor(LogType type) {
    switch (type) {
      case LogType.action:      return const Color(0xFF00D2FF); // Cyan
      case LogType.stateChange: return const Color(0xFFADF75E); // Light green
      case LogType.apiCall:     return const Color(0xFF43E97B); // Green
      case LogType.error:       return AppColors.error;         // Red
    }
  }

  /// Post-frame callback to auto-scroll terminal to bottom on new log additions.
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('State History Inspector'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.error),
            tooltip: 'Clear History',
            onPressed: () {
              StateLogger.instance.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Console logs cleared successfully.'),
                  backgroundColor: AppColors.surfaceVariant,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const NavDrawer(currentRoute: AppRoutes.inspector),
      body: ValueListenableBuilder<List<LogEntry>>(
        valueListenable: StateLogger.instance.logsNotifier,
        builder: (context, allLogs, _) {
          // Apply filtering logic
          final filteredLogs = allLogs.where((log) {
            final matchesTech = _selectedTechnique == 'All' || log.technique == _selectedTechnique;
            final matchesType = _selectedType == null || log.type == _selectedType;
            return matchesTech && matchesType;
          }).toList();

          // Auto-scroll on content updates
          if (filteredLogs.isNotEmpty) {
            _scrollToBottom();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Stats Counter Row
              _buildStatsRow(allLogs),

              // 2. Filters Panel
              _buildFiltersPanel(),

              // 3. Monospace Console Box
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF07090E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: filteredLogs.isEmpty
                        ? _buildEmptyState()
                        : _buildTerminalLogsList(filteredLogs),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Widget Builders
  // --------------------------------------------------------------------------

  /// Summary statistics header row
  Widget _buildStatsRow(List<LogEntry> logs) {
    final actions = logs.where((l) => l.type == LogType.action).length;
    final states = logs.where((l) => l.type == LogType.stateChange).length;
    final apis = logs.where((l) => l.type == LogType.apiCall).length;
    final errors = logs.where((l) => l.type == LogType.error).length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('ACTIONS', actions, const Color(0xFF00D2FF)),
          _buildStatItem('MUTATIONS', states, const Color(0xFFADF75E)),
          _buildStatItem('APIS', apis, const Color(0xFF43E97B)),
          _buildStatItem('ERRORS', errors, AppColors.error),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textHint,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          count.toString(),
          style: TextStyle(
            color: color,
            fontFamily: 'monospace',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  /// Filters container combining Technique filters and LogType filters
  Widget _buildFiltersPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Technique choices row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _techniques.map((tech) {
                final isSelected = _selectedTechnique == tech;
                final color = _getTechniqueColor(tech);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(tech),
                    selected: isSelected,
                    selectedColor: color.withValues(alpha: 0.25),
                    checkmarkColor: color,
                    labelStyle: TextStyle(
                      color: isSelected ? color : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                    ),
                    backgroundColor: AppColors.background,
                    side: BorderSide(
                      color: isSelected ? color : AppColors.divider,
                      width: isSelected ? 1.5 : 1,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedTechnique = tech);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          // Type choices row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // "All Types" chip
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: const Text('All Types'),
                    selected: _selectedType == null,
                    selectedColor: AppColors.textSecondary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: _selectedType == null ? Colors.white : AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    backgroundColor: AppColors.background,
                    side: BorderSide(
                      color: _selectedType == null ? AppColors.textSecondary : AppColors.divider,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedType = null);
                      }
                    },
                  ),
                ),
                // Individual log type chips
                ...LogType.values.map((type) {
                  final isSelected = _selectedType == type;
                  final color = _getLogTypeColor(type);
                  final label = type == LogType.stateChange ? 'Mutations' : type.name.toUpperCase();
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: color.withValues(alpha: 0.2),
                      checkmarkColor: color,
                      labelStyle: TextStyle(
                        color: isSelected ? color : AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: isSelected ? color : AppColors.divider,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedType = type);
                        }
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Empty shell terminal prompt
  Widget _buildEmptyState() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                r'antigravity-inspector:~$ ',
                style: TextStyle(
                  color: Color(0xFF00D2FF),
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'listen-state-changes',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 13,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            '# No logs matching current filter settings found.\n'
            '# Go interact with the counters or execute API calls\n'
            '# in any of the state management sections to see\n'
            '# state events and payloads stream in real time here.',
            style: TextStyle(
              color: AppColors.textHint,
              fontFamily: 'monospace',
              fontSize: 12.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  /// Interactive list view of logs
  Widget _buildTerminalLogsList(List<LogEntry> logs) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        final timeStr =
            '${log.timestamp.hour.toString().padLeft(2, '0')}:'
            '${log.timestamp.minute.toString().padLeft(2, '0')}:'
            '${log.timestamp.second.toString().padLeft(2, '0')}.'
            '${log.timestamp.millisecond.toString().padLeft(3, '0')}';

        final techColor = _getTechniqueColor(log.technique);
        final typeColor = _getLogTypeColor(log.type);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Log Header: Timestamp | Technique | LogType
              Row(
                children: [
                  // Timestamp
                  Text(
                    timeStr,
                    style: const TextStyle(
                      color: Color(0xFF5A6982),
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Technique tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: techColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: techColor.withValues(alpha: 0.4), width: 0.8),
                    ),
                    child: Text(
                      log.technique,
                      style: TextStyle(
                        color: techColor,
                        fontFamily: 'monospace',
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Log Type label
                  Text(
                    '[${log.typeLabel}]',
                    style: TextStyle(
                      color: typeColor,
                      fontFamily: 'monospace',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),

              // Log details message body
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  log.message,
                  style: const TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),

              // Tiny divider line between events for clarity
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 2),
                child: Divider(color: Color(0xFF161B25), height: 1),
              ),
            ],
          ),
        );
      },
    );
  }
}

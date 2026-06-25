// =============================================================================
// state_logger.dart
// -----------------------------------------------------------------------------
// Centralized Logging Service for the State Management Showcase.
//
// Collects and stores actions, state transitions, and errors triggered by
// any of the 10 state management techniques, exposing a ValueNotifier
// so the UI can listen and display the logs dynamically in real time.
// =============================================================================

import 'package:flutter/foundation.dart';

// ---------------------------------------------------------------------------
// LogType — Category of the log entry
// ---------------------------------------------------------------------------
enum LogType {
  /// User interaction or dispatching an event/action (e.g. IncrementAction)
  action,

  /// State mutation or new state emission (e.g. count updated, state loaded)
  stateChange,

  /// API request sent, response received, or HTTP result details
  apiCall,

  /// Exceptions or errors captured during operations
  error,
}

// ---------------------------------------------------------------------------
// LogEntry — Representation of a single log statement
// ---------------------------------------------------------------------------
class LogEntry {
  final DateTime timestamp;
  final String technique;
  final LogType type;
  final String message;

  const LogEntry({
    required this.timestamp,
    required this.technique,
    required this.type,
    required this.message,
  });

  /// Readable category label.
  String get typeLabel {
    switch (type) {
      case LogType.action:      return 'ACTION';
      case LogType.stateChange: return 'STATE';
      case LogType.apiCall:     return 'API';
      case LogType.error:       return 'ERROR';
    }
  }
}

// ---------------------------------------------------------------------------
// StateLogger — Singleton Logger Service
// ---------------------------------------------------------------------------
class StateLogger {
  StateLogger._(); // Private constructor

  static final StateLogger instance = StateLogger._();

  // Internal log storage
  final List<LogEntry> _logs = [];

  // Reactive value notifier to trigger UI rebuilds on new entries
  final ValueNotifier<List<LogEntry>> _logsNotifier = ValueNotifier<List<LogEntry>>([]);

  /// Read-only reactive notifier for the log list.
  ValueListenable<List<LogEntry>> get logsNotifier => _logsNotifier;

  /// Retrieves the current list of logs.
  List<LogEntry> get logs => List.unmodifiable(_logs);

  /// Appends a new log entry.
  void log(String technique, LogType type, String message) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      technique: technique,
      type: type,
      message: message,
    );
    _logs.add(entry);
    // Notify listeners with a shallow copy of the updated list
    _logsNotifier.value = List.from(_logs);
  }

  /// Resets the log history.
  void clear() {
    _logs.clear();
    _logsNotifier.value = [];
  }
}

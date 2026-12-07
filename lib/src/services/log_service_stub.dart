import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../interfaces/log_sink.dart';

export '../interfaces/log_sink.dart';

class LogEntry {
  LogEntry({
    required this.level,
    required this.timestamp,
    required this.message,
  });

  final LogLevel level;
  final DateTime timestamp;
  final String message;
}

/// Web implementation: keeps logs in memory only.
class LogService {
  static final ValueNotifier<List<LogEntry>> logs = ValueNotifier([]);

  static final RegExp _linePattern = RegExp(
    r'\[(DEBUG|INFO|WARN|ERROR|STDOUT)\]\[(.*?)\] (.*)',
  );

  static Future<void> init({
    String fileName = 'error.log',
    int maxLines = 1000,
    Future<Object> Function()? directoryProvider,
  }) async {}

  static void recordLog(String line, {bool saveToFile = true}) {
    final match = _linePattern.firstMatch(line);
    if (match == null) {
      logs.value = [
        ...logs.value,
        LogEntry(
          level: LogLevel.stdout,
          timestamp: DateTime.now(),
          message: line,
        ),
      ];
      return;
    }

    DateTime timestamp;
    try {
      timestamp = DateFormat('yy/MM/dd|HH:mm:ss').parse(match.group(2)!);
    } catch (_) {
      timestamp = DateTime.now();
    }

    logs.value = [
      ...logs.value,
      LogEntry(
        level: logLevelFromString(match.group(1)),
        timestamp: timestamp,
        message: match.group(3)!,
      ),
    ];
  }

  static Future<void> clearLogs() async {
    logs.value = [];
  }
}

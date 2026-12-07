import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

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

/// In-memory log ring with an optional on-disk error log.
///
/// The app supplies the file name and directory; the package owns parsing,
/// rotation, and the value notifier.
class LogService {
  static final ValueNotifier<List<LogEntry>> logs = ValueNotifier([]);

  static File? _logFile;
  static String _fileName = 'error.log';
  static int _maxLines = 1000;

  static final RegExp _linePattern = RegExp(
    r'\[(DEBUG|INFO|WARN|ERROR|STDOUT)\]\[(.*?)\] (.*)',
  );

  static Future<void> init({
    String fileName = 'error.log',
    int maxLines = 1000,
    Future<Directory> Function()? directoryProvider,
  }) async {
    _fileName = fileName;
    _maxLines = maxLines;
    final directory =
        await (directoryProvider ?? getApplicationSupportDirectory)();
    _logFile = File('${directory.path}/$_fileName');

    if (await _logFile!.exists()) {
      final lines = await _logFile!.readAsLines();
      logs.value = [for (final line in lines) ?_parseLine(line)];
    }
  }

  static void recordLog(String line, {bool saveToFile = true}) {
    final entry = _parseLine(line) ?? _stdoutEntry(line);
    logs.value = [...logs.value, entry];

    final file = _logFile;
    if (saveToFile && entry.level == LogLevel.error && file != null) {
      _saveErrorLog(line);
    }
  }

  static Future<void> clearLogs() async {
    final file = _logFile;
    if (file == null) {
      throw StateError('Log file is not initialized');
    }

    if (await file.exists()) {
      await file.writeAsString('', flush: true);
    } else {
      await file.create(recursive: true);
    }
    logs.value = [];
  }

  static LogEntry? _parseLine(String line) {
    final match = _linePattern.firstMatch(line);
    if (match == null) return null;

    final level = logLevelFromString(match.group(1));
    final timestampStr = match.group(2);

    DateTime timestamp;
    try {
      timestamp = DateFormat('yy/MM/dd|HH:mm:ss').parse(timestampStr!);
    } catch (_) {
      timestamp = DateTime.now();
    }

    return LogEntry(
      level: level,
      timestamp: timestamp,
      message: match.group(3)!,
    );
  }

  static LogEntry _stdoutEntry(String line) => LogEntry(
    level: LogLevel.stdout,
    timestamp: DateTime.now(),
    message: line,
  );

  static Future<void> _saveErrorLog(String line) async {
    final file = _logFile;
    if (file == null) return;

    try {
      if (!await file.exists()) await file.create();
      final lines = await file.readAsLines();
      while (lines.length >= _maxLines) {
        lines.removeAt(0);
      }
      lines.add(line);
      await file.writeAsString(lines.join('\n'), flush: true);
    } catch (e) {
      logs.value = [
        ...logs.value,
        LogEntry(
          level: LogLevel.error,
          timestamp: DateTime.now(),
          message: 'Failed to save log: $e',
        ),
      ];
    }
  }
}

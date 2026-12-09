import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../interfaces/log_sink.dart';
import 'io/io_service.dart';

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

/// Formatted logger with an optional app-provided [LogSink].
///
/// Without a sink, lines go to stdout. The app wires the sink to its Rust log
/// signal, file, or analytics without the package importing app code.
class AppLogger {
  AppLogger({this.sink});

  final LogSink? sink;

  void log(String message, {LogLevel level = LogLevel.debug}) {
    final timestamp = DateFormat('yy/MM/dd|HH:mm:ss').format(DateTime.now());
    final line = '[${logLevelLabel(level)}][$timestamp] $message';

    final sink = this.sink;
    if (sink != null) {
      sink(line, level);
    } else {
      // ignore: avoid_print
      print(line);
    }
  }
}

/// Default logger used by the convenience [log] helper.
final AppLogger appLogger = AppLogger();

void log(String message, {LogLevel level = LogLevel.debug}) =>
    appLogger.log(message, level: level);

/// In-memory log ring with an optional on-disk error log.
///
/// Pass an [IOService] to persist errors; pass none for memory-only logging.
/// The app supplies the file name and directory policy through that service.
class LogService {
  static final ValueNotifier<List<LogEntry>> logs = ValueNotifier([]);

  static IOService? _io;
  static String? _logPath;
  static int _maxLines = 1000;

  static final RegExp _linePattern = RegExp(
    r'\[(DEBUG|INFO|WARN|ERROR|STDOUT)\]\[(.*?)\] (.*)',
  );

  static Future<void> init({
    IOService? io,
    String fileName = 'error.log',
    int maxLines = 1000,
  }) async {
    _maxLines = maxLines;
    if (io == null) {
      _io = null;
      _logPath = null;
      return;
    }

    final directory = await io.getConfigDir();
    final path = '$directory/$fileName';
    _io = io;
    _logPath = path;

    if (await io.fileExists(path)) {
      final lines = (await io.readFile(path)).split('\n');
      logs.value = [for (final line in lines) ?_parseLine(line)];
    }
  }

  static void recordLog(String line, {bool saveToFile = true}) {
    final entry = _parseLine(line) ?? _stdoutEntry(line);
    logs.value = [...logs.value, entry];

    if (saveToFile && entry.level == LogLevel.error) {
      _saveErrorLog(line);
    }
  }

  static Future<void> clearLogs() async {
    final io = _io;
    final path = _logPath;
    if (io != null && path != null) await io.writeFile(path, '');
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
    final io = _io;
    final path = _logPath;
    if (io == null || path == null) return;

    try {
      final content = await io.fileExists(path) ? await io.readFile(path) : '';
      final lines = content.isEmpty ? <String>[] : content.split('\n');
      while (lines.length >= _maxLines) {
        lines.removeAt(0);
      }
      lines.add(line);
      await io.writeFile(path, lines.join('\n'));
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

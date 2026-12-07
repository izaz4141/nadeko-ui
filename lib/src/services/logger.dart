import 'package:intl/intl.dart';

import '../interfaces/log_sink.dart';

export '../interfaces/log_sink.dart';

/// Formatted logger with an optional app-provided sink.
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

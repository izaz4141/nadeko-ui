enum LogLevel { debug, info, warning, error, stdout }

typedef LogSink = void Function(String line, LogLevel level);

String logLevelLabel(LogLevel level) {
  switch (level) {
    case LogLevel.error:
      return 'ERROR';
    case LogLevel.warning:
      return 'WARN';
    case LogLevel.info:
      return 'INFO';
    case LogLevel.debug:
      return 'DEBUG';
    case LogLevel.stdout:
      return 'STDOUT';
  }
}

LogLevel logLevelFromString(String? name) {
  switch (name) {
    case 'DEBUG':
      return LogLevel.debug;
    case 'INFO':
      return LogLevel.info;
    case 'WARN':
      return LogLevel.warning;
    case 'ERROR':
      return LogLevel.error;
    case 'STDOUT':
      return LogLevel.stdout;
    default:
      return LogLevel.debug;
  }
}

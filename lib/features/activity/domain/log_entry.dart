enum LogLevel { info, success, warning, error }

class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.filePath,
  });

  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final String? filePath;
}

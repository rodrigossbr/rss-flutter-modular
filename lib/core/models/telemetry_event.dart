enum TelemetryCategory { route, diBind, diDispose, guard, state }

class TelemetryEvent {
  const TelemetryEvent({
    required this.id,
    required this.category,
    required this.title,
    required this.detail,
    required this.timestamp,
  });

  final int id;
  final TelemetryCategory category;
  final String title;
  final String detail;
  final DateTime timestamp;

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

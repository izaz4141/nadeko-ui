/// Time and relative-time formatting helpers.
library;

/// Formats a duration in seconds as `MM:SS`, or `HH:MM:SS` from one hour up.
String formatDuration(double? secs) {
  if (secs == null) return '--:--';
  final total = secs.round();

  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;

  final hStr = h.toString().padLeft(2, '0');
  final mStr = m.toString().padLeft(2, '0');
  final sStr = s.toString().padLeft(2, '0');

  if (h >= 1) return '$hStr:$mStr:$sStr';
  return '$mStr:$sStr';
}

/// Formats an ISO timestamp as a relative age, falling back to the input.
String formatTimestamp(String iso) {
  try {
    final dt = DateTime.parse(iso);
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.month}/${dt.day}';
  } catch (_) {
    return iso;
  }
}

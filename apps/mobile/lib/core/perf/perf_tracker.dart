class PerfTracker {
  static final Map<String, DateTime> _starts = {};
  static final List<Map<String, dynamic>> _metrics = [];

  static void mark(String event) {
    _starts[event] = DateTime.now();
  }

  static void complete(String event) {
    final start = _starts.remove(event);
    if (start == null) return;
    final ms = DateTime.now().difference(start).inMilliseconds;
    _metrics.add({'event': event, 'durationMs': ms, 'at': DateTime.now().toIso8601String()});
  }

  static List<Map<String, dynamic>> get metrics => List.unmodifiable(_metrics);

  static bool meetsTarget(String event, int maxMs) {
    final match = _metrics.where((m) => m['event'] == event).lastOrNull;
    if (match == null) return false;
    return (match['durationMs'] as int) <= maxMs;
  }
}

extension _LastOrNull<E> on Iterable<E> {
  E? get lastOrNull {
    if (isEmpty) return null;
    return last;
  }
}

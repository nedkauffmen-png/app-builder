/// Provides server-authoritative timestamps for travel, repair, and warfare ticks.
///
/// Client clocks are unreliable; all duration calculations must use [now].
abstract class ServerTimeService {
  DateTime get now;

  /// Offset between server UTC and local device clock.
  Duration get serverOffset;

  Future<void> sync();
}

/// Development implementation with a fixed server offset.
class LocalServerTimeService implements ServerTimeService {
  LocalServerTimeService({Duration? simulatedOffset})
      : _offset = simulatedOffset ?? Duration.zero;

  Duration _offset;

  @override
  Duration get serverOffset => _offset;

  @override
  DateTime get now => DateTime.now().toUtc().add(_offset);

  @override
  Future<void> sync() async {
    // In production, fetch `/api/time` and compute offset from response header.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _offset = Duration.zero;
  }

  DateTime addDuration(Duration duration) => now.add(duration);
}

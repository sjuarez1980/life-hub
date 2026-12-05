import 'dart:async';

/// Saves the latest value a short while after changes stop, one save at a
/// time and in order. [flush] saves straight away (on leaving a screen).
/// Saves go to the local database, so they work offline too.
class Autosaver<T> {
  Autosaver({required this.save, this.delay = defaultDelay});

  /// How long changes must pause before saving.
  static const defaultDelay = Duration(milliseconds: 600);

  /// Writes a value.
  final Future<void> Function(T value) save;
  final Duration delay;

  Timer? _timer;
  T? _next;
  bool _hasNext = false;
  Future<void> _running = Future.value();

  /// A change is waiting to be saved.
  bool get pending => _hasNext;

  /// Remembers [value] and saves it once changes pause for [delay].
  void changed(T value) {
    _next = value;
    _hasNext = true;
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(flush()));
  }

  /// Saves the waiting change now (if any) and completes when every save
  /// so far has finished.
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    if (_hasNext) {
      final value = _next as T;
      _hasNext = false;
      _next = null;
      // A failed earlier save doesn't stop this one.
      _running = _running
          .then((_) {}, onError: (Object _) {})
          .then((_) => save(value));
    }
    return _running;
  }

  /// Saves anything waiting and stops.
  Future<void> dispose() => flush();
}

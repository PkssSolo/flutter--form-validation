import 'dart:math';

/// Generates locally unique, timestamp-based string ids.
abstract final class IdGenerator {
  static final Random _random = Random();
  static int _counter = 0;

  /// Returns a new id: microsecond timestamp + rolling counter + random
  /// suffix, all base-36 encoded.
  static String generate() {
    _counter = (_counter + 1) % 1296;
    final String timestamp =
        DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final String counter = _counter.toRadixString(36).padLeft(2, '0');
    final String suffix =
        _random.nextInt(1679616).toRadixString(36).padLeft(4, '0');
    return '$timestamp$counter$suffix';
  }
}

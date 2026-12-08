/// Builds daily WiFi usage for this phone from Android's since-boot counters.
/// Traffic between two samples is credited to the day of the later sample.
class UsageLog {
  int? _rx, _tx;
  final Map<String, List<int>> days = {};

  static String key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  void add(int rx, int tx, DateTime now) {
    if (_rx != null && _tx != null) {
      // Counters restart from zero after a reboot.
      final rebooted = rx < _rx! || tx < _tx!;
      final day = days.putIfAbsent(key(now), () => [0, 0]);
      day[0] += rebooted ? rx : rx - _rx!;
      day[1] += rebooted ? tx : tx - _tx!;
      while (days.length > 35) {
        days.remove(days.keys.first);
      }
    }
    _rx = rx;
    _tx = tx;
  }

  /// [download, upload] bytes for one day.
  List<int> on(DateTime d) => days[key(d)] ?? const [0, 0];

  Map<String, Object?> toJson() => {'rx': _rx, 'tx': _tx, 'days': days};

  void restore(Map<String, dynamic> json) {
    _rx = json['rx'] as int?;
    _tx = json['tx'] as int?;
    (json['days'] as Map<String, dynamic>).forEach((k, v) => days[k] = List<int>.from(v as List));
  }
}

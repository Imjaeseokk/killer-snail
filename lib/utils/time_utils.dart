abstract final class TimeUtils {
  static String duration(Duration value) {
    var minutes = (value.inSeconds / 60).ceil();
    if (minutes <= 0) return '0m';
    final days = minutes ~/ 1440;
    if (days >= 365) return '${days ~/ 365}y ${days % 365}d';
    if (days > 0) return '${days}d ${minutes ~/ 60 % 24}h';
    if (minutes >= 60) return '${minutes ~/ 60}h ${minutes % 60}m';
    return '${minutes}m';
  }

  static String distance(double meters) => meters < 1000
      ? '${meters.toStringAsFixed(0)} m'
      : '${(meters / 1000).toStringAsFixed(1)} km';
}

import 'geo_point.dart';

class SnailState {
  SnailState({
    required this.position,
    required this.speedMetersPerSecond,
    required this.lastUpdatedAt,
    this.frozenUntil,
    this.lastFreezeAt,
    this.lastKnockbackAt,
    this.lastTeleportAt,
    this.totalFreezeCount = 0,
    this.totalKnockbackCount = 0,
    this.totalTeleportCount = 0,
  }) {
    if (!speedMetersPerSecond.isFinite ||
        speedMetersPerSecond <= 0 ||
        totalFreezeCount < 0 ||
        totalKnockbackCount < 0 ||
        totalTeleportCount < 0) {
      throw const FormatException('Invalid snail state');
    }
  }
  final GeoPoint position;
  final double speedMetersPerSecond;
  final DateTime lastUpdatedAt;
  final DateTime? frozenUntil;
  final DateTime? lastFreezeAt, lastKnockbackAt, lastTeleportAt;
  final int totalFreezeCount, totalKnockbackCount, totalTeleportCount;

  SnailState moved(GeoPoint position, DateTime time) => SnailState(
    position: position,
    speedMetersPerSecond: speedMetersPerSecond,
    lastUpdatedAt: time,
    frozenUntil: frozenUntil,
    lastFreezeAt: lastFreezeAt,
    lastKnockbackAt: lastKnockbackAt,
    lastTeleportAt: lastTeleportAt,
    totalFreezeCount: totalFreezeCount,
    totalKnockbackCount: totalKnockbackCount,
    totalTeleportCount: totalTeleportCount,
  );
  Map<String, dynamic> toJson() => {
    ...position.toJson(),
    'speedMetersPerSecond': speedMetersPerSecond,
    'lastUpdatedAt': lastUpdatedAt.toUtc().toIso8601String(),
    'frozenUntil': frozenUntil?.toUtc().toIso8601String(),
    'lastFreezeAt': lastFreezeAt?.toUtc().toIso8601String(),
    'lastKnockbackAt': lastKnockbackAt?.toUtc().toIso8601String(),
    'lastTeleportAt': lastTeleportAt?.toUtc().toIso8601String(),
    'totalFreezeCount': totalFreezeCount,
    'totalKnockbackCount': totalKnockbackCount,
    'totalTeleportCount': totalTeleportCount,
  };
  factory SnailState.fromJson(Map<String, dynamic> json) => SnailState(
    position: GeoPoint.fromJson(json),
    speedMetersPerSecond: (json['speedMetersPerSecond'] as num).toDouble(),
    lastUpdatedAt: DateTime.parse(json['lastUpdatedAt'] as String).toUtc(),
    frozenUntil: json['frozenUntil'] == null
        ? null
        : DateTime.parse(json['frozenUntil'] as String).toUtc(),
    lastFreezeAt: _date(json['lastFreezeAt']),
    lastKnockbackAt: _date(json['lastKnockbackAt']),
    lastTeleportAt: _date(json['lastTeleportAt']),
    totalFreezeCount: json['totalFreezeCount'] as int,
    totalKnockbackCount: json['totalKnockbackCount'] as int,
    totalTeleportCount: json['totalTeleportCount'] as int,
  );

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toUtc();
}

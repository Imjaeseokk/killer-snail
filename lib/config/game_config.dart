abstract final class GameConfig {
  static const double minimumSpawnDistanceMeters = 3000000;
  static const double maximumSpawnDistanceMeters = 6000000;
  // 2.0736 km/day. Stored per run so future tuning does not alter existing games.
  static const double snailSpeedMetersPerSecond = 0.024;

  static const Duration freezeEffectDuration = Duration(minutes: 10);
  static const double minimumKnockbackFraction = 0.05;
  static const double maximumKnockbackFraction = 0.10;
  static const double minimumTeleportDistanceFactor = 0.50;
  static const double maximumTeleportDistanceFactor = 1.50;
  static const double gameOverDistanceMeters = 5;
}

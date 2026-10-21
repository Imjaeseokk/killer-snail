import 'snail_state.dart';
import 'user_state.dart';

class GameState {
  const GameState({
    required this.snail,
    required this.user,
    required this.startedAt,
  });
  final SnailState snail;
  final UserState user;
  final DateTime startedAt;
  Map<String, dynamic> toJson() => {
    'version': 1,
    'snail': snail.toJson(),
    'user': user.toJson(),
    'startedAt': startedAt.toUtc().toIso8601String(),
  };
  factory GameState.fromJson(Map<String, dynamic> json) {
    if (json['version'] != 1) {
      throw const FormatException('Unsupported save version');
    }
    return GameState(
      snail: SnailState.fromJson(json['snail'] as Map<String, dynamic>),
      user: UserState.fromJson(json['user'] as Map<String, dynamic>),
      startedAt: DateTime.parse(json['startedAt'] as String).toUtc(),
    );
  }
}

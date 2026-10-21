import 'package:flutter/material.dart';

import '../config/game_config.dart';

import '../localization/app_copy.dart';
import '../localization/game_copy.dart';
import '../services/game_controller.dart';
import '../utils/time_utils.dart';
import 'distance_display.dart';

class PursuitPanel extends StatelessWidget {
  const PursuitPanel({required this.game, super.key});
  final GameController game;
  @override
  Widget build(BuildContext context) {
    final distance = game.distance;
    final eta = game.eta;
    return Column(
      children: [
        DistanceDisplay(
          distance: distance == null
              ? '—'
              : (distance < 1000 ? distance : distance / 1000).toStringAsFixed(
                  distance < 1000 ? 0 : 1,
                ),
          unit: distance == null
              ? ''
              : distance < 1000
              ? 'm'
              : 'km',
        ),
        const SizedBox(height: 18),
        Text(
          distance == null
              ? AppCopy.waiting
              : distance <= GameConfig.gameOverDistanceMeters
              ? GameCopy.arrival
              : game.isFrozen
              ? AppCopy.frozen
              : AppCopy.approaching,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        Text(AppCopy.estimatedArrival),
        const SizedBox(height: 8),
        Text(
          eta == null ? '—' : TimeUtils.duration(eta),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const Text(GameCopy.etaNote),
        if (game.clockBehind) ...[
          const SizedBox(height: 16),
          const Text(GameCopy.clockBehind, textAlign: TextAlign.center),
        ],
        if (distance != null && game.usingSavedLocation) ...[
          const SizedBox(height: 16),
          const Text(GameCopy.savedLocation, textAlign: TextAlign.center),
        ],
        if (game.away.inMinutes >= 1) ...[
          const SizedBox(height: 16),
          Text(
            GameCopy.away(game.away, game.movedMeters),
            textAlign: TextAlign.center,
          ),
        ],
        if (game.storageError) ...[
          const SizedBox(height: 16),
          const Text(GameCopy.storageError, textAlign: TextAlign.center),
          TextButton(
            onPressed: game.restore,
            child: const Text(GameCopy.retry),
          ),
        ],
      ],
    );
  }
}

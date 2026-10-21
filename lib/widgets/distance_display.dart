import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../localization/app_copy.dart';

class DistanceDisplay extends StatelessWidget {
  const DistanceDisplay({
    required this.distance,
    required this.unit,
    super.key,
  });

  final String distance;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${AppCopy.currentDistance}: $distance $unit',
      child: Column(
        children: [
          const Text(
            AppCopy.currentDistance,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                text: distance,
                children: [
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
              style: Theme.of(context).textTheme.displayLarge,
            ),
          ),
        ],
      ),
    );
  }
}

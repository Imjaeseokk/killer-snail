import 'package:flutter/material.dart';

import '../app/theme.dart';

class DefenseButton extends StatelessWidget {
  const DefenseButton({
    required this.icon,
    required this.label,
    required this.description,
    this.onPressed,
    this.horizontal = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final String description;
  final VoidCallback? onPressed;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final content = horizontal
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 14),
              Flexible(
                child: _ButtonCopy(label: label, description: description),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22),
              const SizedBox(height: 10),
              _ButtonCopy(label: label, description: description),
            ],
          );

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, horizontal ? 78 : 118),
          disabledBackgroundColor: AppColors.surfaceRaised,
          disabledForegroundColor: AppColors.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.outline),
          ),
        ),
        child: content,
      ),
    );
  }
}

class _ButtonCopy extends StatelessWidget {
  const _ButtonCopy({required this.label, required this.description});

  final String label;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../app/theme.dart';

class SnailStatus extends StatefulWidget {
  const SnailStatus({
    required this.frozen,
    required this.freezeRemaining,
    this.animate = true,
    super.key,
  });

  final bool frozen;
  final Duration freezeRemaining;
  final bool animate;

  @override
  State<SnailStatus> createState() => _SnailStatusState();
}

class _SnailStatusState extends State<SnailStatus>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant SnailStatus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.frozen != widget.frozen ||
        oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (!widget.frozen && widget.animate) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _countdown {
    final seconds = widget.freezeRemaining.inSeconds.clamp(0, 359999);
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return '$minutes:${remainder.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final frozen = widget.frozen;
    return Semantics(
      image: true,
      label: frozen
          ? 'The immortal snail is frozen. $_countdown remaining.'
          : 'The immortal snail is moving.',
      child: SizedBox(
        width: 160,
        height: 160,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: frozen ? const Color(0xFF102329) : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: frozen ? const Color(0xFF86D9F4) : AppColors.outline,
                ),
                boxShadow: [
                  BoxShadow(
                    color: frozen
                        ? const Color(0x406EDBF7)
                        : const Color(0x28131D13),
                    blurRadius: 32,
                    spreadRadius: 10,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: AnimatedBuilder(
                animation: _controller,
                child: Image.asset(
                  'assets/images/snail_pink.png',
                  width: 122,
                  height: 82,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
                builder: (context, child) {
                  final motion = Curves.easeInOutSine.transform(
                    _controller.value,
                  );
                  final snail = Transform.translate(
                    key: const ValueKey('snail-motion'),
                    offset: Offset((motion - 0.5) * 4, 0),
                    child: Transform.scale(
                      alignment: Alignment.bottomCenter,
                      scaleX: 0.985 + motion * 0.03,
                      scaleY: 1.015 - motion * 0.03,
                      child: child,
                    ),
                  );
                  if (!frozen) return snail;
                  return ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Color(0xFFB8E9F5),
                      BlendMode.modulate,
                    ),
                    child: snail,
                  );
                },
              ),
            ),
            if (frozen) ...[
              const Positioned(
                top: 13,
                right: 17,
                child: Icon(Icons.ac_unit, size: 24, color: Color(0xFFD9F7FF)),
              ),
              Positioned(
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF173039),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: const Color(0xFF86D9F4)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: Text(
                      'FROZEN · $_countdown',
                      style: const TextStyle(
                        color: Color(0xFFD9F7FF),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

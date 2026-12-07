import 'dart:math';

import 'package:flutter/material.dart';

/// Gentle wind sway for crops and trees
class GentleSwayWidget extends StatefulWidget {
  final Widget child;
  final double maxAngle;
  final int durationMs;

  const GentleSwayWidget({
    super.key,
    required this.child,
    this.maxAngle = 0.05,
    this.durationMs = 2600,
  });

  @override
  State<GentleSwayWidget> createState() => _GentleSwayWidgetState();
}

class _GentleSwayWidgetState extends State<GentleSwayWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.durationMs),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final angle = sin(_ctrl.value * pi) * widget.maxAngle - (widget.maxAngle / 2);
        return Transform.rotate(
          angle: angle,
          alignment: Alignment.bottomCenter,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Bouncing badge for ready-to-harvest / collect indicators
class BouncingBadge extends StatefulWidget {
  final Widget child;

  const BouncingBadge({super.key, required this.child});

  @override
  State<BouncingBadge> createState() => _BouncingBadgeState();
}

class _BouncingBadgeState extends State<BouncingBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final dy = -6.0 * Curves.easeInOut.transform(_ctrl.value);
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: widget.child,
    );
  }
}

/// Rising chimney smoke puffs for active kitchen / farmhouse
class ChimneySmokeWidget extends StatefulWidget {
  const ChimneySmokeWidget({super.key});

  @override
  State<ChimneySmokeWidget> createState() => _ChimneySmokeWidgetState();
}

class _ChimneySmokeWidgetState extends State<ChimneySmokeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return SizedBox(
          width: 44,
          height: 54,
          child: Stack(
            clipBehavior: Clip.none,
            children: List.generate(3, (i) {
              final t = (_ctrl.value + i / 3) % 1.0;
              final dy = 38 * (1 - t);
              final dx = 14 + sin(t * pi * 2 + i) * 7;
              final size = 10.0 + t * 14.0;
              final opacity = (1 - t) * 0.65;
              return Positioned(
                left: dx,
                top: dy,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(opacity),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Live roaming chickens or cows around their coop/barn (1..9 animals)
class RoamingAnimalsLayer extends StatefulWidget {
  final int count;
  final String emoji;
  final double areaWidth;
  final double areaHeight;

  const RoamingAnimalsLayer({
    super.key,
    required this.count,
    required this.emoji,
    required this.areaWidth,
    required this.areaHeight,
  });

  @override
  State<RoamingAnimalsLayer> createState() => _RoamingAnimalsLayerState();
}

class _RoamingAnimalsLayerState extends State<RoamingAnimalsLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          final t = _ctrl.value * 2 * pi;
          return SizedBox(
            width: widget.areaWidth,
            height: widget.areaHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: List.generate(widget.count.clamp(1, 9), (i) {
                final phase = i * 1.15;
                final baseX = (widget.areaWidth * 0.12) +
                    ((i % 3) * (widget.areaWidth * 0.30));
                final baseY = widget.areaHeight * 0.62 +
                    ((i ~/ 3) * 14.0);
                final walkX = sin(t + phase) * 16.0;
                final hopY = -sin((t * 3 + phase).abs()).abs() * 4.0;
                final facingRight = cos(t + phase) >= 0;

                return Positioned(
                  left: baseX + walkX,
                  top: baseY + hopY,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..scale(facingRight ? -1.0 : 1.0, 1.0, 1.0),
                    child: Text(
                      widget.emoji,
                      style: const TextStyle(
                        fontSize: 19,
                        shadows: [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 3,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}

/// Soft drifting clouds across the Gilan sky
class DriftingCloudsLayer extends StatefulWidget {
  final double mapSize;

  const DriftingCloudsLayer({super.key, required this.mapSize});

  @override
  State<DriftingCloudsLayer> createState() => _DriftingCloudsLayerState();
}

class _DriftingCloudsLayerState extends State<DriftingCloudsLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 42),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) {
          return Stack(
            children: List.generate(3, (i) {
              final progress = (_ctrl.value + i * 0.34) % 1.0;
              final x = -180 + progress * (widget.mapSize + 360);
              final y = 90.0 + i * 260.0;
              return Positioned(
                left: x,
                top: y,
                child: Opacity(
                  opacity: 0.22,
                  child: Container(
                    width: 170 + i * 25,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

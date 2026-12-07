import 'dart:math';

import 'package:flutter/material.dart';

/// Radial golden sparkle + ember burst shown when two items merge.
class SparkleBurst extends StatefulWidget {
  final Color color;
  final int triggerKey;

  const SparkleBurst({
    super.key,
    required this.color,
    required this.triggerKey,
  });

  @override
  State<SparkleBurst> createState() => _SparkleBurstState();
}

class _SparkleBurstState extends State<SparkleBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant SparkleBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggerKey != widget.triggerKey) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isCompleted) return const SizedBox.shrink();
          return CustomPaint(
            painter: _SparklePainter(
              progress: _controller.value,
              color: widget.color,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  final double progress;
  final Color color;

  _SparklePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) * 0.65;
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    // Expanding glow ring
    final ringPaint = Paint()
      ..color = color.withValues(alpha: fade * 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 * fade;
    canvas.drawCircle(center, maxRadius * Curves.easeOut.transform(progress), ringPaint);

    // 8 radial sparkles
    const count = 8;
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < count; i++) {
      final angle = (i * 2 * pi / count) + (progress * 0.4);
      final dist = maxRadius * (0.25 + 0.85 * Curves.easeOutCubic.transform(progress));
      final offset = Offset(
        center.dx + cos(angle) * dist,
        center.dy + sin(angle) * dist,
      );
      final radius = (i.isEven ? 4.2 : 2.8) * fade;
      dotPaint.color = (i.isEven ? const Color(0xFFFFD54F) : color)
          .withValues(alpha: fade);
      canvas.drawCircle(offset, radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Gentle breathing pulse for active generators (منقل، سبد، یخچال).
class GeneratorPulse extends StatefulWidget {
  final bool active;
  final Widget child;

  const GeneratorPulse({
    super.key,
    required this.active,
    required this.child,
  });

  @override
  State<GeneratorPulse> createState() => _GeneratorPulseState();
}

class _GeneratorPulseState extends State<GeneratorPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _scale = Tween<double>(begin: 1.0, end: 1.045).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.active) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant GeneratorPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// Floating reward banner (+🪙 / +XP) that rises and fades out.
class FloatingRewardBanner extends StatefulWidget {
  final String text;
  final int triggerKey;

  const FloatingRewardBanner({
    super.key,
    required this.text,
    required this.triggerKey,
  });

  @override
  State<FloatingRewardBanner> createState() => _FloatingRewardBannerState();
}

class _FloatingRewardBannerState extends State<FloatingRewardBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.triggerKey > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant FloatingRewardBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggerKey != widget.triggerKey && widget.triggerKey > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.triggerKey == 0) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isCompleted) return const SizedBox.shrink();
          final t = _controller.value;
          final dy = -48 * Curves.easeOutCubic.transform(t);
          final opacity = t < 0.7 ? 1.0 : (1.0 - (t - 0.7) / 0.3).clamp(0.0, 1.0);
          return Transform.translate(
            offset: Offset(0, dy),
            child: Opacity(
              opacity: opacity,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B6B4A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF4A226), width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  widget.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

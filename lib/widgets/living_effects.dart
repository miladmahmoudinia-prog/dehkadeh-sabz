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

/// Live roaming chickens or cows strictly inside their fenced coop/barn yard (0..5 animals)
class RoamingAnimalsLayer extends StatefulWidget {
  final int count;
  final String assetPath;
  final double animalSize;
  final double areaWidth;
  final double areaHeight;

  const RoamingAnimalsLayer({
    super.key,
    required this.count,
    required this.assetPath,
    required this.animalSize,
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
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // 5 fixed anchor points strictly inside the isometric fenced yard
  static const List<Offset> _yardSlots = [
    Offset(0.30, 0.62),
    Offset(0.52, 0.66),
    Offset(0.41, 0.73),
    Offset(0.24, 0.71),
    Offset(0.58, 0.58),
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.count <= 0) return const SizedBox.shrink();
    final n = widget.count.clamp(0, 5);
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
              children: List.generate(n, (i) {
                final slot = _yardSlots[i];
                final phase = i * 1.35;
                final baseX = widget.areaWidth * slot.dx - widget.animalSize / 2;
                final baseY = widget.areaHeight * slot.dy - widget.animalSize / 2;
                final walkX = sin(t + phase) * 7.0;
                final hopY = -sin((t * 2 + phase).abs()).abs() * 2.5;
                final facingRight = cos(t + phase) >= 0;

                return Positioned(
                  left: baseX + walkX,
                  top: baseY + hopY,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..scale(facingRight ? -1.0 : 1.0, 1.0, 1.0),
                    child: Image.asset(
                      widget.assetPath,
                      width: widget.animalSize,
                      height: widget.animalSize,
                      fit: BoxFit.contain,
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

/// Micro-scale diverse villagers strolling around the village paths
class MicroVillagersLayer extends StatefulWidget {
  final double mapSize;
  final void Function(String villagerName)? onVillagerTap;

  const MicroVillagersLayer({
    super.key,
    required this.mapSize,
    this.onVillagerTap,
  });

  @override
  State<MicroVillagersLayer> createState() => _MicroVillagersLayerState();
}

class _MicroVillagersLayerState extends State<MicroVillagersLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  int? _activeBubbleIndex;
  String _activeBubbleText = '';
  int _bubbleToken = 0;

  static const List<String> _gilanQuotes = [
    'چه هوای بارونی و باصفایی! 🌧️',
    'بوی کباب ترش کل دهکده رو برداشته! 🍢',
    'چای لاهیجان آماده است؟ ☕',
    'ماهی سفید تازه صید کردی؟ 🐟',
    'خسته نباشی کدخدا! 🌿',
    'عجب دهکده سرسبزی ساختی! 🏡',
  ];

  static const List<({
    double x1,
    double y1,
    double x2,
    double y2,
    int sprite,
    double size,
    double phase,
    Color tint,
    String name,
  })> _walkers = [
    (x1: 0.34, y1: 0.48, x2: 0.66, y2: 0.50, sprite: 1, size: 36, phase: 0.0, tint: Colors.transparent, name: 'عمو رجب'),
    (x1: 0.64, y1: 0.34, x2: 0.36, y2: 0.36, sprite: 2, size: 34, phase: 0.18, tint: Color(0x22FFB74D), name: 'خاله صغری'),
    (x1: 0.42, y1: 0.64, x2: 0.58, y2: 0.62, sprite: 3, size: 38, phase: 0.35, tint: Colors.transparent, name: 'مش‌حسن'),
    (x1: 0.22, y1: 0.44, x2: 0.26, y2: 0.62, sprite: 1, size: 33, phase: 0.52, tint: Color(0x2264B5F6), name: 'داش فرهاد'),
    (x1: 0.76, y1: 0.42, x2: 0.72, y2: 0.64, sprite: 2, size: 35, phase: 0.68, tint: Color(0x2281C784), name: 'ننه گل‌نسا'),
    (x1: 0.36, y1: 0.22, x2: 0.62, y2: 0.24, sprite: 3, size: 34, phase: 0.81, tint: Color(0x22E57373), name: 'کربلایی تقی'),
    (x1: 0.30, y1: 0.76, x2: 0.68, y2: 0.78, sprite: 1, size: 36, phase: 0.44, tint: Color(0x22BA68C8), name: 'آقا جلال'),
    (x1: 0.48, y1: 0.46, x2: 0.52, y2: 0.68, sprite: 2, size: 35, phase: 0.92, tint: Colors.transparent, name: 'خاله ربابه'),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTap(int index, String name) {
    final token = ++_bubbleToken;
    setState(() {
      _activeBubbleIndex = index;
      _activeBubbleText = _gilanQuotes[(index + token) % _gilanQuotes.length];
    });
    widget.onVillagerTap?.call(name);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _bubbleToken == token) {
        setState(() => _activeBubbleIndex = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Stack(
          clipBehavior: Clip.none,
          children: List.generate(_walkers.length, (idx) {
            final w = _walkers[idx];
            final rawT = (_ctrl.value + w.phase) % 1.0;
            final forward = rawT < 0.5;
            final u = forward ? rawT * 2.0 : (1.0 - rawT) * 2.0;
            final x = (w.x1 + (w.x2 - w.x1) * u) * widget.mapSize;
            final y = (w.y1 + (w.y2 - w.y1) * u) * widget.mapSize;
            final stepBob = -sin(rawT * pi * 36).abs() * 2.2;
            final facingRight = (w.x2 - w.x1) * (forward ? 1 : -1) >= 0;

            Widget sprite = Image.asset(
              'assets/images/villager_${w.sprite}.png',
              width: w.size,
              height: w.size * 1.15,
              fit: BoxFit.contain,
            );
            if (w.tint != Colors.transparent) {
              sprite = ColorFiltered(
                colorFilter: ColorFilter.mode(w.tint, BlendMode.srcATop),
                child: sprite,
              );
            }

            final showBubble = _activeBubbleIndex == idx;

            return Positioned(
              left: x - w.size / 2,
              top: y - w.size + stepBob,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _handleTap(idx, w.name),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    if (showBubble)
                      Positioned(
                        bottom: w.size * 1.15 + 8,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 165),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBF0),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF8D6E63), width: 1.2),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                            ],
                          ),
                          child: Text(
                            '${w.name}: $_activeBubbleText',
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3E2723),
                            ),
                          ),
                        ),
                      ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..scale(facingRight ? -1.0 : 1.0, 1.0, 1.0),
                          child: sprite,
                        ),
                        Container(
                          width: w.size * 0.55,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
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

/// Animated Caspian Sea coastline shimmer & drifting fishing boat
class CaspianCoastLayer extends StatefulWidget {
  final double mapSize;

  const CaspianCoastLayer({super.key, required this.mapSize});

  @override
  State<CaspianCoastLayer> createState() => _CaspianCoastLayerState();
}

class _CaspianCoastLayerState extends State<CaspianCoastLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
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
          final t = _ctrl.value;
          final boatX = 90 + t * (widget.mapSize - 220);
          final boatBob = sin(t * pi * 16) * 3.5;

          return SizedBox(
            width: widget.mapSize,
            height: 220,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Subtle shimmering wave crests along the northern Caspian shore
                ...List.generate(6, (i) {
                  final phase = (t * 4 + i * 0.19) % 1.0;
                  final waveX = 110.0 + i * 210.0 + sin(phase * 2 * pi) * 18;
                  final waveY = 48.0 + (i % 3) * 36.0;
                  final opacity = (sin(phase * pi) * 0.45).clamp(0.05, 0.45);
                  return Positioned(
                    left: waveX,
                    top: waveY,
                    child: Container(
                      width: 68 + (i % 2) * 26,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(opacity),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
                // Drifting Gilan wooden sailboat
                Positioned(
                  left: boatX,
                  top: 64 + boatBob,
                  child: const Opacity(
                    opacity: 0.92,
                    child: Text('⛵', style: TextStyle(fontSize: 28)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Gentle Gilan spring rain overlay
class GilanRainLayer extends StatefulWidget {
  const GilanRainLayer({super.key});

  @override
  State<GilanRainLayer> createState() => _GilanRainLayerState();
}

class _GilanRainLayerState extends State<GilanRainLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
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
          return CustomPaint(
            painter: _RainPainter(_ctrl.value),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _RainPainter extends CustomPainter {
  final double progress;

  _RainPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x55CFE8FF)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const dropCount = 46;
    for (int i = 0; i < dropCount; i++) {
      final seedX = ((i * 73) % 100) / 100.0;
      final seedY = ((i * 37) % 100) / 100.0;
      final y = ((seedY + progress) % 1.0) * size.height;
      final x = (seedX * size.width - progress * 24) % size.width;
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 16), paint);
    }
  }

  @override
  bool shouldRepaint(_RainPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Day / Sunset / Night ambient tint with glowing fireflies at night
class DayNightAtmosphereLayer extends StatefulWidget {
  /// 0 = day, 1 = sunset, 2 = night
  final int phaseIndex;

  const DayNightAtmosphereLayer({super.key, required this.phaseIndex});

  @override
  State<DayNightAtmosphereLayer> createState() =>
      _DayNightAtmosphereLayerState();
}

class _DayNightAtmosphereLayerState extends State<DayNightAtmosphereLayer>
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

  Color get _tintColor {
    switch (widget.phaseIndex) {
      case 1:
        return const Color(0x28FF7043); // Warm Caspian sunset
      case 2:
        return const Color(0x520D1B3E); // Deep Gilan night
      default:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 700),
              color: _tintColor,
            ),
          ),
          if (widget.phaseIndex == 2)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => CustomPaint(
                  painter: _FireflyPainter(_ctrl.value),
                  size: Size.infinite,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FireflyPainter extends CustomPainter {
  final double progress;

  _FireflyPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    const count = 22;
    for (int i = 0; i < count; i++) {
      final baseX = ((i * 53 + 17) % 100) / 100.0 * size.width;
      final baseY = ((i * 31 + 29) % 100) / 100.0 * size.height;
      final phase = progress * 2 * pi + i * 1.1;
      final x = baseX + sin(phase) * 18;
      final y = baseY + cos(phase * 0.8) * 14;
      final glow = (0.35 + 0.65 * ((sin(phase * 1.6) + 1) / 2)).clamp(0.0, 1.0);

      final haloPaint = Paint()
        ..color = const Color(0xFFFFF176).withOpacity(glow * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(Offset(x, y), 6.0, haloPaint);

      final corePaint = Paint()
        ..color = const Color(0xFFFFF9C4).withOpacity(glow);
      canvas.drawCircle(Offset(x, y), 2.1, corePaint);
    }
  }

  @override
  bool shouldRepaint(_FireflyPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

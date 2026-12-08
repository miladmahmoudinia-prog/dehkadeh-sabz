import 'dart:async';

import 'package:flutter/material.dart';

import '../state/farm_controller.dart';
import 'village_screen.dart';

class LoadingScreen extends StatefulWidget {
  final FarmController controller;

  const LoadingScreen({super.key, required this.controller});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  Timer? _navTimer;

  static const _tips = [
    'در حال آماده‌سازی شالیزارهای سرسبز گیلان...',
    'در حال دوشیدن شیر گاوها و جمع‌آوری تخم‌مرغ...',
    'اهالی روستا منتظر سفارش‌های تازه هستند...',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    _navTimer = Timer(const Duration(milliseconds: 2350), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, __, ___) =>
              VillageScreen(controller: widget.controller),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/village_map.webp',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x990D2B1D),
                  Color(0xCC0B1F16),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFFFFD54F),
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black45,
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🌿', style: TextStyle(fontSize: 32)),
                          SizedBox(width: 12),
                          Text(
                            'دهکده سبز',
                            style: TextStyle(
                              color: Color(0xFFFFF8E1),
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('🏡', style: TextStyle(fontSize: 30)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'مزرعه‌داری و دامداری در روستای گیلان',
                      style: TextStyle(
                        color: Color(0xFFD8F3DC),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _animCtrl,
                      builder: (_, __) {
                        final p = _animCtrl.value;
                        final pct = (p * 100).round();
                        final tipIndex = (p * _tips.length)
                            .floor()
                            .clamp(0, _tips.length - 1);
                        return SizedBox(
                          width: 360,
                          child: Column(
                            children: [
                              Container(
                                height: 16,
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0D1B2A),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFFD54F),
                                    width: 1.5,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: LinearProgressIndicator(
                                    value: p,
                                    backgroundColor: Colors.transparent,
                                    valueColor: const AlwaysStoppedAnimation(
                                      Color(0xFF4CAF50),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${_tips[tipIndex]}  $pct%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

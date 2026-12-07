import 'package:flutter/material.dart';

import '../models/farm_models.dart';
import '../state/farm_controller.dart';
import '../widgets/living_effects.dart';
import '../widgets/village_sheets.dart';

class VillageScreen extends StatefulWidget {
  final FarmController controller;

  const VillageScreen({super.key, required this.controller});

  @override
  State<VillageScreen> createState() => _VillageScreenState();
}

class _VillageScreenState extends State<VillageScreen> {
  static const double _mapSize = 1100;
  final TransformationController _transformCtrl = TransformationController();
  bool _centered = false;

  @override
  void dispose() {
    _transformCtrl.dispose();
    super.dispose();
  }

  void _centerMapOnce(Size viewport) {
    if (_centered) return;
    _centered = true;
    final dx = -( _mapSize - viewport.width) / 2;
    final dy = -(_mapSize - viewport.height) / 2;
    _transformCtrl.value = Matrix4.identity()..translate(dx, dy);
  }

  void _onStructureTap(PlacedStructure s) {
    final c = widget.controller;
    if (c.placingType != null) return;

    if (s.isReady(c.nowMs)) {
      c.harvestOrCollect(s);
      return;
    }

    switch (s.type) {
      case StructureType.plot:
        if (!s.isBusy) {
          showPlantSheet(context, c, s);
        }
        break;
      case StructureType.chickenCoop:
      case StructureType.cowBarn:
      case StructureType.kitchen:
        if (!s.isBusy) {
          showProductionSheet(context, c, s);
        }
        break;
      case StructureType.farmhouse:
        showFarmhouseSheet(context, c, s);
        break;
      case StructureType.orangeTree:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final viewport = MediaQuery.of(context).size;
        _centerMapOnce(viewport);

        final sorted = [...c.structures]..sort((a, b) => a.y.compareTo(b.y));

        return Scaffold(
          backgroundColor: const Color(0xFF4B8B3B),
          body: Stack(
            children: [
              // Interactive zoomable & pannable isometric Gilan village map
              InteractiveViewer(
                transformationController: _transformCtrl,
                constrained: false,
                minScale: 0.65,
                maxScale: 2.2,
                boundaryMargin: const EdgeInsets.all(80),
                child: GestureDetector(
                  onTapUp: c.placingType == null
                      ? null
                      : (details) {
                          final local = details.localPosition;
                          c.confirmPlaceAt(
                            local.dx / _mapSize,
                            local.dy / _mapSize,
                          );
                        },
                  child: SizedBox(
                    width: _mapSize,
                    height: _mapSize,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            'assets/images/village_map.webp',
                            fit: BoxFit.cover,
                          ),
                        ),
                        ...sorted.map((s) => _buildStructureOnMap(s, c)),
                        const DriftingCloudsLayer(mapSize: _mapSize),
                      ],
                    ),
                  ),
                ),
              ),

              // Top HUD
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTopHud(c),
                      if (c.placingType != null) ...[
                        const SizedBox(height: 8),
                        _buildPlacingBanner(c),
                      ] else if (c.tutorialHint.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _buildHintBanner(c.tutorialHint),
                      ],
                    ],
                  ),
                ),
              ),

              // Floating toast
              if (c.toastMessage != null)
                Positioned(
                  bottom: 96,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xDD1B4332),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        c.toastMessage!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),

              // Bottom Action Bar
              Positioned(
                left: 12,
                right: 12,
                bottom: 14,
                child: SafeArea(
                  top: false,
                  child: _buildBottomBar(c),
                ),
              ),

              // Level Up overlay
              if (c.levelUpBannerLevel != null) _buildLevelUpOverlay(c),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStructureOnMap(PlacedStructure s, FarmController c) {
    final def = kStructures[s.type]!;
    final left = s.x * _mapSize - def.mapWidth / 2;
    final top = s.y * _mapSize - def.mapHeight / 2;
    final ready = s.isReady(c.nowMs);
    final busy = s.isBusy;

    Widget visual;
    if (s.type == StructureType.plot) {
      visual = _PlotTileWidget(structure: s, nowMs: c.nowMs);
    } else if (s.type == StructureType.orangeTree) {
      visual = GentleSwayWidget(child: _OrangeTreeWidget());
    } else {
      visual = Image.asset(
        def.assetPath!,
        width: def.mapWidth,
        height: def.mapHeight,
        fit: BoxFit.contain,
      );
    }

    return Positioned(
      left: left,
      top: top,
      width: def.mapWidth,
      height: def.mapHeight,
      child: GestureDetector(
        onTap: () => _onStructureTap(s),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            visual,
            // Live chimney smoke for active kitchen or farmhouse
            if (s.type == StructureType.kitchen && busy ||
                s.type == StructureType.farmhouse)
              const Positioned(
                top: -22,
                right: 26,
                child: ChimneySmokeWidget(),
              ),
            // Live roaming chickens / cows around their yard (1..9)
            if (s.isAnimalBuilding)
              Positioned(
                left: -10,
                top: 0,
                child: RoamingAnimalsLayer(
                  count: s.animalCount,
                  emoji: s.type == StructureType.chickenCoop ? '🐔' : '🐄',
                  areaWidth: def.mapWidth + 20,
                  areaHeight: def.mapHeight + 16,
                ),
              ),
            // Level badge on upgraded buildings
            if (s.type != StructureType.plot &&
                s.type != StructureType.orangeTree &&
                s.level > 1)
              Positioned(
                bottom: 4,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xEE1B4332),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFD54F), width: 1.2),
                  ),
                  child: Text(
                    '⭐${s.level}',
                    style: const TextStyle(
                      color: Color(0xFFFFE082),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            if (ready)
              Positioned(
                top: -22,
                child: BouncingBadge(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD54F),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFF5D4037), width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 6),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          kFarmItems[s.activeItem!]!.emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'برداشت!',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3E2723),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (busy)
              Positioned(
                top: -12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.72),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${kFarmItems[s.activeItem!]!.emoji} ${s.remainingSeconds(c.nowMs)}ث',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHud(FarmController c) {
    final xpRatio = (c.xp / c.xpToNextLevel).clamp(0.0, 1.0);
    return Row(
      children: [
        // Level & XP pill
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xEE1B4332),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
            ),
            child: Row(
              children: [
                const Text('⭐', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سطح ${c.level} • دهکده سبز',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: xpRatio,
                          minHeight: 6,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(
                            Color(0xFFFFD54F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Coins pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xEE1B4332),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🪙', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                '${c.coins}',
                style: const TextStyle(
                  color: Color(0xFFFFE082),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHintBanner(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xE6FFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFB300)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF4E342E),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildPlacingBanner(FarmController c) {
    final name = kStructures[c.placingType!]!.name;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xF02E7D32),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '📍 روی هر جای چمن بزن تا «$name» ساخته بشه!',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ),
          TextButton(
            onPressed: c.cancelPlacing,
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFFE082)),
            child: const Text('لغو'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(FarmController c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xF0FFF8E7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF8D6E63), width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionPill(
            emoji: '🔨',
            label: 'ساخت‌وساز',
            color: const Color(0xFF2E7D32),
            onTap: () => showBuildShopSheet(context, c),
          ),
          _ActionPill(
            emoji: '📋',
            label: 'سفارش‌ها',
            color: const Color(0xFFE65100),
            badge: c.readyOrdersCount > 0 ? '${c.readyOrdersCount}' : null,
            onTap: () => showOrdersSheet(context, c),
          ),
          _ActionPill(
            emoji: '🧺',
            label: 'انبار (${c.totalBarnItems})',
            color: const Color(0xFF5D4037),
            onTap: () => showBarnSheet(context, c),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelUpOverlay(FarmController c) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E7),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFFFB300), width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🎉⭐🎉', style: TextStyle(fontSize: 40)),
              const SizedBox(height: 8),
              Text(
                'تبریک! رسیدی به سطح ${c.level}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'پاداش ارتقا: +${c.level * 35} سکه 🪙\nمحصولات و ساختمون‌های جدید رو توی فروشگاه چک کن!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: c.dismissLevelUp,
                child: const Text('ادامه بازی'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final String? badge;
  final VoidCallback onTap;

  const _ActionPill({
    required this.emoji,
    required this.label,
    required this.color,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: -6,
              left: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlotTileWidget extends StatelessWidget {
  final PlacedStructure structure;
  final int nowMs;

  const _PlotTileWidget({required this.structure, required this.nowMs});

  @override
  Widget build(BuildContext context) {
    final busy = structure.isBusy;
    final ready = structure.isReady(nowMs);
    final item = structure.activeItem != null
        ? kFarmItems[structure.activeItem!]
        : null;

    return CustomPaint(
      painter: _IsometricSoilPainter(
        isReady: ready,
        isGrowing: busy && !ready,
        cropColor: item?.color ?? const Color(0xFF795548),
      ),
      child: Center(
        child: busy
            ? Text(
                ready ? item!.emoji : '🌱',
                style: TextStyle(fontSize: ready ? 26 : 20),
              )
            : const Icon(Icons.add, color: Color(0xAAFFF8E1), size: 22),
      ),
    );
  }
}

class _IsometricSoilPainter extends CustomPainter {
  final bool isReady;
  final bool isGrowing;
  final Color cropColor;

  _IsometricSoilPainter({
    required this.isReady,
    required this.isGrowing,
    required this.cropColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 4)
      ..lineTo(size.width - 4, size.height / 2)
      ..lineTo(size.width / 2, size.height - 4)
      ..lineTo(4, size.height / 2)
      ..close();

    final fill = Paint()
      ..color = isReady
          ? cropColor.withOpacity(0.85)
          : isGrowing
              ? const Color(0xFF6D4C41)
              : const Color(0xFF8D6E63);

    final border = Paint()
      ..color = const Color(0xFF4E342E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawPath(path, fill);
    canvas.drawPath(path, border);
  }

  @override
  bool shouldRepaint(covariant _IsometricSoilPainter oldDelegate) =>
      oldDelegate.isReady != isReady ||
      oldDelegate.isGrowing != isGrowing ||
      oldDelegate.cropColor != cropColor;
}

class _OrangeTreeWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF1B5E20), width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4)),
            ],
          ),
          alignment: Alignment.center,
          child: const Text('🍊', style: TextStyle(fontSize: 22)),
        ),
        Container(
          width: 12,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF6D4C41),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}

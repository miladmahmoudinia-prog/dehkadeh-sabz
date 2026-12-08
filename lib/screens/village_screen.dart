import 'dart:math';

import 'package:flutter/material.dart';

import '../models/farm_models.dart';
import '../state/farm_controller.dart';
import '../widgets/golden_pass_sheet.dart';
import '../widgets/living_effects.dart';
import '../widgets/village_extras_sheets.dart';
import '../widgets/village_sheets.dart';

class VillageScreen extends StatefulWidget {
  final FarmController controller;

  const VillageScreen({super.key, required this.controller});

  @override
  State<VillageScreen> createState() => _VillageScreenState();
}

class _VillageScreenState extends State<VillageScreen> {
  static const double _mapSize = 1400;
  final TransformationController _transformCtrl = TransformationController();
  bool _centered = false;
  String? _selectedOrderId;
  String? _harvestToolStructureId;

  @override
  void dispose() {
    _transformCtrl.dispose();
    super.dispose();
  }

  double _computeMinScale(Size viewport) {
    return max(viewport.width / _mapSize, viewport.height / _mapSize)
        .clamp(0.75, 2.0);
  }

  void _centerMapOnce(Size viewport) {
    if (_centered) return;
    _centered = true;
    final initialScale = max(1.0, _computeMinScale(viewport));
    final scaledSize = _mapSize * initialScale;
    final dx = -(scaledSize - viewport.width) / 2;
    final dy = -(scaledSize - viewport.height) / 2;
    _transformCtrl.value = Matrix4.identity()
      ..translate(dx, dy)
      ..scale(initialScale);
  }

  void _onStructureTap(PlacedStructure s) {
    final c = widget.controller;
    if (c.placingType != null || c.movingStructure != null) return;
    if (_selectedOrderId != null) {
      setState(() => _selectedOrderId = null);
    }

    if (s.isReady(c.nowMs)) {
      if (s.isAnimalBuilding) {
        // Show bottom harvest tool bar (Egg Basket / Milk Jug)
        setState(() => _harvestToolStructureId = s.id);
        return;
      }
      c.harvestOrCollect(s);
      return;
    }

    if (_harvestToolStructureId != null) {
      setState(() => _harvestToolStructureId = null);
    }

    switch (s.type) {
      case StructureType.plot:
        if (!s.isBusy) {
          showPlantSheet(context, c, s);
        } else {
          showBusyPlotSheet(context, c, s);
        }
        break;
      case StructureType.chickenCoop:
      case StructureType.cowBarn:
      case StructureType.goatPen:
      case StructureType.dairy:
      case StructureType.mill:
      case StructureType.kitchen:
      case StructureType.grocery:
      case StructureType.carpentry:
      case StructureType.basketWorkshop:
      case StructureType.fishPond:
      case StructureType.caspianPier:
        showProductionSheet(context, c, s);
        break;
      case StructureType.farmhouse:
        showFarmhouseSheet(context, c, s);
        break;
      case StructureType.cottage:
      case StructureType.porchHouse:
        showHousingSheet(context, c, s);
        break;
      case StructureType.orangeTree:
        c.startMoving(s);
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
        final minScale = _computeMinScale(viewport);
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
                minScale: minScale,
                maxScale: max(2.2, minScale + 1.0),
                boundaryMargin: EdgeInsets.zero,
                child: GestureDetector(
                  onTapUp: (c.placingType == null && c.movingStructure == null)
                      ? null
                      : (details) {
                          final local = details.localPosition;
                          if (c.placingType != null) {
                            c.confirmPlaceAt(
                              local.dx / _mapSize,
                              local.dy / _mapSize,
                            );
                          } else if (c.movingStructure != null) {
                            c.confirmMoveAt(
                              local.dx / _mapSize,
                              local.dy / _mapSize,
                            );
                          }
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
                        const CaspianCoastLayer(mapSize: _mapSize),
                        // Locked surrounding land zones
                        ...kLandZones
                            .where((z) => !c.isZoneUnlocked(z.id))
                            .map((z) => _buildLockedZoneOverlay(z, c)),
                        // Micro-scale diverse villagers strolling around the village
                        MicroVillagersLayer(
                          mapSize: _mapSize,
                          onVillagerTap: (name) => c.chatWithVillager(name),
                        ),
                        ...sorted.map((s) => _buildStructureOnMap(s, c)),
                        // Customer villagers with order speech bubbles (up to 3 active orders)
                        ...() {
                          final active = c.orders
                              .where((o) => !o.isCoolingDown(c.nowMs))
                              .take(3)
                              .toList();
                          return List.generate(
                            active.length,
                            (i) => _buildVillagerOnMap(active[i], i, c),
                          );
                        }(),
                        const DriftingCloudsLayer(mapSize: _mapSize),
                      ],
                    ),
                  ),
                ),
              ),

              // Gilan spring rain overlay
              if (c.isRaining)
                const Positioned.fill(child: GilanRainLayer()),

              // Day / Sunset / Night ambient tint & night fireflies
              Positioned.fill(
                child: DayNightAtmosphereLayer(
                  phaseIndex: c.effectiveDayPhaseIndex,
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
                      const SizedBox(height: 6),
                      _buildQuickToolsRow(c),
                      if (c.placingType != null) ...[
                        const SizedBox(height: 8),
                        _buildPlacingBanner(c),
                      ] else if (c.movingStructure != null) ...[
                        const SizedBox(height: 8),
                        _buildMovingBanner(c),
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

              // Bottom Action Bar (hidden when customer/edit/harvest bar is active)
              if (c.movingStructure == null &&
                  _selectedOrderId == null &&
                  _harvestToolStructureId == null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: SafeArea(
                    top: false,
                    child: _buildBottomBar(c),
                  ),
                ),

              // Garden Edit Mode ("تغییرات باغ") bottom bar
              if (c.movingStructure != null) _buildGardenEditBottomBar(c),

              // Customer Order Spotlight & Dark Bottom Bar
              if (_selectedOrderId != null) _buildCustomerOrderOverlay(c),

              // Animal Harvest Tool Bar (Egg Basket / Milk Jug)
              if (_harvestToolStructureId != null)
                _buildAnimalHarvestToolBar(c),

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
      visual = GentleSwayWidget(
        maxAngle: 0.035,
        child: Image.asset(
          def.assetPath!,
          width: def.mapWidth,
          height: def.mapHeight,
          fit: BoxFit.contain,
        ),
      );
    } else if (def.assetPath != null) {
      visual = Image.asset(
        def.assetPath!,
        width: def.mapWidth,
        height: def.mapHeight,
        fit: BoxFit.contain,
      );
    } else {
      visual = Container(
        width: def.mapWidth * 0.86,
        height: def.mapHeight * 0.82,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              def.accentColor.withOpacity(0.95),
              const Color(0xFF1B4332),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFFFE082), width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(def.emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                def.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isMovingThis = c.movingStructure?.id == s.id;
    return Positioned(
      left: left,
      top: top,
      width: def.mapWidth,
      height: def.mapHeight,
      child: GestureDetector(
        onTap: () => _onStructureTap(s),
        onLongPress: () {
          setState(() {
            _selectedOrderId = null;
            _harvestToolStructureId = null;
          });
          c.startMoving(s);
        },
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            visual,
            if (isMovingThis) ...[
              const Positioned(
                top: -14,
                child: Icon(Icons.arrow_upward_rounded,
                    color: Color(0xFF76FF03), size: 24),
              ),
              const Positioned(
                bottom: -14,
                child: Icon(Icons.arrow_downward_rounded,
                    color: Color(0xFF76FF03), size: 24),
              ),
              const Positioned(
                left: -14,
                child: Icon(Icons.arrow_back_rounded,
                    color: Color(0xFF76FF03), size: 24),
              ),
              const Positioned(
                right: -14,
                child: Icon(Icons.arrow_forward_rounded,
                    color: Color(0xFF76FF03), size: 24),
              ),
            ],
            // Live chimney smoke for active kitchen or farmhouse
            if (s.type == StructureType.kitchen && busy ||
                s.type == StructureType.farmhouse)
              const Positioned(
                top: -22,
                right: 26,
                child: ChimneySmokeWidget(),
              ),
            // Live roaming chickens / cows strictly inside their fenced yard (0..5)
            if (s.isAnimalBuilding && s.animalCount > 0)
              Positioned.fill(
                child: RoamingAnimalsLayer(
                  count: s.animalCount,
                  assetPath: s.type == StructureType.chickenCoop
                      ? 'assets/images/chicken.png'
                      : 'assets/images/cow.png',
                  animalSize: s.type == StructureType.chickenCoop ? 28 : 38,
                  areaWidth: def.mapWidth,
                  areaHeight: def.mapHeight,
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
                          kFarmItems[s.readyItems.isNotEmpty
                                  ? s.readyItems.first
                                  : s.activeItem!]!
                              .emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          s.readyItems.length > 1
                              ? 'برداشت (×${s.readyItems.length})'
                              : 'برداشت!',
                          style: const TextStyle(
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
                    '${kFarmItems[s.activeItem!]!.emoji} ${formatDuration(s.remainingSeconds(c.nowMs))}${s.queue.isNotEmpty ? ' (+${s.queue.length})' : ''}',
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

  Widget _buildLockedZoneOverlay(LandZoneDef zone, FarmController c) {
    final left = zone.rect.left * _mapSize;
    final top = zone.rect.top * _mapSize;
    final width = zone.rect.width * _mapSize;
    final height = zone.rect.height * _mapSize;
    final canAfford = c.level >= zone.unlockLevel && c.coins >= zone.cost;

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        onTap: c.placingType != null
            ? null
            : () => showUnlockZoneSheet(context, c, zone),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0x551B4332),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: canAfford
                  ? const Color(0xFFFFD54F)
                  : const Color(0x99FFF8E1),
              width: canAfford ? 2.2 : 1.4,
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xDD1B4332),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFFD54F), width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '🔒 ${zone.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  c.level < zone.unlockLevel
                      ? 'سطح ${zone.unlockLevel} • 🪙 ${zone.cost}'
                      : '🪙 ${zone.cost} باز کردن',
                  style: TextStyle(
                    color: canAfford
                        ? const Color(0xFFFFE082)
                        : Colors.white70,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const List<Offset> _villagerSpots = [
    Offset(0.38, 0.66),
    Offset(0.50, 0.68),
    Offset(0.62, 0.66),
  ];

  Widget _buildVillagerOnMap(VillageOrder order, int slotIndex, FarmController c) {
    final spot = _villagerSpots[slotIndex % _villagerSpots.length];
    final ready = c.canDeliverOrder(order);
    const double charW = 48;
    const double charH = 54;
    final left = spot.dx * _mapSize - charW / 2;
    final top = spot.dy * _mapSize - charH / 2;

    return Positioned(
      left: left,
      top: top,
      width: charW,
      height: charH,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _harvestToolStructureId = null;
            _selectedOrderId = order.id;
          });
        },
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Soft ground shadow
            Positioned(
              bottom: 2,
              child: Container(
                width: 44,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            // Villager sprite with subtle idle sway
            GentleSwayWidget(
              maxAngle: 0.025,
              durationMs: 2200 + slotIndex * 350,
              child: Image.asset(
                order.avatarAsset,
                width: charW,
                height: charH,
                fit: BoxFit.contain,
              ),
            ),
            // Speech bubble above villager head showing requested items & counts
            Positioned(
              top: -42,
              child: BouncingBadge(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: ready ? const Color(0xFFE8F5E9) : const Color(0xFFFFFDF5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ready
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF8D6E63),
                      width: ready ? 2.0 : 1.4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...order.requirements.entries.map((e) {
                        final item = kFarmItems[e.key]!;
                        final have = c.countOf(e.key);
                        final ok = have >= e.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(item.emoji, style: const TextStyle(fontSize: 14)),
                              Text(
                                '×${e.value}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: ok
                                      ? const Color(0xFF1B5E20)
                                      : const Color(0xFFB71C1C),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (ready)
                        const Padding(
                          padding: EdgeInsets.only(right: 3),
                          child: Icon(
                            Icons.check_circle,
                            color: Color(0xFF2E7D32),
                            size: 14,
                          ),
                        ),
                    ],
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
        // Level & XP pill (tappable for Level Info)
        Expanded(
          child: GestureDetector(
            onTap: () => showLevelInfoSheet(context, c),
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
        ),
        const SizedBox(width: 6),
        // Gilan Weather Toggle pill
        GestureDetector(
          onTap: c.toggleWeather,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
            decoration: BoxDecoration(
              color: c.isRaining
                  ? const Color(0xEE1A3A5C)
                  : const Color(0xEE1B4332),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: c.isRaining
                    ? const Color(0xFF81D4FA)
                    : const Color(0xFFFFD54F),
                width: 1.4,
              ),
            ),
            child: Text(
              c.isRaining ? '🌧️' : '☀️',
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ),
        const SizedBox(width: 6),
        // Population pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xEE1B4332),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF81C784), width: 1.4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('👥', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 4),
              Text(
                '${c.population}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        // Coins & Gems pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xEE1B4332),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFD54F), width: 1.4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🪙', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 3),
              Text(
                '${c.coins}',
                style: const TextStyle(
                  color: Color(0xFFFFE082),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              const Text('💎', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 2),
              Text(
                '${c.gems}',
                style: const TextStyle(
                  color: Color(0xFF81D4FA),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        // Golden Ticket / Season Pass button
        InkWell(
          onTap: () => showGoldenPassSheet(context, c),
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8E24AA), Color(0xFFD81B60)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
                ),
                child: const Text('🎫', style: TextStyle(fontSize: 16)),
              ),
              if (c.claimablePassRewardsCount > 0)
                Positioned(
                  top: -5,
                  left: -5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: Text(
                      '${c.claimablePassRewardsCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickToolsRow(FarmController c) {
    final phaseEmoji = switch (c.effectiveDayPhaseIndex) {
      1 => '🌅',
      2 => '🌙',
      _ => '☀️',
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Daily Reward Gift button
        GestureDetector(
          onTap: () => showDailyRewardSheet(context, c),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: c.canClaimDailyReward
                      ? const Color(0xEEE65100)
                      : const Color(0xCC1B4332),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFFD54F),
                    width: 1.3,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🎁', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      c.canClaimDailyReward ? 'جایزه روزانه' : 'روز ${c.dailyStreak}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (c.canClaimDailyReward)
                Positioned(
                  top: -4,
                  left: -4,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.4),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        // Settings & Day/Night cycle button
        GestureDetector(
          onTap: () => showSettingsAndGuideSheet(context, c),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xCC1B4332),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white54, width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(phaseEmoji, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 4),
                const Text('⚙️', style: TextStyle(fontSize: 13)),
              ],
            ),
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

  Widget _buildMovingBanner(FarmController c) {
    final name = kStructures[c.movingStructure!.type]!.name;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xF01565C0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '📍 روی زمین باز بزن تا «$name» منتقل بشه!',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ),
          TextButton(
            onPressed: c.cancelMoving,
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
            emoji: '🏪',
            label: 'دکه',
            color: const Color(0xFF00695C),
            badge: c.roadsideSoldCount > 0 ? '${c.roadsideSoldCount}' : null,
            onTap: () => showRoadsideShopSheet(context, c),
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
    final unlockedStructures = kStructures.values
        .where((s) => s.type != StructureType.farmhouse && s.unlockLevel == c.level)
        .toList();
    final unlockedItems = kFarmItems.values
        .where((item) => item.unlockLevel == c.level)
        .toList();

    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 28),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E7),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFFFB300), width: 3),
            boxShadow: const [
              BoxShadow(color: Colors.black38, blurRadius: 16, offset: Offset(0, 8)),
            ],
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
                'پاداش ارتقا: +${c.level * 45} سکه 🪙 و +2 الماس 💎',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5D4037),
                ),
              ),
              if (unlockedStructures.isNotEmpty || unlockedItems.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'موارد جدید باز شده:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    ...unlockedStructures.map((s) => Chip(
                          backgroundColor: const Color(0xFFE8F5E9),
                          label: Text(
                            '${s.emoji} ${s.name}',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        )),
                    ...unlockedItems.map((item) => Chip(
                          backgroundColor: const Color(0xFFE3F2FD),
                          label: Text(
                            '${item.emoji} ${item.name}',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        )),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: c.dismissLevelUp,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text('ادامه بازی', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGardenEditBottomBar(FarmController c) {
    final s = c.movingStructure;
    if (s == null) return const SizedBox.shrink();
    final def = kStructures[s.type]!;
    return Positioned(
      left: 16,
      right: 16,
      bottom: 14,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xF02B1D12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.open_with, color: Color(0xFFFFD54F), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'جابه‌جایی ${def.name}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const Text(
                      'روی محل جدید در نقشه بزنید',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: c.cancelMoving,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFC62828),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.close, size: 16),
                label: const Text('انصراف', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerOrderOverlay(FarmController c) {
    final orderIndex = c.orders.indexWhere((o) => o.id == _selectedOrderId);
    if (orderIndex < 0) return const SizedBox.shrink();
    final order = c.orders[orderIndex];
    final canDeliver = c.canDeliverOrder(order);

    return Positioned(
      left: 14,
      right: 14,
      bottom: 14,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xF5261A10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFCA28), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    order.customerEmoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'سفارش ${order.customerName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x33FFD54F),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '🪙 ${order.rewardCoins}  •  ⭐ ${order.rewardXp}',
                      style: const TextStyle(
                        color: Color(0xFFFFE082),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () => setState(() => _selectedOrderId = null),
                    icon: const Icon(Icons.close, color: Colors.white70),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: order.requirements.entries.map((entry) {
                  final item = kFarmItems[entry.key]!;
                  final have = c.countOf(entry.key);
                  final ok = have >= entry.value;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: ok
                          ? const Color(0x334CAF50)
                          : const Color(0x33E53935),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ok
                            ? const Color(0xFF66BB6A)
                            : const Color(0xFFEF5350),
                      ),
                    ),
                    child: Text(
                      '${item.emoji} ${item.name}: $have/${entry.value}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () {
                      c.discardOrder(order);
                      setState(() => _selectedOrderId = null);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent.shade100,
                      side: BorderSide(color: Colors.redAccent.shade100),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('رد کردن'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: canDeliver
                          ? () {
                              c.deliverOrder(order);
                              setState(() => _selectedOrderId = null);
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF43A047),
                        disabledBackgroundColor: Colors.white24,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        canDeliver ? 'تحویل سفارش' : 'موجودی کافی نیست',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimalHarvestToolBar(FarmController c) {
    final idx = c.structures.indexWhere((s) => s.id == _harvestToolStructureId);
    if (idx < 0) return const SizedBox.shrink();
    final s = c.structures[idx];
    final def = kStructures[s.type]!;
    final readyCount = s.readyItems.length;

    return Positioned(
      left: 16,
      right: 16,
      bottom: 14,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xF02B1D12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF81C784), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Text('🧺', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      def.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      readyCount > 0
                          ? '$readyCount محصول آماده برداشت'
                          : 'محصول آماده برداشت',
                      style: const TextStyle(
                        color: Color(0xFFA5D6A7),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  c.harvestOrCollect(s);
                  if (s.readyItems.isEmpty && !s.isReady(c.nowMs)) {
                    setState(() => _harvestToolStructureId = null);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF43A047),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('برداشت'),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: () =>
                    setState(() => _harvestToolStructureId = null),
                icon: const Icon(Icons.close, color: Colors.white70),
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
    final prog = structure.progress(nowMs);

    return Stack(
      alignment: Alignment.center,
      children: [
        Image.asset(
          'assets/images/plot_soil.png',
          width: 110,
          height: 82,
          fit: BoxFit.contain,
        ),
        if (!busy)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black26,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, color: Color(0xEEFFF8E1), size: 18),
          )
        else if (ready)
          GentleSwayWidget(
            maxAngle: 0.06,
            durationMs: 1800,
            child: Text(
              item!.emoji,
              style: const TextStyle(
                fontSize: 30,
                shadows: [
                  Shadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
            ),
          )
        else
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                prog > 0.55 ? item!.emoji : '🌱',
                style: TextStyle(fontSize: prog > 0.55 ? 22 : 18),
              ),
              const SizedBox(height: 2),
              SizedBox(
                width: 44,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: prog,
                    minHeight: 4,
                    backgroundColor: Colors.black38,
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFAED581)),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

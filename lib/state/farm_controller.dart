import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/farm_models.dart';

class FarmController extends ChangeNotifier {
  static const String _storageKey = 'dehkadeh_sabz_state_v3';

  final Random _rng = Random();
  Timer? _ticker;

  int coins = 100;
  int level = 1;
  int xp = 0;
  int ordersCompleted = 0;

  int siloLevel = 1;
  int barnLevel = 1;
  int siloCapacity = 30;
  int barnCapacity = 30;

  final Set<String> unlockedZones = {};

  final Map<FarmItemId, int> barn = {
    FarmItemId.rice: 4,
    FarmItemId.tomato: 2,
  };

  static const int maxOrderSlots = 6;
  static const int roadsideSlotCount = 6;

  final List<PlacedStructure> structures = [];
  final List<VillageOrder> orders = [];
  final List<RoadsideSlot> roadsideShop = [];

  StructureType? placingType;
  String? toastMessage;
  int? levelUpBannerLevel;
  int nowMs = DateTime.now().millisecondsSinceEpoch;

  FarmController() {
    _loadOrInit();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      nowMs = DateTime.now().millisecondsSinceEpoch;
      final qChanged = _advanceProductionQueues();
      final oChanged = _advanceOrderCooldowns();
      final rChanged = _advanceRoadsideSales();
      if (qChanged || oChanged || rChanged) {
        _save();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int get xpToNextLevel => 50 + (level - 1) * 45;

  double get speedMultiplier {
    final house = structures.where((s) => s.type == StructureType.farmhouse).firstOrNull;
    final houseLvl = house?.level ?? 1;
    return 1.0 - ((houseLvl - 1) * 0.12).clamp(0.0, 0.45);
  }

  double get treeCoinBonus {
    final count = structures.where((s) => s.type == StructureType.orangeTree).length;
    return 1.0 + (count * 0.05).clamp(0.0, 0.5);
  }

  int get readyOrdersCount => orders.where(canDeliverOrder).length;

  int get roadsideSoldCount =>
      roadsideShop.where((s) => !s.isEmpty && s.sold).length;

  int get siloUsed => barn.entries
      .where((e) => kFarmItems[e.key]!.category == ItemCategory.crop)
      .fold(0, (a, b) => a + b.value);

  int get barnUsed => barn.entries
      .where((e) => kFarmItems[e.key]!.category != ItemCategory.crop)
      .fold(0, (a, b) => a + b.value);

  int get totalBarnItems => siloUsed + barnUsed;

  int get siloUpgradeCost => siloLevel * 80;
  int get barnUpgradeCost => barnLevel * 80;

  bool hasSpaceFor(FarmItemId id, int amount) {
    final isCrop = kFarmItems[id]!.category == ItemCategory.crop;
    return isCrop
        ? (siloUsed + amount <= siloCapacity)
        : (barnUsed + amount <= barnCapacity);
  }

  bool isZoneUnlocked(String zoneId) => unlockedZones.contains(zoneId);

  bool isPointUnlocked(double nx, double ny) {
    final pt = Offset(nx, ny);
    if (kStarterZoneRect.contains(pt)) return true;
    for (final z in kLandZones) {
      if (unlockedZones.contains(z.id) && z.rect.contains(pt)) return true;
    }
    return false;
  }

  bool unlockZone(LandZoneDef zone) {
    if (unlockedZones.contains(zone.id)) return false;
    if (level < zone.unlockLevel) {
      _showToast('برای باز کردن «${zone.name}» باید به سطح ${zone.unlockLevel} برسی!');
      return false;
    }
    if (coins < zone.cost) {
      _showToast('سکه کافی نداری! (${zone.cost} سکه لازمه)');
      return false;
    }
    coins -= zone.cost;
    unlockedZones.add(zone.id);
    _addXp(30);
    HapticFeedback.heavyImpact();
    _showToast('🎉 زمین «${zone.name}» باز شد! حالا می‌تونی توش ساخت‌وساز کنی.');
    _save();
    notifyListeners();
    return true;
  }

  bool upgradeSilo() {
    final cost = siloUpgradeCost;
    if (coins < cost) {
      _showToast('برای ارتقای سیلو $cost سکه لازمه!');
      return false;
    }
    coins -= cost;
    siloLevel += 1;
    siloCapacity += 15;
    _addXp(20);
    HapticFeedback.mediumImpact();
    _showToast('🌾 سیلو ارتقا یافت! ظرفیت جدید: $siloCapacity');
    _save();
    notifyListeners();
    return true;
  }

  bool upgradeBarn() {
    final cost = barnUpgradeCost;
    if (coins < cost) {
      _showToast('برای ارتقای انبار $cost سکه لازمه!');
      return false;
    }
    coins -= cost;
    barnLevel += 1;
    barnCapacity += 15;
    _addXp(20);
    HapticFeedback.mediumImpact();
    _showToast('🧺 انبار ارتقا یافت! ظرفیت جدید: $barnCapacity');
    _save();
    notifyListeners();
    return true;
  }

  bool _advanceProductionQueues() {
    bool changed = false;
    for (final s in structures) {
      if (s.hasProductionQueue && s.isBusy && nowMs >= s.finishAtMs!) {
        final finishedItem = s.activeItem!;
        final qty = s.isAnimalBuilding
            ? s.animalCount.clamp(1, PlacedStructure.maxAnimals)
            : (1 + (s.level >= 6 ? 1 : 0));
        for (int i = 0; i < qty; i++) {
          s.readyItems.add(finishedItem);
        }
        if (s.queue.isNotEmpty) {
          final next = s.queue.removeAt(0);
          final def = kFarmItems[next]!;
          final durationMs = (def.growSeconds * 1000 * speedMultiplier).round();
          s.activeItem = next;
          s.finishAtMs = nowMs + durationMs;
        } else {
          s.activeItem = null;
          s.finishAtMs = null;
        }
        changed = true;
      }
    }
    return changed;
  }

  String get tutorialHint {
    final hasBusyPlot = structures.any((s) => s.type == StructureType.plot && s.isBusy);
    final hasReadyPlot = structures.any((s) => s.type == StructureType.plot && s.isReady(nowMs));
    if (hasReadyPlot) return '🌾 محصول آماده است! روی زمین بزن تا برداشت کنی.';
    if (readyOrdersCount > 0) return '📦 سفارش روستا آماده است! روی دکمه «سفارش‌ها» بزن.';
    if (!hasBusyPlot && ordersCompleted == 0) {
      return '🌱 دهکده تازه شروع شده! روی یکی از زمین‌های خالی بزن و برنج بکار.';
    }
    if (structures.length <= 3) {
      return '🏡 با سکه از «ساخت‌وساز» مرغداری، آشپزخانه و زمین جدید بساز!';
    }
    return '';
  }

  Future<void> _loadOrInit() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        coins = (data['coins'] as num?)?.toInt() ?? 100;
        level = (data['level'] as num?)?.toInt() ?? 1;
        xp = (data['xp'] as num?)?.toInt() ?? 0;
        ordersCompleted = (data['ordersCompleted'] as num?)?.toInt() ?? 0;
        siloLevel = (data['siloLevel'] as num?)?.toInt() ?? 1;
        barnLevel = (data['barnLevel'] as num?)?.toInt() ?? 1;
        siloCapacity = (data['siloCapacity'] as num?)?.toInt() ?? 30;
        barnCapacity = (data['barnCapacity'] as num?)?.toInt() ?? 30;

        unlockedZones.clear();
        for (final z in (data['unlockedZones'] as List<dynamic>? ?? [])) {
          unlockedZones.add(z as String);
        }

        barn.clear();
        final rawBarn = data['barn'] as Map<String, dynamic>? ?? {};
        for (final entry in rawBarn.entries) {
          final id = FarmItemId.values.where((e) => e.name == entry.key).firstOrNull;
          if (id != null) barn[id] = (entry.value as num).toInt();
        }

        structures.clear();
        for (final s in (data['structures'] as List<dynamic>? ?? [])) {
          structures.add(PlacedStructure.fromJson(s as Map<String, dynamic>));
        }

        orders.clear();
        for (final o in (data['orders'] as List<dynamic>? ?? [])) {
          orders.add(VillageOrder.fromJson(o as Map<String, dynamic>));
        }

        roadsideShop.clear();
        for (final r in (data['roadsideShop'] as List<dynamic>? ?? [])) {
          roadsideShop.add(RoadsideSlot.fromJson(r as Map<String, dynamic>));
        }
        while (roadsideShop.length < roadsideSlotCount) {
          roadsideShop.add(RoadsideSlot(index: roadsideShop.length));
        }

        if (structures.isNotEmpty) {
          _advanceProductionQueues();
          _advanceOrderCooldowns();
          _advanceRoadsideSales();
          while (orders.length < maxOrderSlots) {
            orders.add(_generateOrder());
          }
          notifyListeners();
          return;
        }
      } catch (_) {}
    }

    _initStarterVillage();
    _save();
    notifyListeners();
  }

  void _initStarterVillage() {
    coins = 100;
    level = 1;
    xp = 0;
    ordersCompleted = 0;
    siloLevel = 1;
    barnLevel = 1;
    siloCapacity = 30;
    barnCapacity = 30;
    unlockedZones.clear();
    barn
      ..clear()
      ..addAll({
        FarmItemId.rice: 4,
        FarmItemId.tomato: 2,
      });
    structures.clear();
    // Start from scratch: only farmhouse + 2 starter plots in central unlocked zone
    structures.addAll([
      PlacedStructure(id: 'house_1', type: StructureType.farmhouse, x: 0.50, y: 0.40),
      PlacedStructure(id: 'plot_1', type: StructureType.plot, x: 0.42, y: 0.56),
      PlacedStructure(id: 'plot_2', type: StructureType.plot, x: 0.58, y: 0.56),
    ]);
    orders.clear();
    for (int i = 0; i < maxOrderSlots; i++) {
      orders.add(_generateOrder());
    }
    roadsideShop.clear();
    for (int i = 0; i < roadsideSlotCount; i++) {
      roadsideShop.add(RoadsideSlot(index: i));
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'coins': coins,
      'level': level,
      'xp': xp,
      'ordersCompleted': ordersCompleted,
      'siloLevel': siloLevel,
      'barnLevel': barnLevel,
      'siloCapacity': siloCapacity,
      'barnCapacity': barnCapacity,
      'unlockedZones': unlockedZones.toList(),
      'barn': barn.map((k, v) => MapEntry(k.name, v)),
      'structures': structures.map((s) => s.toJson()).toList(),
      'orders': orders.map((o) => o.toJson()).toList(),
      'roadsideShop': roadsideShop.map((r) => r.toJson()).toList(),
    };
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  void _showToast(String msg) {
    toastMessage = msg;
    notifyListeners();
    Future.delayed(const Duration(seconds: 2), () {
      if (toastMessage == msg) {
        toastMessage = null;
        notifyListeners();
      }
    });
  }

  void dismissLevelUp() {
    levelUpBannerLevel = null;
    notifyListeners();
  }

  void _addXp(int amount) {
    xp += amount;
    while (xp >= xpToNextLevel) {
      xp -= xpToNextLevel;
      level += 1;
      coins += level * 35;
      levelUpBannerLevel = level;
      HapticFeedback.heavyImpact();
    }
  }

  int countOf(FarmItemId id) => barn[id] ?? 0;

  bool plantCrop(PlacedStructure plot, FarmItemId cropId) {
    if (plot.isBusy) return false;
    final def = kFarmItems[cropId]!;
    final inSilo = countOf(cropId);
    if (inSilo >= 1) {
      // Hay Day 1-to-2 planting: use 1 unit from Silo
      barn[cropId] = inSilo - 1;
    } else {
      // Emergency seed purchase if Silo has 0 of this crop
      if (coins < def.seedCost) {
        _showToast('توی سیلو نداری و برای خرید بذر ${def.seedCost} سکه لازمه!');
        return false;
      }
      coins -= def.seedCost;
    }
    final durationMs = (def.growSeconds * 1000 * speedMultiplier).round();
    plot.activeItem = cropId;
    plot.finishAtMs = DateTime.now().millisecondsSinceEpoch + durationMs;
    HapticFeedback.lightImpact();
    _showToast(
      inSilo >= 1
          ? '${def.emoji} ${def.name} از سیلو کاشته شد!'
          : '${def.emoji} بذر ${def.name} خریداری و کاشته شد!',
    );
    _save();
    notifyListeners();
    return true;
  }

  bool startProduction(PlacedStructure building, FarmItemId itemId) {
    if (building.isAnimalBuilding && building.animalCount <= 0) {
      final name = building.type == StructureType.chickenCoop ? 'مرغ' : 'گاو';
      _showToast('اینجا خالیه! اول باید حداقل یک $name بخری.');
      return false;
    }
    if (building.isBusy && !building.canEnqueue) {
      _showToast('صف تولید پر شده! (${building.maxQueueSlots} اسلات)');
      return false;
    }
    final def = kFarmItems[itemId]!;
    for (final entry in def.recipe.entries) {
      if (countOf(entry.key) < entry.value) {
        final missing = kFarmItems[entry.key]!;
        _showToast('${missing.name} کافی توی سیلو/انبار نداری!');
        return false;
      }
    }
    for (final entry in def.recipe.entries) {
      barn[entry.key] = countOf(entry.key) - entry.value;
    }
    if (!building.isBusy) {
      final durationMs = (def.growSeconds * 1000 * speedMultiplier).round();
      building.activeItem = itemId;
      building.finishAtMs = DateTime.now().millisecondsSinceEpoch + durationMs;
      _showToast('در حال آماده‌سازی ${def.name}...');
    } else {
      building.queue.add(itemId);
      _showToast('${def.emoji} ${def.name} به صف تولید اضافه شد!');
    }
    HapticFeedback.lightImpact();
    _save();
    notifyListeners();
    return true;
  }

  bool harvestOrCollect(PlacedStructure s) {
    nowMs = DateTime.now().millisecondsSinceEpoch;
    _advanceProductionQueues();
    if (!s.isReady(nowMs)) return false;

    if (s.type == StructureType.plot) {
      final item = s.activeItem!;
      final def = kFarmItems[item]!;
      final yieldAmount = 2 + (s.level >= 5 ? 1 : 0);
      if (!hasSpaceFor(item, yieldAmount)) {
        _showToast('🌾 سیلو پر شده! ($siloUsed/$siloCapacity) ارتقاش بده یا بفروش.');
        return false;
      }
      barn[item] = countOf(item) + yieldAmount;
      s.activeItem = null;
      s.finishAtMs = null;
      _addXp(6);
      HapticFeedback.mediumImpact();
      _showToast('+$yieldAmount ${def.emoji} ${def.name} برداشت شد!');
      _save();
      notifyListeners();
      return true;
    }

    // Collect readyItems from production queue buildings
    if (s.readyItems.isEmpty) return false;
    int collected = 0;
    FarmItemId? lastItem;
    while (s.readyItems.isNotEmpty) {
      final next = s.readyItems.first;
      if (!hasSpaceFor(next, 1)) {
        if (collected == 0) {
          _showToast('🧺 انبار پر شده! ($barnUsed/$barnCapacity) ارتقاش بده یا بفروش.');
          return false;
        }
        break;
      }
      s.readyItems.removeAt(0);
      barn[next] = countOf(next) + 1;
      lastItem = next;
      collected += 1;
    }
    _addXp(10 + collected * 2);
    HapticFeedback.mediumImpact();
    final def = kFarmItems[lastItem!]!;
    _showToast('+$collected ${def.emoji} ${def.name} جمع شد!');
    _save();
    notifyListeners();
    return true;
  }

  int upgradeCostFor(PlacedStructure s) => s.level * 70;

  int nextAnimalCost(PlacedStructure s) =>
      (s.type == StructureType.chickenCoop ? 30 : 60) * (s.animalCount + 1);

  bool buyAnimal(PlacedStructure s) {
    if (!s.isAnimalBuilding) return false;
    if (s.animalCount >= PlacedStructure.maxAnimals) {
      _showToast('ظرفیت کامل شده! (${PlacedStructure.maxAnimals} عدد)');
      return false;
    }
    final cost = nextAnimalCost(s);
    if (coins < cost) {
      _showToast('برای خرید حیوان جدید $cost سکه لازمه!');
      return false;
    }
    coins -= cost;
    s.animalCount += 1;
    _addXp(15);
    HapticFeedback.mediumImpact();
    final animalName = s.type == StructureType.chickenCoop ? 'مرغ محلی' : 'گاو محلی';
    _showToast('$animalName جدید به حیاط اضافه شد! (${s.animalCount}/${PlacedStructure.maxAnimals})');
    _save();
    notifyListeners();
    return true;
  }

  bool upgradeStructure(PlacedStructure s) {
    final cost = upgradeCostFor(s);
    if (s.level >= 9) {
      _showToast('به بالاترین سطح (۹) رسیده! 👑');
      return false;
    }
    if (coins < cost) {
      _showToast('برای ارتقا $cost سکه لازمه!');
      return false;
    }
    coins -= cost;
    s.level += 1;
    _addXp(25);
    HapticFeedback.heavyImpact();
    _showToast('${kStructures[s.type]!.name} به سطح ${s.level}/9 ارتقا یافت! ⭐');
    _save();
    notifyListeners();
    return true;
  }

  void startPlacing(StructureType type) {
    final def = kStructures[type]!;
    if (level < def.unlockLevel) {
      _showToast('در سطح ${def.unlockLevel} باز میشه!');
      return;
    }
    if (coins < def.cost) {
      _showToast('سکه کافی نداری! (${def.cost} سکه)');
      return;
    }
    placingType = type;
    notifyListeners();
  }

  void cancelPlacing() {
    placingType = null;
    notifyListeners();
  }

  void confirmPlaceAt(double normX, double normY) {
    if (placingType == null) return;
    final clampedX = normX.clamp(0.08, 0.92);
    final clampedY = normY.clamp(0.08, 0.92);
    if (!isPointUnlocked(clampedX, clampedY)) {
      _showToast('🔒 این زمین هنوز قفله! اول بازش کن یا توی محدودهٔ باز بساز.');
      return;
    }
    final type = placingType!;
    final def = kStructures[type]!;
    if (coins < def.cost) {
      placingType = null;
      _showToast('سکه کافی نداری!');
      notifyListeners();
      return;
    }
    coins -= def.cost;
    structures.add(
      PlacedStructure(
        id: '${type.name}_${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        x: clampedX,
        y: clampedY,
      ),
    );
    placingType = null;
    _addXp(18);
    HapticFeedback.mediumImpact();
    _showToast('${def.name} ساخته شد! 🎉');
    _save();
    notifyListeners();
  }

  bool canDeliverOrder(VillageOrder order) {
    if (order.isCoolingDown(nowMs) || order.requirements.isEmpty) return false;
    for (final entry in order.requirements.entries) {
      if (countOf(entry.key) < entry.value) return false;
    }
    return true;
  }

  bool _advanceOrderCooldowns() {
    bool changed = false;
    for (int i = 0; i < orders.length; i++) {
      final o = orders[i];
      if (o.cooldownUntilMs != null && nowMs >= o.cooldownUntilMs!) {
        orders[i] = _generateOrder();
        changed = true;
      }
    }
    return changed;
  }

  bool discardOrder(VillageOrder order) {
    final idx = orders.indexWhere((o) => o.id == order.id);
    if (idx < 0 || orders[idx].isCoolingDown(nowMs)) return false;
    orders[idx] = VillageOrder(
      id: 'cool_${DateTime.now().microsecondsSinceEpoch}_$idx',
      customerName: 'در انتظار مشتری جدید...',
      customerEmoji: '⏳',
      avatarIndex: idx % 3,
      requirements: const {},
      rewardCoins: 0,
      rewardXp: 0,
      cooldownUntilMs: DateTime.now().millisecondsSinceEpoch + 30000,
    );
    HapticFeedback.lightImpact();
    _showToast('🗑️ سفارش حذف شد؛ مشتری جدید تا ۳۰ ثانیه دیگه میاد.');
    _save();
    notifyListeners();
    return true;
  }

  bool _advanceRoadsideSales() {
    bool changed = false;
    for (final slot in roadsideShop) {
      if (!slot.isEmpty && !slot.sold && slot.soldAtMs != null && nowMs >= slot.soldAtMs!) {
        slot.sold = true;
        changed = true;
      }
    }
    return changed;
  }

  bool listInRoadsideShop(
    int slotIndex,
    FarmItemId itemId,
    int quantity,
    int totalPrice,
  ) {
    if (slotIndex < 0 || slotIndex >= roadsideShop.length) return false;
    final slot = roadsideShop[slotIndex];
    if (!slot.isEmpty) return false;
    if (quantity <= 0 || countOf(itemId) < quantity) {
      _showToast('موجودی کافی برای فروش نداری!');
      return false;
    }
    final def = kFarmItems[itemId]!;
    final baseValue = (def.sellPrice * quantity).clamp(1, 999999);
    final minPrice = (baseValue * 0.5).round().clamp(1, baseValue);
    final maxPrice = (baseValue * 2.0).round();
    final clampedPrice = totalPrice.clamp(minPrice, maxPrice);

    barn[itemId] = countOf(itemId) - quantity;
    final ratio = clampedPrice / baseValue;
    int delaySec;
    if (ratio <= 1.0) {
      delaySec = 12 + _rng.nextInt(14); // 12-25s (fast sale)
    } else if (ratio <= 1.5) {
      delaySec = 25 + _rng.nextInt(21); // 25-45s (fair)
    } else {
      delaySec = 45 + _rng.nextInt(31); // 45-75s (premium)
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    slot.itemId = itemId;
    slot.quantity = quantity;
    slot.price = clampedPrice;
    slot.listedAtMs = now;
    slot.soldAtMs = now + delaySec * 1000;
    slot.sold = false;

    HapticFeedback.mediumImpact();
    _showToast('🏪 $quantity ${def.emoji} ${def.name} با قیمت $clampedPrice سکه توی دکه گذاشته شد!');
    _save();
    notifyListeners();
    return true;
  }

  bool collectRoadsideSlot(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= roadsideShop.length) return false;
    final slot = roadsideShop[slotIndex];
    if (slot.isEmpty || !slot.sold) return false;
    final earned = slot.price;
    coins += earned;
    _addXp(5);
    slot.clear();
    HapticFeedback.heavyImpact();
    _showToast('🪙 +$earned سکه از دکهٔ کنار جاده جمع شد!');
    _save();
    notifyListeners();
    return true;
  }

  bool cancelRoadsideSlot(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= roadsideShop.length) return false;
    final slot = roadsideShop[slotIndex];
    if (slot.isEmpty || slot.sold) return false;
    final itemId = slot.itemId!;
    if (!hasSpaceFor(itemId, slot.quantity)) {
      _showToast('فضای کافی در سیلو/انبار برای برگرداندن کالا نداری!');
      return false;
    }
    barn[itemId] = countOf(itemId) + slot.quantity;
    slot.clear();
    HapticFeedback.selectionClick();
    _showToast('کالا از دکه برداشته شد و به انبار برگشت.');
    _save();
    notifyListeners();
    return true;
  }

  bool deliverOrder(VillageOrder order) {
    if (!canDeliverOrder(order)) {
      _showToast('محصولات این سفارش هنوز کامل نیست!');
      return false;
    }
    for (final entry in order.requirements.entries) {
      barn[entry.key] = countOf(entry.key) - entry.value;
    }
    final finalCoins = (order.rewardCoins * treeCoinBonus).round();
    coins += finalCoins;
    ordersCompleted += 1;
    _addXp(order.rewardXp);
    final idx = orders.indexWhere((o) => o.id == order.id);
    if (idx >= 0) {
      orders[idx] = _generateOrder();
    }
    HapticFeedback.heavyImpact();
    _showToast('سفارش تحویل داده شد! +$finalCoins سکه 🪙');
    _save();
    notifyListeners();
    return true;
  }

  void sellFromBarn(FarmItemId id) {
    if (countOf(id) <= 0) return;
    final def = kFarmItems[id]!;
    barn[id] = countOf(id) - 1;
    coins += def.sellPrice;
    HapticFeedback.selectionClick();
    _showToast('${def.name} فروخته شد (+${def.sellPrice} سکه)');
    _save();
    notifyListeners();
  }

  VillageOrder _generateOrder() {
    const customers = [
      ('عمو کریم باغدار', '👨‍🌾', 0),
      ('خاله ربابه', '👵', 1),
      ('مَش‌رجب آشپز', '👨‍🍳', 2),
      ('آقا یوسف چای‌کار', '🧔', 0),
      ('ننه گل‌نسا', '🧕', 1),
      ('استاد بهرام نجار', '👷', 2),
    ];
    final customer = customers[_rng.nextInt(customers.length)];
    final available = kFarmItems.values.where((i) => i.unlockLevel <= level).toList();
    final reqCount = level == 1 ? 1 + _rng.nextInt(2) : 2 + _rng.nextInt(2);
    final reqs = <FarmItemId, int>{};
    int baseValue = 0;

    for (int i = 0; i < reqCount; i++) {
      final pick = available[_rng.nextInt(available.length)];
      final qty = pick.category == ItemCategory.crop ? 1 + _rng.nextInt(2) : 1;
      reqs[pick.id] = (reqs[pick.id] ?? 0) + qty;
      baseValue += pick.sellPrice * qty;
    }

    return VillageOrder(
      id: 'ord_${DateTime.now().microsecondsSinceEpoch}_${_rng.nextInt(999)}',
      customerName: customer.$1,
      customerEmoji: customer.$2,
      avatarIndex: customer.$3,
      requirements: reqs,
      rewardCoins: (baseValue * 1.35).round(),
      rewardXp: 15 + (baseValue ~/ 10),
    );
  }
}

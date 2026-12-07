import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/farm_models.dart';

class FarmController extends ChangeNotifier {
  static const String _storageKey = 'dehkadeh_sabz_state_v1';

  final Random _rng = Random();
  Timer? _ticker;

  int coins = 120;
  int level = 1;
  int xp = 0;
  int ordersCompleted = 0;

  final Map<FarmItemId, int> barn = {
    FarmItemId.rice: 4,
    FarmItemId.tomato: 2,
    FarmItemId.tea: 2,
  };

  final List<PlacedStructure> structures = [];
  final List<VillageOrder> orders = [];

  StructureType? placingType;
  String? toastMessage;
  int? levelUpBannerLevel;
  int nowMs = DateTime.now().millisecondsSinceEpoch;

  FarmController() {
    _loadOrInit();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      nowMs = DateTime.now().millisecondsSinceEpoch;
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

  int get totalBarnItems => barn.values.fold(0, (a, b) => a + b);

  String get tutorialHint {
    final hasBusyPlot = structures.any((s) => s.type == StructureType.plot && s.isBusy);
    final hasReadyPlot = structures.any((s) => s.type == StructureType.plot && s.isReady(nowMs));
    if (hasReadyPlot) return '🌾 محصول آماده است! روی زمین بزن تا برداشت کنی.';
    if (readyOrdersCount > 0) return '📦 سفارش روستا آماده است! روی دکمه «سفارش‌ها» بزن.';
    if (!hasBusyPlot && ordersCompleted == 0) {
      return '🌱 روی یکی از زمین‌های خالی بزن و برنج هاشمی بکار!';
    }
    if (ordersCompleted < 2) {
      return '🏡 با سکه می‌تونی از «ساخت‌وساز» زمین، مرغداری و آشپزخانه بخری!';
    }
    return '';
  }

  Future<void> _loadOrInit() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        coins = (data['coins'] as num?)?.toInt() ?? 120;
        level = (data['level'] as num?)?.toInt() ?? 1;
        xp = (data['xp'] as num?)?.toInt() ?? 0;
        ordersCompleted = (data['ordersCompleted'] as num?)?.toInt() ?? 0;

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

        if (structures.isNotEmpty) {
          while (orders.length < 3) {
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
    structures.clear();
    structures.addAll([
      PlacedStructure(id: 'house_1', type: StructureType.farmhouse, x: 0.48, y: 0.27),
      PlacedStructure(id: 'plot_1', type: StructureType.plot, x: 0.34, y: 0.50),
      PlacedStructure(id: 'plot_2', type: StructureType.plot, x: 0.48, y: 0.54),
      PlacedStructure(id: 'plot_3', type: StructureType.plot, x: 0.62, y: 0.50),
      PlacedStructure(id: 'coop_1', type: StructureType.chickenCoop, x: 0.26, y: 0.36),
      PlacedStructure(id: 'kitchen_1', type: StructureType.kitchen, x: 0.72, y: 0.37),
      PlacedStructure(id: 'tree_1', type: StructureType.orangeTree, x: 0.22, y: 0.58),
    ]);
    orders.clear();
    for (int i = 0; i < 3; i++) {
      orders.add(_generateOrder());
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'coins': coins,
      'level': level,
      'xp': xp,
      'ordersCompleted': ordersCompleted,
      'barn': barn.map((k, v) => MapEntry(k.name, v)),
      'structures': structures.map((s) => s.toJson()).toList(),
      'orders': orders.map((o) => o.toJson()).toList(),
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
    if (coins < def.seedCost) {
      _showToast('سکه کافی نداری! (${def.seedCost} سکه لازمه)');
      return false;
    }
    coins -= def.seedCost;
    final durationMs = (def.growSeconds * 1000 * speedMultiplier).round();
    plot.activeItem = cropId;
    plot.finishAtMs = DateTime.now().millisecondsSinceEpoch + durationMs;
    HapticFeedback.lightImpact();
    _showToast('${def.emoji} ${def.name} کاشته شد!');
    _save();
    notifyListeners();
    return true;
  }

  bool startProduction(PlacedStructure building, FarmItemId itemId) {
    if (building.isBusy) return false;
    final def = kFarmItems[itemId]!;
    for (final entry in def.recipe.entries) {
      if (countOf(entry.key) < entry.value) {
        final missing = kFarmItems[entry.key]!;
        _showToast('${missing.name} کافی توی انبار نداری!');
        return false;
      }
    }
    for (final entry in def.recipe.entries) {
      barn[entry.key] = countOf(entry.key) - entry.value;
    }
    final durationMs = (def.growSeconds * 1000 * speedMultiplier).round();
    building.activeItem = itemId;
    building.finishAtMs = DateTime.now().millisecondsSinceEpoch + durationMs;
    HapticFeedback.lightImpact();
    _showToast('در حال آماده‌سازی ${def.name}...');
    _save();
    notifyListeners();
    return true;
  }

  bool harvestOrCollect(PlacedStructure s) {
    nowMs = DateTime.now().millisecondsSinceEpoch;
    if (!s.isReady(nowMs)) return false;
    final item = s.activeItem!;
    final def = kFarmItems[item]!;
    final int yieldAmount;
    if (s.type == StructureType.plot) {
      yieldAmount = 2 + (s.level >= 5 ? 1 : 0);
    } else if (s.isAnimalBuilding) {
      yieldAmount = s.animalCount;
    } else {
      yieldAmount = 1 + (s.level >= 6 ? 1 : 0);
    }
    barn[item] = countOf(item) + yieldAmount;
    s.activeItem = null;
    s.finishAtMs = null;
    _addXp(s.type == StructureType.plot ? 6 : 10 + yieldAmount * 2);
    HapticFeedback.mediumImpact();
    _showToast('+$yieldAmount ${def.emoji} ${def.name} جمع شد!');
    _save();
    notifyListeners();
    return true;
  }

  int upgradeCostFor(PlacedStructure s) => s.level * 70;

  int nextAnimalCost(PlacedStructure s) =>
      (s.type == StructureType.chickenCoop ? 35 : 65) * s.animalCount;

  bool buyAnimal(PlacedStructure s) {
    if (!s.isAnimalBuilding) return false;
    if (s.animalCount >= 9) {
      _showToast('ظرفیت کامل شده! (۹ عدد)');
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
    final animalName = s.type == StructureType.chickenCoop ? 'مرغ محلی 🐔' : 'گاو محلی 🐄';
    _showToast('$animalName جدید اضافه شد! (تعداد: ${s.animalCount}/9)');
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
        x: normX.clamp(0.16, 0.84),
        y: normY.clamp(0.22, 0.78),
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
    for (final entry in order.requirements.entries) {
      if (countOf(entry.key) < entry.value) return false;
    }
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
      ('مَش‌رجب کبابی', '👨‍🍳'),
      ('خاله ربابه', '👵'),
      ('عمو کریم باغدار', '👨‍🌾'),
      ('مغازه‌دار رشت', '🧑‍💼'),
      ('مسافر جاده چالوس', '🚗'),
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
      requirements: reqs,
      rewardCoins: (baseValue * 1.35).round(),
      rewardXp: 15 + (baseValue ~/ 10),
    );
  }
}

import 'package:flutter/material.dart';

enum FarmItemId {
  rice,
  tea,
  tomato,
  eggplant,
  olive,
  egg,
  milk,
  kateh,
  teaPot,
  doogh,
  mirzaGhasemi,
  zeytoonParvardeh,
}

enum ItemCategory { crop, animal, crafted }

class FarmItemDef {
  final FarmItemId id;
  final String name;
  final String emoji;
  final ItemCategory category;
  final int seedCost;
  final int sellPrice;
  final int growSeconds;
  final int unlockLevel;
  final Map<FarmItemId, int> recipe;
  final Color color;

  const FarmItemDef({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    this.seedCost = 0,
    required this.sellPrice,
    required this.growSeconds,
    this.unlockLevel = 1,
    this.recipe = const {},
    required this.color,
  });
}

const Map<FarmItemId, FarmItemDef> kFarmItems = {
  FarmItemId.rice: FarmItemDef(
    id: FarmItemId.rice,
    name: 'برنج هاشمی',
    emoji: '🌾',
    category: ItemCategory.crop,
    seedCost: 4,
    sellPrice: 12,
    growSeconds: 10,
    unlockLevel: 1,
    color: Color(0xFFE6B84C),
  ),
  FarmItemId.tomato: FarmItemDef(
    id: FarmItemId.tomato,
    name: 'گوجه محلی',
    emoji: '🍅',
    category: ItemCategory.crop,
    seedCost: 6,
    sellPrice: 18,
    growSeconds: 14,
    unlockLevel: 1,
    color: Color(0xFFE5534B),
  ),
  FarmItemId.tea: FarmItemDef(
    id: FarmItemId.tea,
    name: 'برگ چای',
    emoji: '🍃',
    category: ItemCategory.crop,
    seedCost: 8,
    sellPrice: 22,
    growSeconds: 18,
    unlockLevel: 1,
    color: Color(0xFF4CAF50),
  ),
  FarmItemId.eggplant: FarmItemDef(
    id: FarmItemId.eggplant,
    name: 'بادمجون گیلانی',
    emoji: '🍆',
    category: ItemCategory.crop,
    seedCost: 10,
    sellPrice: 28,
    growSeconds: 22,
    unlockLevel: 2,
    color: Color(0xFF7E57C2),
  ),
  FarmItemId.olive: FarmItemDef(
    id: FarmItemId.olive,
    name: 'زیتون رودبار',
    emoji: '🫒',
    category: ItemCategory.crop,
    seedCost: 14,
    sellPrice: 38,
    growSeconds: 28,
    unlockLevel: 3,
    color: Color(0xFF7CB342),
  ),
  FarmItemId.egg: FarmItemDef(
    id: FarmItemId.egg,
    name: 'تخم‌مرغ محلی',
    emoji: '🥚',
    category: ItemCategory.animal,
    sellPrice: 24,
    growSeconds: 16,
    unlockLevel: 1,
    recipe: {FarmItemId.rice: 1},
    color: Color(0xFFFFD54F),
  ),
  FarmItemId.milk: FarmItemDef(
    id: FarmItemId.milk,
    name: 'شیر تازه',
    emoji: '🥛',
    category: ItemCategory.animal,
    sellPrice: 34,
    growSeconds: 22,
    unlockLevel: 2,
    recipe: {FarmItemId.rice: 1, FarmItemId.tea: 1},
    color: Color(0xFF64B5F6),
  ),
  FarmItemId.kateh: FarmItemDef(
    id: FarmItemId.kateh,
    name: 'کتهٔ محلی',
    emoji: '🍚',
    category: ItemCategory.crafted,
    sellPrice: 48,
    growSeconds: 16,
    unlockLevel: 1,
    recipe: {FarmItemId.rice: 2},
    color: Color(0xFFFFB74D),
  ),
  FarmItemId.teaPot: FarmItemDef(
    id: FarmItemId.teaPot,
    name: 'چای لاهیجان',
    emoji: '🫖',
    category: ItemCategory.crafted,
    sellPrice: 65,
    growSeconds: 18,
    unlockLevel: 1,
    recipe: {FarmItemId.tea: 2},
    color: Color(0xFFD84315),
  ),
  FarmItemId.doogh: FarmItemDef(
    id: FarmItemId.doogh,
    name: 'دوغ محلی',
    emoji: '🥤',
    category: ItemCategory.crafted,
    sellPrice: 85,
    growSeconds: 20,
    unlockLevel: 2,
    recipe: {FarmItemId.milk: 2},
    color: Color(0xFF29B6F6),
  ),
  FarmItemId.mirzaGhasemi: FarmItemDef(
    id: FarmItemId.mirzaGhasemi,
    name: 'میرزاقاسمی',
    emoji: '🍲',
    category: ItemCategory.crafted,
    sellPrice: 120,
    growSeconds: 25,
    unlockLevel: 2,
    recipe: {FarmItemId.eggplant: 1, FarmItemId.tomato: 1, FarmItemId.egg: 1},
    color: Color(0xFFEF6C00),
  ),
  FarmItemId.zeytoonParvardeh: FarmItemDef(
    id: FarmItemId.zeytoonParvardeh,
    name: 'زیتون پرورده',
    emoji: '🥗',
    category: ItemCategory.crafted,
    sellPrice: 130,
    growSeconds: 24,
    unlockLevel: 3,
    recipe: {FarmItemId.olive: 2},
    color: Color(0xFF558B2F),
  ),
};

enum StructureType {
  farmhouse,
  plot,
  chickenCoop,
  cowBarn,
  kitchen,
  orangeTree,
}

class StructureDef {
  final StructureType type;
  final String name;
  final String description;
  final int cost;
  final int unlockLevel;
  final String? assetPath;
  final double mapWidth;
  final double mapHeight;

  const StructureDef({
    required this.type,
    required this.name,
    required this.description,
    required this.cost,
    this.unlockLevel = 1,
    this.assetPath,
    required this.mapWidth,
    required this.mapHeight,
  });
}

const Map<StructureType, StructureDef> kStructures = {
  StructureType.farmhouse: StructureDef(
    type: StructureType.farmhouse,
    name: 'خونهٔ روستایی',
    description: 'قلب دهکده سبز! با ارتقاش سرعت تولید کل مزرعه بیشتر میشه.',
    cost: 0,
    unlockLevel: 1,
    assetPath: 'assets/images/farmhouse.png',
    mapWidth: 165,
    mapHeight: 165,
  ),
  StructureType.plot: StructureDef(
    type: StructureType.plot,
    name: 'زمین کشاورزی',
    description: 'برای کاشت برنج هاشمی، چای، گوجه، بادمجون و زیتون.',
    cost: 25,
    unlockLevel: 1,
    assetPath: null,
    mapWidth: 96,
    mapHeight: 68,
  ),
  StructureType.chickenCoop: StructureDef(
    type: StructureType.chickenCoop,
    name: 'مرغداری محلی',
    description: 'با دادن برنج به مرغ‌ها، تخم‌مرغ محلی تازه بگیر.',
    cost: 60,
    unlockLevel: 1,
    assetPath: 'assets/images/chicken_coop.png',
    mapWidth: 138,
    mapHeight: 138,
  ),
  StructureType.cowBarn: StructureDef(
    type: StructureType.cowBarn,
    name: 'گاوداری و لبنیاتی',
    description: 'شیر تازهٔ محلی برای تهیهٔ دوغ و سفارش‌های روستا.',
    cost: 120,
    unlockLevel: 2,
    assetPath: 'assets/images/cow_barn.png',
    mapWidth: 150,
    mapHeight: 150,
  ),
  StructureType.kitchen: StructureDef(
    type: StructureType.kitchen,
    name: 'آشپزخانهٔ سنتی',
    description: 'پخت کته، چای لاهیجان، میرزاقاسمی، دوغ و زیتون پرورده.',
    cost: 90,
    unlockLevel: 1,
    assetPath: 'assets/images/kitchen.png',
    mapWidth: 145,
    mapHeight: 145,
  ),
  StructureType.orangeTree: StructureDef(
    type: StructureType.orangeTree,
    name: 'درخت نارنج گیلان',
    description: 'زیبایی دهکده رو زیاد می‌کنه و ۵٪ پاداش سکه به سفارش‌ها میده.',
    cost: 45,
    unlockLevel: 1,
    assetPath: null,
    mapWidth: 74,
    mapHeight: 84,
  ),
};

class PlacedStructure {
  final String id;
  final StructureType type;
  double x; // 0.0 .. 1.0 on map
  double y; // 0.0 .. 1.0 on map
  int level; // 1 .. 9
  int animalCount; // 1 .. 9 for chickenCoop & cowBarn
  FarmItemId? activeItem;
  int? finishAtMs; // epoch ms when crop/production finishes

  PlacedStructure({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    this.level = 1,
    this.animalCount = 1,
    this.activeItem,
    this.finishAtMs,
  });

  bool get isAnimalBuilding =>
      type == StructureType.chickenCoop || type == StructureType.cowBarn;

  bool get isBusy => activeItem != null && finishAtMs != null;

  bool isReady(int nowMs) => isBusy && nowMs >= finishAtMs!;

  double progress(int nowMs) {
    if (!isBusy) return 0;
    final def = kFarmItems[activeItem!]!;
    final totalMs = (def.growSeconds * 1000).clamp(1000, 600000);
    final remaining = (finishAtMs! - nowMs).clamp(0, totalMs);
    return (1.0 - (remaining / totalMs)).clamp(0.0, 1.0);
  }

  int remainingSeconds(int nowMs) {
    if (!isBusy) return 0;
    final diff = finishAtMs! - nowMs;
    if (diff <= 0) return 0;
    return (diff / 1000).ceil();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'x': x,
        'y': y,
        'level': level,
        'animalCount': animalCount,
        'activeItem': activeItem?.name,
        'finishAtMs': finishAtMs,
      };

  factory PlacedStructure.fromJson(Map<String, dynamic> j) => PlacedStructure(
        id: j['id'] as String,
        type: StructureType.values.firstWhere((e) => e.name == j['type']),
        x: (j['x'] as num).toDouble(),
        y: (j['y'] as num).toDouble(),
        level: (j['level'] as num?)?.toInt() ?? 1,
        animalCount: (j['animalCount'] as num?)?.toInt() ?? 1,
        activeItem: j['activeItem'] != null
            ? FarmItemId.values.firstWhere((e) => e.name == j['activeItem'])
            : null,
        finishAtMs: (j['finishAtMs'] as num?)?.toInt(),
      );
}

class VillageOrder {
  final String id;
  final String customerName;
  final String customerEmoji;
  final Map<FarmItemId, int> requirements;
  final int rewardCoins;
  final int rewardXp;

  VillageOrder({
    required this.id,
    required this.customerName,
    required this.customerEmoji,
    required this.requirements,
    required this.rewardCoins,
    required this.rewardXp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'customerEmoji': customerEmoji,
        'requirements': requirements.map((k, v) => MapEntry(k.name, v)),
        'rewardCoins': rewardCoins,
        'rewardXp': rewardXp,
      };

  factory VillageOrder.fromJson(Map<String, dynamic> j) {
    final reqMap = <FarmItemId, int>{};
    final raw = j['requirements'] as Map<String, dynamic>;
    for (final entry in raw.entries) {
      reqMap[FarmItemId.values.firstWhere((e) => e.name == entry.key)] =
          (entry.value as num).toInt();
    }
    return VillageOrder(
      id: j['id'] as String,
      customerName: j['customerName'] as String,
      customerEmoji: j['customerEmoji'] as String,
      requirements: reqMap,
      rewardCoins: (j['rewardCoins'] as num).toInt(),
      rewardXp: (j['rewardXp'] as num).toInt(),
    );
  }
}

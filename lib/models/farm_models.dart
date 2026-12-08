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

String formatDuration(int seconds) {
  if (seconds < 60) return '$secondsث';
  final m = seconds ~/ 60;
  final s = seconds % 60;
  if (s == 0) return '$mدقیقه';
  return '$m:${s.toString().padLeft(2, '0')}';
}

const Map<FarmItemId, FarmItemDef> kFarmItems = {
  FarmItemId.rice: FarmItemDef(
    id: FarmItemId.rice,
    name: 'برنج هاشمی',
    emoji: '🌾',
    category: ItemCategory.crop,
    seedCost: 5,
    sellPrice: 14,
    growSeconds: 60,
    unlockLevel: 1,
    color: Color(0xFFE6B84C),
  ),
  FarmItemId.tomato: FarmItemDef(
    id: FarmItemId.tomato,
    name: 'گوجه محلی',
    emoji: '🍅',
    category: ItemCategory.crop,
    seedCost: 10,
    sellPrice: 28,
    growSeconds: 180,
    unlockLevel: 1,
    color: Color(0xFFE5534B),
  ),
  FarmItemId.tea: FarmItemDef(
    id: FarmItemId.tea,
    name: 'برگ چای',
    emoji: '🍃',
    category: ItemCategory.crop,
    seedCost: 15,
    sellPrice: 42,
    growSeconds: 300,
    unlockLevel: 1,
    color: Color(0xFF4CAF50),
  ),
  FarmItemId.eggplant: FarmItemDef(
    id: FarmItemId.eggplant,
    name: 'بادمجون گیلانی',
    emoji: '🍆',
    category: ItemCategory.crop,
    seedCost: 22,
    sellPrice: 65,
    growSeconds: 600,
    unlockLevel: 2,
    color: Color(0xFF7E57C2),
  ),
  FarmItemId.olive: FarmItemDef(
    id: FarmItemId.olive,
    name: 'زیتون رودبار',
    emoji: '🫒',
    category: ItemCategory.crop,
    seedCost: 30,
    sellPrice: 90,
    growSeconds: 900,
    unlockLevel: 3,
    color: Color(0xFF7CB342),
  ),
  FarmItemId.egg: FarmItemDef(
    id: FarmItemId.egg,
    name: 'تخم‌مرغ محلی',
    emoji: '🥚',
    category: ItemCategory.animal,
    sellPrice: 36,
    growSeconds: 240,
    unlockLevel: 1,
    recipe: {FarmItemId.rice: 1},
    color: Color(0xFFFFD54F),
  ),
  FarmItemId.milk: FarmItemDef(
    id: FarmItemId.milk,
    name: 'شیر تازه',
    emoji: '🥛',
    category: ItemCategory.animal,
    sellPrice: 62,
    growSeconds: 480,
    unlockLevel: 2,
    recipe: {FarmItemId.rice: 1, FarmItemId.tea: 1},
    color: Color(0xFF64B5F6),
  ),
  FarmItemId.kateh: FarmItemDef(
    id: FarmItemId.kateh,
    name: 'کتهٔ محلی',
    emoji: '🍚',
    category: ItemCategory.crafted,
    sellPrice: 68,
    growSeconds: 300,
    unlockLevel: 1,
    recipe: {FarmItemId.rice: 2},
    color: Color(0xFFFFB74D),
  ),
  FarmItemId.teaPot: FarmItemDef(
    id: FarmItemId.teaPot,
    name: 'چای لاهیجان',
    emoji: '🫖',
    category: ItemCategory.crafted,
    sellPrice: 110,
    growSeconds: 420,
    unlockLevel: 1,
    recipe: {FarmItemId.tea: 2},
    color: Color(0xFFD84315),
  ),
  FarmItemId.doogh: FarmItemDef(
    id: FarmItemId.doogh,
    name: 'دوغ محلی',
    emoji: '🥤',
    category: ItemCategory.crafted,
    sellPrice: 165,
    growSeconds: 600,
    unlockLevel: 2,
    recipe: {FarmItemId.milk: 2},
    color: Color(0xFF29B6F6),
  ),
  FarmItemId.mirzaGhasemi: FarmItemDef(
    id: FarmItemId.mirzaGhasemi,
    name: 'میرزاقاسمی',
    emoji: '🍲',
    category: ItemCategory.crafted,
    sellPrice: 240,
    growSeconds: 900,
    unlockLevel: 2,
    recipe: {FarmItemId.eggplant: 1, FarmItemId.tomato: 1, FarmItemId.egg: 1},
    color: Color(0xFFEF6C00),
  ),
  FarmItemId.zeytoonParvardeh: FarmItemDef(
    id: FarmItemId.zeytoonParvardeh,
    name: 'زیتون پرورده',
    emoji: '🥗',
    category: ItemCategory.crafted,
    sellPrice: 280,
    growSeconds: 1200,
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
    assetPath: 'assets/images/plot_soil.png',
    mapWidth: 110,
    mapHeight: 82,
  ),
  StructureType.chickenCoop: StructureDef(
    type: StructureType.chickenCoop,
    name: 'مرغداری محلی',
    description: 'لونهٔ خالی می‌سازی و تا ۵ مرغ یکی‌یکی می‌خری.',
    cost: 60,
    unlockLevel: 1,
    assetPath: 'assets/images/chicken_coop.png',
    mapWidth: 158,
    mapHeight: 158,
  ),
  StructureType.cowBarn: StructureDef(
    type: StructureType.cowBarn,
    name: 'گاوداری و لبنیاتی',
    description: 'طویلهٔ خالی می‌سازی و تا ۵ گاو یکی‌یکی می‌خری.',
    cost: 120,
    unlockLevel: 2,
    assetPath: 'assets/images/cow_barn.png',
    mapWidth: 168,
    mapHeight: 168,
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
    assetPath: 'assets/images/orange_tree.png',
    mapWidth: 98,
    mapHeight: 112,
  ),
};

class LandZoneDef {
  final String id;
  final String name;
  final Rect rect; // normalized 0.0 .. 1.0 on map
  final int cost;
  final int unlockLevel;

  const LandZoneDef({
    required this.id,
    required this.name,
    required this.rect,
    required this.cost,
    required this.unlockLevel,
  });
}

/// Central starter zone (always unlocked): Rect.fromLTRB(0.28, 0.28, 0.72, 0.72)
const Rect kStarterZoneRect = Rect.fromLTRB(0.28, 0.28, 0.72, 0.72);

const List<LandZoneDef> kLandZones = [
  LandZoneDef(
    id: 'zone_west',
    name: 'باغچهٔ غربی',
    rect: Rect.fromLTRB(0.06, 0.28, 0.27, 0.72),
    cost: 120,
    unlockLevel: 1,
  ),
  LandZoneDef(
    id: 'zone_east',
    name: 'دشت شرقی',
    rect: Rect.fromLTRB(0.73, 0.28, 0.94, 0.72),
    cost: 160,
    unlockLevel: 1,
  ),
  LandZoneDef(
    id: 'zone_north',
    name: 'تپهٔ شمالی',
    rect: Rect.fromLTRB(0.28, 0.06, 0.72, 0.27),
    cost: 240,
    unlockLevel: 2,
  ),
  LandZoneDef(
    id: 'zone_south',
    name: 'حاشیهٔ رودخانه',
    rect: Rect.fromLTRB(0.28, 0.73, 0.72, 0.94),
    cost: 300,
    unlockLevel: 2,
  ),
  LandZoneDef(
    id: 'zone_nw',
    name: 'شالیزار شمال‌غرب',
    rect: Rect.fromLTRB(0.06, 0.06, 0.27, 0.27),
    cost: 420,
    unlockLevel: 3,
  ),
  LandZoneDef(
    id: 'zone_ne',
    name: 'باغ چای شمال‌شرق',
    rect: Rect.fromLTRB(0.73, 0.06, 0.94, 0.27),
    cost: 520,
    unlockLevel: 3,
  ),
];

class PlacedStructure {
  static const int maxAnimals = 5;

  final String id;
  final StructureType type;
  double x; // 0.0 .. 1.0 on map
  double y; // 0.0 .. 1.0 on map
  int level; // 1 .. 9
  int animalCount; // 0 .. 5 for chickenCoop & cowBarn
  FarmItemId? activeItem;
  int? finishAtMs; // epoch ms when crop/production finishes
  final List<FarmItemId> queue; // waiting items in production queue
  final List<FarmItemId> readyItems; // finished items ready to collect

  PlacedStructure({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    this.level = 1,
    this.animalCount = 0,
    this.activeItem,
    this.finishAtMs,
    List<FarmItemId>? queue,
    List<FarmItemId>? readyItems,
  })  : queue = queue ?? [],
        readyItems = readyItems ?? [];

  bool get isAnimalBuilding =>
      type == StructureType.chickenCoop || type == StructureType.cowBarn;

  bool get hasProductionQueue =>
      type == StructureType.kitchen || isAnimalBuilding;

  int get maxQueueSlots => (2 + ((level - 1) ~/ 2)).clamp(2, 5);

  int get usedQueueSlots => (isBusy ? 1 : 0) + queue.length;

  bool get canEnqueue => hasProductionQueue && usedQueueSlots < maxQueueSlots;

  bool get isBusy => activeItem != null && finishAtMs != null;

  bool isReady(int nowMs) =>
      readyItems.isNotEmpty || (isBusy && nowMs >= finishAtMs!);

  double progress(int nowMs) {
    if (!isBusy) return 0;
    final def = kFarmItems[activeItem!]!;
    final totalMs = (def.growSeconds * 1000).clamp(1000, 3600000);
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
        'queue': queue.map((e) => e.name).toList(),
        'readyItems': readyItems.map((e) => e.name).toList(),
      };

  factory PlacedStructure.fromJson(Map<String, dynamic> j) => PlacedStructure(
        id: j['id'] as String,
        type: StructureType.values.firstWhere((e) => e.name == j['type']),
        x: (j['x'] as num).toDouble(),
        y: (j['y'] as num).toDouble(),
        level: (j['level'] as num?)?.toInt() ?? 1,
        animalCount: (j['animalCount'] as num?)?.toInt() ?? 0,
        activeItem: j['activeItem'] != null
            ? FarmItemId.values.firstWhere((e) => e.name == j['activeItem'])
            : null,
        finishAtMs: (j['finishAtMs'] as num?)?.toInt(),
        queue: (j['queue'] as List<dynamic>? ?? [])
            .map((e) => FarmItemId.values.firstWhere((x) => x.name == e))
            .toList(),
        readyItems: (j['readyItems'] as List<dynamic>? ?? [])
            .map((e) => FarmItemId.values.firstWhere((x) => x.name == e))
            .toList(),
      );
}

class VillageOrder {
  final String id;
  final String customerName;
  final String customerEmoji;
  final int avatarIndex; // 0, 1, 2 -> villager_1..3.png
  final Map<FarmItemId, int> requirements;
  final int rewardCoins;
  final int rewardXp;
  final int? cooldownUntilMs;

  VillageOrder({
    required this.id,
    required this.customerName,
    required this.customerEmoji,
    this.avatarIndex = 0,
    required this.requirements,
    required this.rewardCoins,
    required this.rewardXp,
    this.cooldownUntilMs,
  });

  bool isCoolingDown(int nowMs) =>
      cooldownUntilMs != null && nowMs < cooldownUntilMs!;

  int cooldownRemainingSeconds(int nowMs) {
    if (cooldownUntilMs == null) return 0;
    final diff = cooldownUntilMs! - nowMs;
    if (diff <= 0) return 0;
    return (diff / 1000).ceil();
  }

  String get avatarAsset => 'assets/images/villager_${(avatarIndex % 3) + 1}.png';

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'customerEmoji': customerEmoji,
        'avatarIndex': avatarIndex,
        'requirements': requirements.map((k, v) => MapEntry(k.name, v)),
        'rewardCoins': rewardCoins,
        'rewardXp': rewardXp,
        'cooldownUntilMs': cooldownUntilMs,
      };

  factory VillageOrder.fromJson(Map<String, dynamic> j) {
    final reqMap = <FarmItemId, int>{};
    final raw = j['requirements'] as Map<String, dynamic>? ?? {};
    for (final entry in raw.entries) {
      reqMap[FarmItemId.values.firstWhere((e) => e.name == entry.key)] =
          (entry.value as num).toInt();
    }
    return VillageOrder(
      id: j['id'] as String,
      customerName: j['customerName'] as String,
      customerEmoji: j['customerEmoji'] as String,
      avatarIndex: (j['avatarIndex'] as num?)?.toInt() ?? 0,
      requirements: reqMap,
      rewardCoins: (j['rewardCoins'] as num).toInt(),
      rewardXp: (j['rewardXp'] as num).toInt(),
      cooldownUntilMs: (j['cooldownUntilMs'] as num?)?.toInt(),
    );
  }
}

class RoadsideSlot {
  final int index;
  FarmItemId? itemId;
  int quantity;
  int price;
  int? listedAtMs;
  int? soldAtMs;
  bool sold;

  RoadsideSlot({
    required this.index,
    this.itemId,
    this.quantity = 0,
    this.price = 0,
    this.listedAtMs,
    this.soldAtMs,
    this.sold = false,
  });

  bool get isEmpty => itemId == null || quantity <= 0;

  void clear() {
    itemId = null;
    quantity = 0;
    price = 0;
    listedAtMs = null;
    soldAtMs = null;
    sold = false;
  }

  Map<String, dynamic> toJson() => {
        'index': index,
        'itemId': itemId?.name,
        'quantity': quantity,
        'price': price,
        'listedAtMs': listedAtMs,
        'soldAtMs': soldAtMs,
        'sold': sold,
      };

  factory RoadsideSlot.fromJson(Map<String, dynamic> j) => RoadsideSlot(
        index: (j['index'] as num).toInt(),
        itemId: j['itemId'] != null
            ? FarmItemId.values.firstWhere((e) => e.name == j['itemId'])
            : null,
        quantity: (j['quantity'] as num?)?.toInt() ?? 0,
        price: (j['price'] as num?)?.toInt() ?? 0,
        listedAtMs: (j['listedAtMs'] as num?)?.toInt(),
        soldAtMs: (j['soldAtMs'] as num?)?.toInt(),
        sold: (j['sold'] as bool?) ?? false,
      );
}

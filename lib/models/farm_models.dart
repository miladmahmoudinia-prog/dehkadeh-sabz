import 'package:flutter/material.dart';

enum DayTimePhase { auto, day, sunset, night }

enum FarmItemId {
  wheat,
  corn,
  potato,
  rice,
  tea,
  tomato,
  eggplant,
  olive,
  reed,
  egg,
  milk,
  wool,
  trout,
  whiteFish,
  vinegar,
  yogurt,
  cheese,
  flour,
  bread,
  tomatoPaste,
  chair,
  kateh,
  teaPot,
  doogh,
  mirzaGhasemi,
  zeytoonParvardeh,
  wovenBasket,
  strawHat,
  smokedFish,
}

enum ItemCategory { crop, animal, crafted }

enum UpgradeToolId { axe, rope, brick, trowel, nail, plank }

class UpgradeToolDef {
  final UpgradeToolId id;
  final String name;
  final String emoji;

  const UpgradeToolDef({
    required this.id,
    required this.name,
    required this.emoji,
  });
}

const Map<UpgradeToolId, UpgradeToolDef> kUpgradeTools = {
  UpgradeToolId.axe: UpgradeToolDef(
    id: UpgradeToolId.axe,
    name: 'تبر',
    emoji: '🪓',
  ),
  UpgradeToolId.rope: UpgradeToolDef(
    id: UpgradeToolId.rope,
    name: 'طناب',
    emoji: '🪢',
  ),
  UpgradeToolId.brick: UpgradeToolDef(
    id: UpgradeToolId.brick,
    name: 'آجر',
    emoji: '🧱',
  ),
  UpgradeToolId.trowel: UpgradeToolDef(
    id: UpgradeToolId.trowel,
    name: 'ماله',
    emoji: '⛏️',
  ),
  UpgradeToolId.nail: UpgradeToolDef(
    id: UpgradeToolId.nail,
    name: 'تیرآهن',
    emoji: '🔩',
  ),
  UpgradeToolId.plank: UpgradeToolDef(
    id: UpgradeToolId.plank,
    name: 'تخته چوب',
    emoji: '🪵',
  ),
};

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
  FarmItemId.wheat: FarmItemDef(
    id: FarmItemId.wheat,
    name: 'گندم',
    emoji: '🌾',
    category: ItemCategory.crop,
    seedCost: 4,
    sellPrice: 12,
    growSeconds: 45,
    unlockLevel: 1,
    color: Color(0xFFFBC02D),
  ),
  FarmItemId.corn: FarmItemDef(
    id: FarmItemId.corn,
    name: 'ذرت',
    emoji: '🌽',
    category: ItemCategory.crop,
    seedCost: 8,
    sellPrice: 22,
    growSeconds: 120,
    unlockLevel: 2,
    color: Color(0xFFFFCA28),
  ),
  FarmItemId.potato: FarmItemDef(
    id: FarmItemId.potato,
    name: 'سیب‌زمینی',
    emoji: '🥔',
    category: ItemCategory.crop,
    seedCost: 12,
    sellPrice: 34,
    growSeconds: 180,
    unlockLevel: 3,
    color: Color(0xFFD7A86E),
  ),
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
    unlockLevel: 6,
    color: Color(0xFF7CB342),
  ),
  FarmItemId.reed: FarmItemDef(
    id: FarmItemId.reed,
    name: 'نی حصیربافی',
    emoji: '🌿',
    category: ItemCategory.crop,
    seedCost: 18,
    sellPrice: 52,
    growSeconds: 420,
    unlockLevel: 3,
    color: Color(0xFF8BC34A),
  ),
  FarmItemId.egg: FarmItemDef(
    id: FarmItemId.egg,
    name: 'تخم‌مرغ محلی',
    emoji: '🥚',
    category: ItemCategory.animal,
    sellPrice: 36,
    growSeconds: 240,
    unlockLevel: 1,
    recipe: {FarmItemId.wheat: 1},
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
    recipe: {FarmItemId.corn: 1},
    color: Color(0xFF64B5F6),
  ),
  FarmItemId.wool: FarmItemDef(
    id: FarmItemId.wool,
    name: 'پشم بز',
    emoji: '🧶',
    category: ItemCategory.animal,
    sellPrice: 88,
    growSeconds: 600,
    unlockLevel: 3,
    recipe: {FarmItemId.potato: 1},
    color: Color(0xFFECEFF1),
  ),
  FarmItemId.trout: FarmItemDef(
    id: FarmItemId.trout,
    name: 'ماهی قزل‌آلا',
    emoji: '🐟',
    category: ItemCategory.animal,
    sellPrice: 95,
    growSeconds: 540,
    unlockLevel: 5,
    recipe: {FarmItemId.rice: 1},
    color: Color(0xFF26C6DA),
  ),
  FarmItemId.whiteFish: FarmItemDef(
    id: FarmItemId.whiteFish,
    name: 'ماهی سفید خزر',
    emoji: '🐠',
    category: ItemCategory.animal,
    sellPrice: 145,
    growSeconds: 780,
    unlockLevel: 7,
    recipe: {FarmItemId.reed: 1},
    color: Color(0xFF0288D1),
  ),
  FarmItemId.vinegar: FarmItemDef(
    id: FarmItemId.vinegar,
    name: 'سرکه خانگی',
    emoji: '🍶',
    category: ItemCategory.crafted,
    sellPrice: 54,
    growSeconds: 300,
    unlockLevel: 2,
    recipe: {FarmItemId.wheat: 1, FarmItemId.tomato: 1},
    color: Color(0xFF8D6E63),
  ),
  FarmItemId.yogurt: FarmItemDef(
    id: FarmItemId.yogurt,
    name: 'ماست محلی',
    emoji: '🥣',
    category: ItemCategory.crafted,
    sellPrice: 120,
    growSeconds: 1200, // 20 دقیقه
    unlockLevel: 2,
    recipe: {FarmItemId.milk: 1},
    color: Color(0xFFE1F5FE),
  ),
  FarmItemId.cheese: FarmItemDef(
    id: FarmItemId.cheese,
    name: 'پنیر تبریزی',
    emoji: '🧀',
    category: ItemCategory.crafted,
    sellPrice: 210,
    growSeconds: 1800, // 30 دقیقه
    unlockLevel: 3,
    recipe: {FarmItemId.milk: 1, FarmItemId.vinegar: 1},
    color: Color(0xFFFFEE58),
  ),
  FarmItemId.flour: FarmItemDef(
    id: FarmItemId.flour,
    name: 'آرد گندم',
    emoji: '🥡',
    category: ItemCategory.crafted,
    sellPrice: 44,
    growSeconds: 180,
    unlockLevel: 1,
    recipe: {FarmItemId.wheat: 2},
    color: Color(0xFFF5F5F5),
  ),
  FarmItemId.bread: FarmItemDef(
    id: FarmItemId.bread,
    name: 'نون تنوری',
    emoji: '🫓',
    category: ItemCategory.crafted,
    sellPrice: 85,
    growSeconds: 240,
    unlockLevel: 1,
    recipe: {FarmItemId.flour: 1},
    color: Color(0xFFD4A373),
  ),
  FarmItemId.tomatoPaste: FarmItemDef(
    id: FarmItemId.tomatoPaste,
    name: 'رب گوجه',
    emoji: '🥫',
    category: ItemCategory.crafted,
    sellPrice: 98,
    growSeconds: 360,
    unlockLevel: 2,
    recipe: {FarmItemId.tomato: 2},
    color: Color(0xFFC62828),
  ),
  FarmItemId.chair: FarmItemDef(
    id: FarmItemId.chair,
    name: 'صندلی چوبی',
    emoji: '🪑',
    category: ItemCategory.crafted,
    sellPrice: 175,
    growSeconds: 540,
    unlockLevel: 4,
    recipe: {FarmItemId.reed: 2},
    color: Color(0xFF8D6E63),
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
    unlockLevel: 2,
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
    unlockLevel: 4,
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
    unlockLevel: 5,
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
    unlockLevel: 6,
    recipe: {FarmItemId.olive: 2},
    color: Color(0xFF558B2F),
  ),
  FarmItemId.wovenBasket: FarmItemDef(
    id: FarmItemId.wovenBasket,
    name: 'سبد حصیری گیلان',
    emoji: '🧺',
    category: ItemCategory.crafted,
    sellPrice: 155,
    growSeconds: 480,
    unlockLevel: 3,
    recipe: {FarmItemId.reed: 2},
    color: Color(0xFFA1887F),
  ),
  FarmItemId.strawHat: FarmItemDef(
    id: FarmItemId.strawHat,
    name: 'کلاه حصیری',
    emoji: '👒',
    category: ItemCategory.crafted,
    sellPrice: 230,
    growSeconds: 720,
    unlockLevel: 5,
    recipe: {FarmItemId.reed: 3},
    color: Color(0xFFD4A373),
  ),
  FarmItemId.smokedFish: FarmItemDef(
    id: FarmItemId.smokedFish,
    name: 'ماهی دودی گیلان',
    emoji: '🍱',
    category: ItemCategory.crafted,
    sellPrice: 360,
    growSeconds: 1080,
    unlockLevel: 7,
    recipe: {FarmItemId.whiteFish: 1, FarmItemId.rice: 2},
    color: Color(0xFF5D4037),
  ),
};

enum BuildCategory {
  housing,
  farming,
  food,
  craft,
  decor,
}

extension BuildCategoryX on BuildCategory {
  String get label {
    switch (this) {
      case BuildCategory.housing:
        return '🏠 مسکونی';
      case BuildCategory.farming:
        return '🌾 کشاورزی و شیلات';
      case BuildCategory.food:
        return '🍲 دامداری و آشپزی';
      case BuildCategory.craft:
        return '🧺 صنایع دستی';
      case BuildCategory.decor:
        return '🌳 تزئینی';
    }
  }
}

enum StructureType {
  farmhouse,
  cottage,
  porchHouse,
  plot,
  chickenCoop,
  cowBarn,
  goatPen,
  dairy,
  mill,
  kitchen,
  grocery,
  carpentry,
  basketWorkshop,
  fishPond,
  caspianPier,
  orangeTree,
}

class StructureDef {
  final StructureType type;
  final BuildCategory category;
  final String name;
  final String emoji;
  final String description;
  final int cost;
  final int unlockLevel;
  final int baseMaxCount;
  final int extraPerTwoLevels;
  final int basePopulation;
  final Color accentColor;
  final String? assetPath;
  final double mapWidth;
  final double mapHeight;

  const StructureDef({
    required this.type,
    required this.category,
    required this.name,
    required this.emoji,
    required this.description,
    required this.cost,
    this.unlockLevel = 1,
    this.baseMaxCount = 2,
    this.extraPerTwoLevels = 1,
    this.basePopulation = 0,
    this.accentColor = const Color(0xFF2E7D32),
    this.assetPath,
    required this.mapWidth,
    required this.mapHeight,
  });

  int maxCountAtLevel(int playerLevel) {
    if (playerLevel < unlockLevel) return 0;
    final steps = ((playerLevel - unlockLevel) ~/ 2);
    return baseMaxCount + steps * extraPerTwoLevels;
  }

  /// Returns the next level at which an additional unit of this structure unlocks,
  /// or null if no further units unlock.
  int? nextUnlockLevel(int playerLevel) {
    if (playerLevel < unlockLevel) return unlockLevel;
    if (extraPerTwoLevels <= 0) return null;
    final currentSteps = ((playerLevel - unlockLevel) ~/ 2);
    return unlockLevel + (currentSteps + 1) * 2;
  }
}

const Map<StructureType, StructureDef> kStructures = {
  StructureType.farmhouse: StructureDef(
    type: StructureType.farmhouse,
    category: BuildCategory.housing,
    name: 'خونهٔ روستایی',
    emoji: '🏡',
    description: 'قلب دهکده سبز! با ارتقاش سرعت تولید کل مزرعه بیشتر میشه.',
    cost: 0,
    unlockLevel: 1,
    baseMaxCount: 1,
    extraPerTwoLevels: 0,
    basePopulation: 4,
    accentColor: Color(0xFF2E7D32),
    assetPath: 'assets/images/farmhouse.png',
    mapWidth: 165,
    mapHeight: 165,
  ),
  StructureType.cottage: StructureDef(
    type: StructureType.cottage,
    category: BuildCategory.housing,
    name: 'کلبهٔ چوبی گیلانی',
    emoji: '🛖',
    description: 'جمعیت دهکده رو زیاد می‌کنه (+۵ نفر در هر سطح). قابل ارتقا تا سطح ۹!',
    cost: 55,
    unlockLevel: 1,
    baseMaxCount: 2,
    extraPerTwoLevels: 1,
    basePopulation: 5,
    accentColor: Color(0xFF8D6E63),
    assetPath: 'assets/images/cottage.png',
    mapWidth: 112,
    mapHeight: 112,
  ),
  StructureType.porchHouse: StructureDef(
    type: StructureType.porchHouse,
    category: BuildCategory.housing,
    name: 'خانهٔ ایوان‌دار شمالی',
    emoji: '🏘️',
    description: 'عمارت دلباز گیلانی با ظرفیت بالای جمعیت (+۱۲ نفر در هر سطح).',
    cost: 280,
    unlockLevel: 6,
    baseMaxCount: 2,
    extraPerTwoLevels: 1,
    basePopulation: 12,
    accentColor: Color(0xFF5D4037),
    assetPath: 'assets/images/porch_house.png',
    mapWidth: 132,
    mapHeight: 128,
  ),
  StructureType.plot: StructureDef(
    type: StructureType.plot,
    category: BuildCategory.farming,
    name: 'زمین کشاورزی',
    emoji: '🌾',
    description: 'برای کاشت برنج هاشمی، چای، گوجه، نی حصیر، بادمجون و زیتون.',
    cost: 25,
    unlockLevel: 1,
    baseMaxCount: 4,
    extraPerTwoLevels: 2,
    accentColor: Color(0xFF689F38),
    assetPath: 'assets/images/plot_soil.png',
    mapWidth: 110,
    mapHeight: 82,
  ),
  StructureType.fishPond: StructureDef(
    type: StructureType.fishPond,
    category: BuildCategory.farming,
    name: 'استخر پرورش ماهی',
    emoji: '🐟',
    description: 'پرورش ماهی قزل‌آلای تازه در دل دهکدهٔ سبز.',
    cost: 190,
    unlockLevel: 5,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFF0097A7),
    assetPath: 'assets/images/fish_pond.png',
    mapWidth: 134,
    mapHeight: 110,
  ),
  StructureType.caspianPier: StructureDef(
    type: StructureType.caspianPier,
    category: BuildCategory.farming,
    name: 'اسکلهٔ صیادی خزر',
    emoji: '⛵',
    description: 'صید ماهی سفید دریای خزر برای غذاهای مجلسی گیلان!',
    cost: 340,
    unlockLevel: 7,
    baseMaxCount: 1,
    extraPerTwoLevels: 0,
    accentColor: Color(0xFF0277BD),
    assetPath: 'assets/images/caspian_pier.png',
    mapWidth: 142,
    mapHeight: 116,
  ),
  StructureType.chickenCoop: StructureDef(
    type: StructureType.chickenCoop,
    category: BuildCategory.food,
    name: 'مرغداری محلی',
    emoji: '🐔',
    description: 'لونهٔ خالی می‌سازی و تا ۵ مرغ یکی‌یکی می‌خری.',
    cost: 60,
    unlockLevel: 1,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFFF9A825),
    assetPath: 'assets/images/chicken_coop.png',
    mapWidth: 158,
    mapHeight: 158,
  ),
  StructureType.cowBarn: StructureDef(
    type: StructureType.cowBarn,
    category: BuildCategory.food,
    name: 'گاوداری محلی',
    emoji: '🐄',
    description: 'تغذیه با ذرت 🌽 و تولید شیر تازه 🥛 (برداشت با کوزه).',
    cost: 160,
    unlockLevel: 2,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFF1976D2),
    assetPath: 'assets/images/cow_barn.png',
    mapWidth: 168,
    mapHeight: 168,
  ),
  StructureType.goatPen: StructureDef(
    type: StructureType.goatPen,
    category: BuildCategory.food,
    name: 'آغل بز',
    emoji: '🐐',
    description: 'تغذیه با سیب‌زمینی 🥔 و تولید پشم 🧶 (برداشت با قیچی ✂️).',
    cost: 190,
    unlockLevel: 3,
    baseMaxCount: 2,
    extraPerTwoLevels: 2,
    accentColor: Color(0xFF795548),
    assetPath: 'assets/images/cow_barn.png',
    mapWidth: 152,
    mapHeight: 152,
  ),
  StructureType.dairy: StructureDef(
    type: StructureType.dairy,
    category: BuildCategory.food,
    name: 'لبنیاتی',
    emoji: '🧀',
    description: 'تولید ماست محلی (۲۰ دقیقه) و پنیر تبریزی (۳۰ دقیقه با شیر و سرکه).',
    cost: 220,
    unlockLevel: 2,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFF0288D1),
    assetPath: 'assets/images/kitchen.png',
    mapWidth: 148,
    mapHeight: 148,
  ),
  StructureType.mill: StructureDef(
    type: StructureType.mill,
    category: BuildCategory.craft,
    name: 'آسیاب گندم',
    emoji: '🌾',
    description: 'آسیاب کردن گندم برای تولید آرد تازه.',
    cost: 110,
    unlockLevel: 1,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFF8D6E63),
    assetPath: 'assets/images/basket_workshop.png',
    mapWidth: 138,
    mapHeight: 138,
  ),
  StructureType.grocery: StructureDef(
    type: StructureType.grocery,
    category: BuildCategory.food,
    name: 'بقالی و ترشی‌سازی',
    emoji: '🍶',
    description: 'تولید سرکه خانگی، رب گوجه و زیتون پرورده.',
    cost: 170,
    unlockLevel: 2,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFF6A1B9A),
    assetPath: 'assets/images/kitchen.png',
    mapWidth: 142,
    mapHeight: 142,
  ),
  StructureType.carpentry: StructureDef(
    type: StructureType.carpentry,
    category: BuildCategory.craft,
    name: 'نجاری',
    emoji: '🪚',
    description: 'ساخت صندلی چوبی و لوازم روستایی.',
    cost: 240,
    unlockLevel: 4,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFF5D4037),
    assetPath: 'assets/images/basket_workshop.png',
    mapWidth: 140,
    mapHeight: 136,
  ),
  StructureType.kitchen: StructureDef(
    type: StructureType.kitchen,
    category: BuildCategory.food,
    name: 'آشپزخانهٔ سنتی',
    emoji: '🍲',
    description: 'پخت کته، چای لاهیجان، میرزاقاسمی، دوغ، زیتون پرورده و ماهی دودی.',
    cost: 90,
    unlockLevel: 1,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFFE65100),
    assetPath: 'assets/images/kitchen.png',
    mapWidth: 145,
    mapHeight: 145,
  ),
  StructureType.basketWorkshop: StructureDef(
    type: StructureType.basketWorkshop,
    category: BuildCategory.craft,
    name: 'کارگاه حصیربافی گیلان',
    emoji: '🧺',
    description: 'بافت سبد و کلاه حصیری — هنر ثبت‌جهانی میراث فرهنگی گیلان!',
    cost: 140,
    unlockLevel: 3,
    baseMaxCount: 1,
    extraPerTwoLevels: 1,
    accentColor: Color(0xFF8D6E63),
    assetPath: 'assets/images/basket_workshop.png',
    mapWidth: 136,
    mapHeight: 120,
  ),
  StructureType.orangeTree: StructureDef(
    type: StructureType.orangeTree,
    category: BuildCategory.decor,
    name: 'درخت نارنج گیلان',
    emoji: '🍊',
    description: 'زیبایی دهکده رو زیاد می‌کنه و ۵٪ پاداش سکه به سفارش‌ها میده.',
    cost: 45,
    unlockLevel: 2,
    baseMaxCount: 2,
    extraPerTwoLevels: 2,
    accentColor: Color(0xFFEF6C00),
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
  final Map<UpgradeToolId, int> requiredTools;

  const LandZoneDef({
    required this.id,
    required this.name,
    required this.rect,
    required this.cost,
    required this.unlockLevel,
    this.requiredTools = const {},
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
    requiredTools: {UpgradeToolId.axe: 2, UpgradeToolId.rope: 2},
  ),
  LandZoneDef(
    id: 'zone_east',
    name: 'دشت شرقی',
    rect: Rect.fromLTRB(0.73, 0.28, 0.94, 0.72),
    cost: 180,
    unlockLevel: 2,
    requiredTools: {UpgradeToolId.axe: 3, UpgradeToolId.rope: 3},
  ),
  LandZoneDef(
    id: 'zone_north',
    name: 'تپهٔ شمالی',
    rect: Rect.fromLTRB(0.28, 0.06, 0.72, 0.27),
    cost: 280,
    unlockLevel: 3,
    requiredTools: {UpgradeToolId.axe: 5, UpgradeToolId.rope: 5},
  ),
  LandZoneDef(
    id: 'zone_south',
    name: 'حاشیهٔ رودخانه',
    rect: Rect.fromLTRB(0.28, 0.73, 0.72, 0.94),
    cost: 360,
    unlockLevel: 4,
    requiredTools: {UpgradeToolId.axe: 6, UpgradeToolId.rope: 6},
  ),
  LandZoneDef(
    id: 'zone_nw',
    name: 'شالیزار شمال‌غرب',
    rect: Rect.fromLTRB(0.06, 0.06, 0.27, 0.27),
    cost: 520,
    unlockLevel: 5,
    requiredTools: {UpgradeToolId.axe: 8, UpgradeToolId.rope: 8},
  ),
  LandZoneDef(
    id: 'zone_ne',
    name: 'باغ چای شمال‌شرق',
    rect: Rect.fromLTRB(0.73, 0.06, 0.94, 0.27),
    cost: 680,
    unlockLevel: 6,
    requiredTools: {UpgradeToolId.axe: 10, UpgradeToolId.rope: 10},
  ),
];

class PlacedStructure {
  static const int maxAnimals = 5;

  final String id;
  final StructureType type;
  double x; // 0.0 .. 1.0 on map
  double y; // 0.0 .. 1.0 on map
  int level; // 1 .. 9
  int animalCount; // 0 .. 5 for chickenCoop, cowBarn & goatPen
  int extraQueueSlots; // unlocked with gems
  int extraOutputSlots; // unlocked with gems (top shelf)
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
    this.extraQueueSlots = 0,
    this.extraOutputSlots = 0,
    this.activeItem,
    this.finishAtMs,
    List<FarmItemId>? queue,
    List<FarmItemId>? readyItems,
  })  : queue = queue ?? [],
        readyItems = readyItems ?? [];

  bool get isAnimalBuilding =>
      type == StructureType.chickenCoop ||
      type == StructureType.cowBarn ||
      type == StructureType.goatPen;

  bool get isHousing =>
      type == StructureType.farmhouse ||
      type == StructureType.cottage ||
      type == StructureType.porchHouse;

  bool get isFishery =>
      type == StructureType.fishPond || type == StructureType.caspianPier;

  bool get isWorkshop =>
      type == StructureType.kitchen ||
      type == StructureType.dairy ||
      type == StructureType.mill ||
      type == StructureType.grocery ||
      type == StructureType.carpentry ||
      type == StructureType.basketWorkshop;

  bool get hasProductionQueue =>
      isWorkshop || isFishery || isAnimalBuilding;

  int get populationContribution {
    final base = kStructures[type]?.basePopulation ?? 0;
    return base * level;
  }

  int get maxQueueSlots => (2 + ((level - 1) ~/ 3) + extraQueueSlots).clamp(2, 6);

  int get maxOutputSlots => (2 + extraOutputSlots).clamp(2, 6);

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
        'extraQueueSlots': extraQueueSlots,
        'extraOutputSlots': extraOutputSlots,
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
        extraQueueSlots: (j['extraQueueSlots'] as num?)?.toInt() ?? 0,
        extraOutputSlots: (j['extraOutputSlots'] as num?)?.toInt() ?? 0,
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

enum MissionType { harvest, produce, deliverOrder, upgrade }

class SeasonMission {
  final String id;
  final MissionType type;
  final String title;
  final int target;
  int progress;
  final int rewardPoints;
  bool claimed;

  SeasonMission({
    required this.id,
    required this.type,
    required this.title,
    required this.target,
    this.progress = 0,
    required this.rewardPoints,
    this.claimed = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'target': target,
        'progress': progress,
        'rewardPoints': rewardPoints,
        'claimed': claimed,
      };

  factory SeasonMission.fromJson(Map<String, dynamic> j) => SeasonMission(
        id: j['id'] as String,
        type: MissionType.values.firstWhere((e) => e.name == j['type']),
        title: j['title'] as String,
        target: (j['target'] as num).toInt(),
        progress: (j['progress'] as num?)?.toInt() ?? 0,
        rewardPoints: (j['rewardPoints'] as num).toInt(),
        claimed: (j['claimed'] as bool?) ?? false,
      );
}

class PassTier {
  final int tierIndex;
  final int requiredPoints;
  final String? freeLabel;
  final int freeCoins;
  final int freeGems;
  final int freeXp;
  final UpgradeToolId? freeTool;
  final int freeToolCount;
  final String goldLabel;
  final int goldCoins;
  final int goldGems;
  final int goldXp;
  final UpgradeToolId? goldTool;
  final int goldToolCount;

  const PassTier({
    required this.tierIndex,
    required this.requiredPoints,
    this.freeLabel,
    this.freeCoins = 0,
    this.freeGems = 0,
    this.freeXp = 0,
    this.freeTool,
    this.freeToolCount = 0,
    required this.goldLabel,
    this.goldCoins = 0,
    this.goldGems = 0,
    this.goldXp = 0,
    this.goldTool,
    this.goldToolCount = 0,
  });
}

const List<PassTier> kPassTiers = [
  PassTier(
    tierIndex: 0,
    requiredPoints: 8,
    freeLabel: '🪙 +1000',
    freeCoins: 1000,
    goldLabel: '💎 +7',
    goldGems: 7,
  ),
  PassTier(
    tierIndex: 1,
    requiredPoints: 18,
    freeLabel: '💎 +2',
    freeGems: 2,
    goldLabel: '🪙 +8000',
    goldCoins: 8000,
  ),
  PassTier(
    tierIndex: 2,
    requiredPoints: 25,
    freeLabel: null,
    goldLabel: '🪓 +4',
    goldTool: UpgradeToolId.axe,
    goldToolCount: 4,
  ),
  PassTier(
    tierIndex: 3,
    requiredPoints: 35,
    freeLabel: '⛏️ +1',
    freeTool: UpgradeToolId.trowel,
    freeToolCount: 1,
    goldLabel: '💎 +12',
    goldGems: 12,
  ),
  PassTier(
    tierIndex: 4,
    requiredPoints: 50,
    freeLabel: '🪙 +2000',
    freeCoins: 2000,
    goldLabel: '🪢 +7',
    goldTool: UpgradeToolId.rope,
    goldToolCount: 7,
  ),
  PassTier(
    tierIndex: 5,
    requiredPoints: 70,
    freeLabel: '🔩 +2',
    freeTool: UpgradeToolId.nail,
    freeToolCount: 2,
    goldLabel: '⛏️ +10',
    goldTool: UpgradeToolId.trowel,
    goldToolCount: 10,
  ),
];

import 'package:flutter/material.dart';

import '../models/farm_models.dart';
import '../state/farm_controller.dart';

void showPlantSheet(
  BuildContext context,
  FarmController controller,
  PlacedStructure plot,
) {
  final crops = kFarmItems.values
      .where((i) => i.category == ItemCategory.crop)
      .toList();

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sheetHandle(),
              const Text(
                '🌱 انتخاب محصول برای کاشت',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: crops.map((crop) {
                  final locked = controller.level < crop.unlockLevel;
                  final inSilo = controller.countOf(crop.id);
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: locked
                        ? null
                        : () {
                            if (controller.plantCrop(plot, crop.id)) {
                              Navigator.pop(ctx);
                            }
                          },
                    child: Container(
                      width: 108,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: locked ? Colors.grey.shade200 : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: locked
                              ? Colors.grey.shade400
                              : crop.color.withOpacity(0.6),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            locked ? '🔒' : crop.emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            crop.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            locked
                                ? 'سطح ${crop.unlockLevel}'
                                : inSilo > 0
                                    ? 'سیلو: $inSilo • ⏱ ${formatDuration(crop.growSeconds)}'
                                    : 'بذر 🪙${crop.seedCost} • ⏱ ${formatDuration(crop.growSeconds)}',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: locked
                                  ? Colors.grey.shade600
                                  : inSilo > 0
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFFE65100),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showProductionSheet(
  BuildContext context,
  FarmController controller,
  PlacedStructure building,
) {
  final def = kStructures[building.type]!;
  final List<FarmItemDef> recipes;
  if (building.type == StructureType.chickenCoop) {
    recipes = [kFarmItems[FarmItemId.egg]!];
  } else if (building.type == StructureType.cowBarn) {
    recipes = [kFarmItems[FarmItemId.milk]!];
  } else if (building.type == StructureType.fishPond) {
    recipes = [kFarmItems[FarmItemId.trout]!];
  } else if (building.type == StructureType.caspianPier) {
    recipes = [kFarmItems[FarmItemId.whiteFish]!];
  } else if (building.type == StructureType.basketWorkshop) {
    recipes = [
      kFarmItems[FarmItemId.wovenBasket]!,
      kFarmItems[FarmItemId.strawHat]!,
    ];
  } else {
    recipes = [
      kFarmItems[FarmItemId.kateh]!,
      kFarmItems[FarmItemId.teaPot]!,
      kFarmItems[FarmItemId.doogh]!,
      kFarmItems[FarmItemId.mirzaGhasemi]!,
      kFarmItems[FarmItemId.zeytoonParvardeh]!,
      kFarmItems[FarmItemId.smokedFish]!,
    ];
  }

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sheetHandle(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${def.name} (سطح ${building.level}/9)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'جابه‌جایی',
                    onPressed: () {
                      Navigator.pop(ctx);
                      controller.startMoving(building);
                    },
                    icon: const Icon(Icons.open_with, color: Color(0xFF5D4037)),
                  ),
                  if (building.hasProductionQueue && building.maxQueueSlots < 5)
                    IconButton(
                      tooltip: 'باز کردن اسلات اضافه با الماس',
                      onPressed: () {
                        controller.unlockExtraQueueSlot(building);
                        Navigator.pop(ctx);
                      },
                      icon: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF1E88E5)),
                        ),
                        child: Text(
                          '+💎${controller.nextQueueSlotGemCost(building)}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D47A1),
                          ),
                        ),
                      ),
                    ),
                  FilledButton.tonalIcon(
                    onPressed: building.level >= 9
                        ? null
                        : () {
                            controller.upgradeStructure(building);
                            Navigator.pop(ctx);
                          },
                    icon: const Icon(Icons.upgrade, size: 18),
                    label: Text(
                      building.level >= 9
                          ? 'سطح ۹ 👑'
                          : 'ارتقا (🪙 ${controller.upgradeCostFor(building)})',
                    ),
                  ),
                ],
              ),
              if (building.isAnimalBuilding) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF81C784)),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        building.type == StructureType.chickenCoop
                            ? 'assets/images/chicken.png'
                            : 'assets/images/cow.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              building.type == StructureType.chickenCoop
                                  ? 'تعداد مرغ‌ها: ${building.animalCount} از ${PlacedStructure.maxAnimals}'
                                  : 'تعداد گاوها: ${building.animalCount} از ${PlacedStructure.maxAnimals}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              building.animalCount == 0
                                  ? 'لونه خالیه! اول حیوان بخر تا تولید شروع بشه.'
                                  : 'هر نوبت برداشت: ${building.animalCount} عدد محصول!',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: building.animalCount >= PlacedStructure.maxAnimals
                            ? null
                            : () {
                                controller.buyAnimal(building);
                                Navigator.pop(ctx);
                              },
                        child: Text(
                          building.animalCount >= PlacedStructure.maxAnimals
                              ? 'تکمیل'
                              : '+۱ خرید (🪙 ${controller.nextAnimalCost(building)})',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              // Production Queue slots preview
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFCA28)),
                ),
                child: Row(
                  children: [
                    Text(
                      'صف تولید (${building.usedQueueSlots}/${building.maxQueueSlots}):',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        children: List.generate(building.maxQueueSlots, (idx) {
                          FarmItemId? slotItem;
                          if (idx == 0 && building.isBusy) {
                            slotItem = building.activeItem;
                          } else if (idx > 0 && idx - 1 < building.queue.length) {
                            slotItem = building.queue[idx - 1];
                          }
                          return Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: slotItem != null
                                  ? Colors.white
                                  : Colors.black.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: idx == 0 && building.isBusy
                                    ? const Color(0xFF2E7D32)
                                    : Colors.black26,
                              ),
                            ),
                            child: Text(
                              slotItem != null
                                  ? kFarmItems[slotItem]!.emoji
                                  : '+',
                              style: TextStyle(
                                fontSize: slotItem != null ? 16 : 14,
                                color: Colors.black45,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ...recipes.map((item) {
                final locked = controller.level < item.unlockLevel;
                final noAnimals = building.isAnimalBuilding && building.animalCount <= 0;
                final canMake = !locked &&
                    !noAnimals &&
                    (!building.isBusy || building.canEnqueue) &&
                    item.recipe.entries.every(
                      (e) => controller.countOf(e.key) >= e.value,
                    );
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: Colors.white,
                  child: ListTile(
                    leading: Text(
                      locked ? '🔒' : item.emoji,
                      style: const TextStyle(fontSize: 30),
                    ),
                    title: Text(
                      '${item.name}  (⏱ ${formatDuration(item.growSeconds)})',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      locked
                          ? 'در سطح ${item.unlockLevel} باز میشه'
                          : item.recipe.entries
                              .map((e) =>
                                  '${kFarmItems[e.key]!.emoji} ${kFarmItems[e.key]!.name}: ${controller.countOf(e.key)}/${e.value}')
                              .join('  •  '),
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: FilledButton(
                      onPressed: canMake
                          ? () {
                              if (controller.startProduction(building, item.id)) {
                                Navigator.pop(ctx);
                              }
                            }
                          : null,
                      child: const Text('تولید'),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    },
  );
}

void showFarmhouseSheet(
  BuildContext context,
  FarmController controller,
  PlacedStructure house,
) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(),
              Text(
                '🏡 خونهٔ روستایی (سطح ${house.level}/9)',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'با ارتقای خونهٔ روستایی تا سطح ۹، سرعت رشد محصولات و پخت غذا توی کل دهکده بیشتر میشه!\nپاداش سرعت فعلی: ${((1 - controller.speedMultiplier) * 100).round()}٪ سریع‌تر',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: house.level >= 9
                    ? null
                    : () {
                        controller.upgradeStructure(house);
                        Navigator.pop(ctx);
                      },
                icon: const Icon(Icons.home_work),
                label: Text(
                  house.level >= 9
                      ? 'حداکثر سطح (۹) 👑'
                      : 'ارتقا به سطح ${house.level + 1} (🪙 ${controller.upgradeCostFor(house)})',
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showHousingSheet(
  BuildContext context,
  FarmController controller,
  PlacedStructure house,
) {
  final def = kStructures[house.type]!;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(),
              Text(
                '${def.emoji} ${def.name} (سطح ${house.level}/9)',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '👥 ظرفیت فعلی: ${house.populationContribution} نفر\n'
                '${house.level < 9 ? 'با ارتقا به سطح ${house.level + 1}: ${(house.level + 1) * def.basePopulation} نفر!' : 'به بالاترین سطح رسیده 👑'}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        controller.startMoving(house);
                      },
                      icon: const Icon(Icons.open_with, size: 18),
                      label: const Text('جابه‌جایی'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: house.level >= 9
                          ? null
                          : () {
                              controller.upgradeStructure(house);
                              Navigator.pop(ctx);
                            },
                      icon: const Icon(Icons.upgrade, size: 18),
                      label: Text(
                        house.level >= 9
                            ? 'حداکثر سطح'
                            : 'ارتقا (🪙 ${controller.upgradeCostFor(house)})',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showBuildShopSheet(BuildContext context, FarmController controller) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _CategorizedBuildShop(controller: controller),
  );
}

class _CategorizedBuildShop extends StatefulWidget {
  final FarmController controller;

  const _CategorizedBuildShop({required this.controller});

  @override
  State<_CategorizedBuildShop> createState() => _CategorizedBuildShopState();
}

class _CategorizedBuildShopState extends State<_CategorizedBuildShop> {
  BuildCategory _selected = BuildCategory.housing;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final items = kStructures.values
        .where((s) => s.type != StructureType.farmhouse && s.category == _selected)
        .toList()
      ..sort((a, b) {
        final aLocked = c.level < a.unlockLevel;
        final bLocked = c.level < b.unlockLevel;
        if (aLocked != bLocked) return aLocked ? 1 : -1;
        final aCapped = !aLocked && c.countOfStructure(a.type) >= c.maxCountFor(a.type);
        final bCapped = !bLocked && c.countOfStructure(b.type) >= c.maxCountFor(b.type);
        if (aCapped != bCapped) return aCapped ? 1 : -1;
        return a.unlockLevel.compareTo(b.unlockLevel);
      });

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              _sheetHandle(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '🔨 فروشگاه ساخت‌وساز دهکده سبز',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFB300)),
                    ),
                    child: Text(
                      '⭐ سطح ${c.level}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5D4037),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: BuildCategory.values.map((cat) {
                    final active = cat == _selected;
                    return Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ChoiceChip(
                        label: Text(
                          cat.label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: active ? Colors.white : const Color(0xFF3E2723),
                          ),
                        ),
                        selected: active,
                        selectedColor: const Color(0xFF2E7D32),
                        backgroundColor: const Color(0xFFEFEBE9),
                        onSelected: (_) => setState(() => _selected = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final def = items[i];
                    final locked = c.level < def.unlockLevel;
                    final built = c.countOfStructure(def.type);
                    final cap = c.maxCountFor(def.type);
                    final capped = !locked && built >= cap;
                    final canBuy = !locked && !capped && c.coins >= def.cost;
                    final nextLv = def.nextUnlockLevel(c.level);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: locked
                            ? const Color(0xFFEDE7DC)
                            : const Color(0xFFFFFBF2),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: locked
                              ? const Color(0xFFBCAAA4)
                              : (capped
                                  ? const Color(0xFFFFB74D)
                                  : const Color(0xFF8D6E63)),
                          width: 1.5,
                        ),
                        boxShadow: locked
                            ? null
                            : const [
                                BoxShadow(
                                  color: Color(0x18000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                      ),
                      child: Row(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Opacity(
                                opacity: locked ? 0.45 : 1.0,
                                child: def.assetPath != null
                                    ? Image.asset(def.assetPath!, width: 52, height: 52)
                                    : Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: def.accentColor.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(def.emoji, style: const TextStyle(fontSize: 28)),
                                      ),
                              ),
                              if (locked)
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Color(0xCC3E2723),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.lock, size: 16, color: Color(0xFFFFD54F)),
                                ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        def.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: locked
                                              ? const Color(0xFF6D4C41)
                                              : const Color(0xFF3E2723),
                                        ),
                                      ),
                                    ),
                                    if (!locked)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: capped
                                              ? const Color(0xFFFFEBEE)
                                              : const Color(0xFFE8F5E9),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '$built / $cap',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: capped
                                                ? const Color(0xFFC62828)
                                                : const Color(0xFF2E7D32),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  locked
                                      ? '🔒 بعدی در سطح ${def.unlockLevel}'
                                      : (capped
                                          ? (nextLv != null
                                              ? 'سقف این سطح پر شده • بعدی در سطح $nextLv'
                                              : 'حداکثر تعداد مجاز ساخته شده')
                                          : def.description),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: locked || capped
                                        ? const Color(0xFF8D6E63)
                                        : const Color(0xFF5D4037),
                                    fontWeight: locked || capped ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (locked || capped)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD7CCC8),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                locked
                                    ? 'سطح ${def.unlockLevel}'
                                    : (nextLv != null ? 'سطح $nextLv' : 'تکمیل'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4E342E),
                                ),
                              ),
                            )
                          else
                            FilledButton(
                              onPressed: canBuy
                                  ? () {
                                      Navigator.pop(context);
                                      c.startPlacing(def.type);
                                    }
                                  : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                '🪙 ${def.cost}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showOrdersSheet(BuildContext context, FarmController controller) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.80,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _sheetHandle(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '📋 تابلوی سفارش‌های دهکده',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE0B2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${controller.orders.length} سفارش',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: controller.orders.length,
                        itemBuilder: (_, idx) {
                          final order = controller.orders[idx];
                          final cooling = order.isCoolingDown(controller.nowMs);
                          if (cooling) {
                            final rem = order.cooldownRemainingSeconds(controller.nowMs);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              color: const Color(0xFFF3EFE6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: Colors.brown.shade200),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 16,
                                ),
                                child: Row(
                                  children: [
                                    const Text('⏳', style: TextStyle(fontSize: 24)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'مشتری جدید تا ${formatDuration(rem)} دیگه میاد...',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF6D4C41),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          final ready = controller.canDeliverOrder(order);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            color: ready ? const Color(0xFFE8F5E9) : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: ready
                                    ? const Color(0xFF43A047)
                                    : Colors.grey.shade300,
                                width: ready ? 1.8 : 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(order.customerEmoji,
                                          style: const TextStyle(fontSize: 24)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          order.customerName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '🪙 ${(order.rewardCoins * controller.treeCoinBonus).round()}  •  ⭐ ${order.rewardXp}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2E7D32),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: order.requirements.entries.map((e) {
                                      final item = kFarmItems[e.key]!;
                                      final have = controller.countOf(e.key);
                                      final ok = have >= e.value;
                                      return Chip(
                                        avatar: Text(item.emoji),
                                        backgroundColor: ok
                                            ? const Color(0xFFC8E6C9)
                                            : Colors.grey.shade100,
                                        label: Text(
                                          '${item.name} ($have/${e.value})',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () => controller.discardOrder(order),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(0xFFC62828),
                                          side: const BorderSide(color: Color(0xFFEF9A9A)),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                        ),
                                        icon: const Icon(Icons.delete_outline, size: 17),
                                        label: const Text(
                                          'حذف (۳۰ث)',
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ),
                                      FilledButton.icon(
                                        onPressed: ready
                                            ? () => controller.deliverOrder(order)
                                            : null,
                                        icon: const Icon(Icons.local_shipping, size: 18),
                                        label: const Text('تحویل سفارش'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

void showRoadsideShopSheet(BuildContext context, FarmController controller) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _sheetHandle(),
                  const Text(
                    '🏪 دکهٔ کنار جاده',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'محصولاتت رو با قیمت دلخواه بذار؛ رهگذرها می‌خرن!',
                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.25,
                    ),
                    itemCount: controller.roadsideShop.length,
                    itemBuilder: (_, idx) {
                      final slot = controller.roadsideShop[idx];
                      if (slot.isEmpty) {
                        return InkWell(
                          onTap: () => _showListRoadsideItemDialog(
                            ctx,
                            controller,
                            slot.index,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.brown.shade200,
                                width: 1.4,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  size: 30,
                                  color: Colors.teal.shade700,
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'گذاشتن کالا',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF00695C),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final def = kFarmItems[slot.itemId!]!;
                      if (slot.sold) {
                        return InkWell(
                          onTap: () => controller.collectRoadsideSlot(slot.index),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFFFB300),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('🪙', style: TextStyle(fontSize: 28)),
                                const SizedBox(height: 4),
                                Text(
                                  'فروخته شد!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade800,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'برداشت +${slot.price} سکه',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFE65100),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF80CBC4),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${def.emoji} ×${slot.quantity}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                InkWell(
                                  onTap: () =>
                                      controller.cancelRoadsideSlot(slot.index),
                                  child: const Icon(
                                    Icons.close,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              def.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.5,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2F1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '🪙 ${slot.price}  •  در انتظار...',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00695C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

void _showListRoadsideItemDialog(
  BuildContext context,
  FarmController controller,
  int slotIndex,
) {
  final availableItems = kFarmItems.values
      .where((i) => controller.countOf(i.id) > 0)
      .toList();

  if (availableItems.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('هیچ محصولی توی سیلو یا انبار برای فروش نداری!')),
    );
    return;
  }

  FarmItemDef selected = availableItems.first;
  int quantity = 1;
  int price = selected.sellPrice;

  showDialog<void>(
    context: context,
    builder: (dialogCtx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final maxQty = controller.countOf(selected.id).clamp(1, 10);
          if (quantity > maxQty) quantity = maxQty;
          final baseValue = (selected.sellPrice * quantity).clamp(1, 999999);
          final minPrice = (baseValue * 0.5).round().clamp(1, baseValue);
          final maxPrice = (baseValue * 2.0).round();
          if (price < minPrice || price > maxPrice) {
            price = baseValue;
          }
          final ratio = price / baseValue;
          final speedHint = ratio <= 1.0
              ? '⚡ فروش سریع (قیمت مناسب)'
              : ratio <= 1.5
                  ? '👍 فروش عادی (قیمت منصفانه)'
                  : '🐢 فروش آهسته (قیمت بالا)';

          return AlertDialog(
            backgroundColor: const Color(0xFFFDF8EC),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              '🏪 گذاشتن کالا در دکه',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'انتخاب محصول:',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: availableItems.map((item) {
                      final isSel = item.id == selected.id;
                      final have = controller.countOf(item.id);
                      return ChoiceChip(
                        selected: isSel,
                        label: Text('${item.emoji} ${item.name} ($have)'),
                        onSelected: (_) {
                          setState(() {
                            selected = item;
                            quantity = 1;
                            price = item.sellPrice;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'تعداد:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: quantity > 1
                                ? () => setState(() {
                                      quantity -= 1;
                                      price = selected.sellPrice * quantity;
                                    })
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$quantity',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: quantity < maxQty
                                ? () => setState(() {
                                      quantity += 1;
                                      price = selected.sellPrice * quantity;
                                    })
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'قیمت کل:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '🪙 $price سکه',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: price.toDouble().clamp(minPrice.toDouble(), maxPrice.toDouble()),
                    min: minPrice.toDouble(),
                    max: maxPrice.toDouble(),
                    divisions: (maxPrice - minPrice).clamp(1, 100),
                    activeColor: const Color(0xFF00695C),
                    onChanged: (v) => setState(() => price = v.round()),
                  ),
                  Center(
                    child: Text(
                      speedHint,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () {
                  final ok = controller.listInRoadsideShop(
                    slotIndex,
                    selected.id,
                    quantity,
                    price,
                  );
                  if (ok) Navigator.pop(dialogCtx);
                },
                child: const Text('ثبت در دکه'),
              ),
            ],
          );
        },
      );
    },
  );
}

void showUnlockZoneSheet(
  BuildContext context,
  FarmController controller,
  LandZoneDef zone,
) {
  final levelOk = controller.level >= zone.unlockLevel;
  final coinsOk = controller.coins >= zone.cost;
  final toolsOk = zone.requiredTools.entries.every(
    (e) => controller.toolCount(e.key) >= e.value,
  );
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(),
              Text(
                '🪓 پاکسازی منطقه «${zone.name}»',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3E2723),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'با پاکسازی این زمین، فضای بیشتری برای ساخت مزرعه، دامداری و کارگاه‌های جدید در دهکده باز می‌شه!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Text(
                'سطح مورد نیاز: ${zone.unlockLevel}   •   هزینه: 🪙 ${zone.cost}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                  color: Color(0xFF1B5E20),
                ),
              ),
              if (zone.requiredTools.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: zone.requiredTools.entries.map((entry) {
                    final def = kUpgradeTools[entry.key]!;
                    final have = controller.toolCount(entry.key);
                    final ok = have >= entry.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: ok ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: ok ? const Color(0xFF43A047) : const Color(0xFFE53935),
                        ),
                      ),
                      child: Text(
                        '${def.emoji} ${def.name}: $have / ${entry.value}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: ok ? const Color(0xFF1B5E20) : const Color(0xFFB71C1C),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: (levelOk && coinsOk && toolsOk)
                    ? () {
                        if (controller.unlockZone(zone)) {
                          Navigator.pop(ctx);
                        }
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                icon: const Icon(Icons.lock_open),
                label: Text(
                  !levelOk
                      ? 'نیاز به سطح ${zone.unlockLevel}'
                      : (!toolsOk
                          ? 'ابزار پاکسازی کافی نیست'
                          : 'پاکسازی منطقه (🪙 ${zone.cost})'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showLevelInfoSheet(BuildContext context, FarmController controller) {
  final nextLevel = controller.level + 1;
  final xpRatio = (controller.xp / controller.xpToNextLevel).clamp(0.0, 1.0);

  final newStructures = kStructures.values
      .where((s) => s.type != StructureType.farmhouse && s.unlockLevel == nextLevel)
      .toList();
  final extraCapStructures = kStructures.values
      .where((s) =>
          s.type != StructureType.farmhouse &&
          s.unlockLevel < nextLevel &&
          s.nextUnlockLevel(controller.level) == nextLevel)
      .toList();
  final newItems = kFarmItems.values
      .where((item) => item.unlockLevel == nextLevel)
      .toList();
  final newZones = kLandZones
      .where((z) => z.unlockLevel == nextLevel)
      .toList();

  final upcomingStructures = kStructures.values
      .where((s) =>
          s.type != StructureType.farmhouse &&
          s.unlockLevel > nextLevel &&
          s.unlockLevel <= nextLevel + 3)
      .toList()
    ..sort((a, b) => a.unlockLevel.compareTo(b.unlockLevel));

  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.72,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                _sheetHandle(),
                // Header card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFFD54F), width: 1.8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFB300),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${controller.level}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3E2723),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سطح ${controller.level} • اطلاعات سطح بعدی',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'تجربه: ${controller.xp} / ${controller.xpToNextLevel} XP',
                                  style: const TextStyle(
                                    color: Color(0xFFFFE082),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: xpRatio,
                          minHeight: 10,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(Color(0xFFFFD54F)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'پاداش رسیدن به سطح $nextLevel:  +${nextLevel * 45} سکه 🪙  و  +2 الماس 💎',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    children: [
                      Text(
                        '✨ در سطح $nextLevel باز می‌شوند:',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (newStructures.isEmpty &&
                          extraCapStructures.isEmpty &&
                          newItems.isEmpty &&
                          newZones.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFD7CCC8)),
                          ),
                          child: const Text(
                            'افزایش پاداش سفارش‌ها، سکه و الماس ارتقا!',
                            style: TextStyle(fontSize: 12.5, color: Color(0xFF5D4037)),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ...newStructures.map((s) => _unlockChip(
                                  '${s.emoji} ${s.name}',
                                  'ساختمان جدید',
                                  const Color(0xFFE8F5E9),
                                  const Color(0xFF2E7D32),
                                )),
                            ...extraCapStructures.map((s) => _unlockChip(
                                  '${s.emoji} ${s.name}',
                                  '+۱ ظرفیت بیشتر',
                                  const Color(0xFFFFF8E1),
                                  const Color(0xFFEF6C00),
                                )),
                            ...newItems.map((item) => _unlockChip(
                                  '${item.emoji} ${item.name}',
                                  'محصول جدید',
                                  const Color(0xFFE3F2FD),
                                  const Color(0xFF1565C0),
                                )),
                            ...newZones.map((z) => _unlockChip(
                                  '🗺️ ${z.name}',
                                  'زمین جدید',
                                  const Color(0xFFF3E5F5),
                                  const Color(0xFF6A1B9A),
                                )),
                          ],
                        ),
                      if (upcomingStructures.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        const Text(
                          '🔮 در سطح‌های بعدی:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...upcomingStructures.map((s) => Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE0D6C8)),
                              ),
                              child: Row(
                                children: [
                                  Text(s.emoji, style: const TextStyle(fontSize: 22)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      s.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: Color(0xFF3E2723),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEDE7DC),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'سطح ${s.unlockLevel}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF5D4037),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _unlockChip(String title, String tag, Color bg, Color fg) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: fg.withOpacity(0.4)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
            color: fg,
          ),
        ),
        Text(
          tag,
          style: TextStyle(fontSize: 10, color: fg.withOpacity(0.85)),
        ),
      ],
    ),
  );
}

void showBarnSheet(BuildContext context, FarmController controller) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFDF8EC),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          final entries = kFarmItems.values
              .where((i) => controller.countOf(i.id) > 0)
              .toList();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _sheetHandle(),
                  const Text(
                    '🌾 سیلو و 🧺 انبار دهکده',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Silo & Barn capacity cards with upgrade buttons
                  Row(
                    children: [
                      Expanded(
                        child: _storageCard(
                          title: '🌾 سیلو (محصول)',
                          used: controller.siloUsed,
                          cap: controller.siloCapacity,
                          cost: controller.siloUpgradeCost,
                          onUpgrade: controller.upgradeSilo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _storageCard(
                          title: '🧺 انبار (پخت/دام)',
                          used: controller.barnUsed,
                          cap: controller.barnCapacity,
                          cost: controller.barnUpgradeCost,
                          onUpgrade: controller.upgradeBarn,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Barn upgrade tools row (Axe, Nail, Plank)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFE082)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: UpgradeToolId.values.map((t) {
                        final def = kUpgradeTools[t]!;
                        final have = controller.toolCount(t);
                        final need = controller.barnToolsRequired;
                        final ok = have >= need;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(def.emoji, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 4),
                            Text(
                              '${def.name}: $have/$need',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: ok ? const Color(0xFF2E7D32) : const Color(0xFF8D6E63),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (entries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('انبار خالیه! روی زمین‌ها بکار و برداشت کن.'),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: entries.length,
                        itemBuilder: (_, idx) {
                          final item = entries[idx];
                          final qty = controller.countOf(item.id);
                          return Card(
                            color: Colors.white,
                            child: ListTile(
                              leading: Text(item.emoji,
                                  style: const TextStyle(fontSize: 28)),
                              title: Text('${item.name}  (×$qty)'),
                              subtitle: Text('ارزش فروش: 🪙 ${item.sellPrice}'),
                              trailing: OutlinedButton(
                                onPressed: () => controller.sellFromBarn(item.id),
                                child: const Text('فروش ۱ عدد'),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _storageCard({
  required String title,
  required int used,
  required int cap,
  required int cost,
  required VoidCallback onUpgrade,
}) {
  final ratio = (used / cap).clamp(0.0, 1.0);
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.black12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          '$used / $cap',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: ratio >= 0.9 ? Colors.red.shade700 : const Color(0xFF2E7D32),
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
          ),
        ),
        const SizedBox(height: 6),
        FilledButton.tonal(
          onPressed: onUpgrade,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 4),
            textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          child: Text('+۱۵ ظرفیت (🪙 $cost)'),
        ),
      ],
    ),
  );
}

Widget _sheetHandle() {
  return Center(
    child: Container(
      width: 42,
      height: 4,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

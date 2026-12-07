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
                      width: 104,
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
                                : '🪙 ${crop.seedCost} • ${crop.growSeconds}ث',
                            style: TextStyle(
                              fontSize: 11,
                              color: locked
                                  ? Colors.grey.shade600
                                  : const Color(0xFF2E7D32),
                            ),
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
  } else {
    recipes = kFarmItems.values
        .where((i) => i.category == ItemCategory.crafted)
        .toList();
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
                      Text(
                        building.type == StructureType.chickenCoop ? '🐔' : '🐄',
                        style: const TextStyle(fontSize: 26),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              building.type == StructureType.chickenCoop
                                  ? 'تعداد مرغ‌ها: ${building.animalCount} از ۹'
                                  : 'تعداد گاوها: ${building.animalCount} از ۹',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              'هر نوبت برداشت: ${building.animalCount} عدد محصول!',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: building.animalCount >= 9
                            ? null
                            : () {
                                controller.buyAnimal(building);
                                Navigator.pop(ctx);
                              },
                        child: Text(
                          building.animalCount >= 9
                              ? 'تکمیل'
                              : '+۱ خرید (🪙 ${controller.nextAnimalCost(building)})',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              ...recipes.map((item) {
                final locked = controller.level < item.unlockLevel;
                final canMake = !locked &&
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
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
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

void showBuildShopSheet(BuildContext context, FarmController controller) {
  final buildables = [
    StructureType.plot,
    StructureType.chickenCoop,
    StructureType.kitchen,
    StructureType.cowBarn,
    StructureType.orangeTree,
  ];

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
            children: [
              _sheetHandle(),
              const Text(
                '🔨 فروشگاه ساخت‌وساز دهکده',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'ساختمون یا زمین مورد نظرت رو انتخاب کن و روی چمن نقشه بذار!',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              ...buildables.map((type) {
                final def = kStructures[type]!;
                final locked = controller.level < def.unlockLevel;
                final canAfford = !locked && controller.coins >= def.cost;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: Colors.white,
                  child: ListTile(
                    leading: def.assetPath != null
                        ? Image.asset(def.assetPath!, width: 46, height: 46)
                        : Text(
                            type == StructureType.plot ? '🟫' : '🍊',
                            style: const TextStyle(fontSize: 30),
                          ),
                    title: Text(
                      def.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      locked ? 'در سطح ${def.unlockLevel} باز میشه' : def.description,
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: FilledButton(
                      onPressed: canAfford
                          ? () {
                              Navigator.pop(ctx);
                              controller.startPlacing(type);
                            }
                          : null,
                      child: Text('🪙 ${def.cost}'),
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _sheetHandle(),
                  const Text(
                    '📋 تابلوی سفارش‌های دهکده',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...controller.orders.map((order) {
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
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FilledButton.icon(
                                onPressed: ready
                                    ? () => controller.deliverOrder(order)
                                    : null,
                                icon: const Icon(Icons.local_shipping, size: 18),
                                label: const Text('تحویل سفارش'),
                              ),
                            ),
                          ],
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
    },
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
                  Text(
                    '🧺 انبار دهکده (${controller.totalBarnItems} محصول)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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
                      constraints: const BoxConstraints(maxHeight: 340),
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

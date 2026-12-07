import 'package:flutter/material.dart';

enum ItemChain {
  kebab,
  sides,
  drinks,
}

class MergeItemDef {
  final ItemChain chain;
  final int level; // 0 = generator, 1..N = mergeable items
  final String name;
  final String emoji;
  final Color bgColor;
  final Color borderColor;
  final int sellCoins;

  const MergeItemDef({
    required this.chain,
    required this.level,
    required this.name,
    required this.emoji,
    required this.bgColor,
    required this.borderColor,
    required this.sellCoins,
  });

  bool get isGenerator => level == 0;
}

class BoardItem {
  final String id;
  final ItemChain chain;
  final int level;

  const BoardItem({
    required this.id,
    required this.chain,
    required this.level,
  });

  MergeItemDef get def => ItemCatalog.get(chain, level);
  bool get isGenerator => level == 0;
  bool get canUpgrade => level > 0 && level < ItemCatalog.maxLevel(chain);

  Map<String, dynamic> toJson() => {
        'id': id,
        'chain': chain.index,
        'level': level,
      };

  factory BoardItem.fromJson(Map<String, dynamic> json) => BoardItem(
        id: json['id'] as String,
        chain: ItemChain.values[json['chain'] as int],
        level: json['level'] as int,
      );
}

class ItemCatalog {
  static const Map<ItemChain, List<MergeItemDef>> chains = {
    ItemChain.kebab: [
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 0,
        name: 'منقل زغالی',
        emoji: '🔥',
        bgColor: Color(0xFFFFD6C9),
        borderColor: Color(0xFFC83E2B),
        sellCoins: 0,
      ),
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 1,
        name: 'گوشت تازه',
        emoji: '🥩',
        bgColor: Color(0xFFFFE8E0),
        borderColor: Color(0xFFE07A5F),
        sellCoins: 2,
      ),
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 2,
        name: 'گوشت مزه‌دار',
        emoji: '🧄',
        bgColor: Color(0xFFFFE1CC),
        borderColor: Color(0xFFD96B43),
        sellCoins: 5,
      ),
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 3,
        name: 'سیخ کوبیده',
        emoji: '🍢',
        bgColor: Color(0xFFFFD4B3),
        borderColor: Color(0xFFC8552D),
        sellCoins: 12,
      ),
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 4,
        name: 'جوجه‌کباب زعفرانی',
        emoji: '🍗',
        bgColor: Color(0xFFFFE5A3),
        borderColor: Color(0xFFD98E04),
        sellCoins: 25,
      ),
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 5,
        name: 'کباب ترش رشتی',
        emoji: '🍖',
        bgColor: Color(0xFFFAD1D1),
        borderColor: Color(0xFFA8201A),
        sellCoins: 55,
      ),
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 6,
        name: 'کباب برگ مخصوص',
        emoji: '👑',
        bgColor: Color(0xFFFFE082),
        borderColor: Color(0xFFB7791F),
        sellCoins: 110,
      ),
      MergeItemDef(
        chain: ItemChain.kebab,
        level: 7,
        name: 'سینی سلطانی مَش‌رجب',
        emoji: '🏆',
        bgColor: Color(0xFFFFD54F),
        borderColor: Color(0xFF9C4221),
        sellCoins: 250,
      ),
    ],
    ItemChain.sides: [
      MergeItemDef(
        chain: ItemChain.sides,
        level: 0,
        name: 'سبد بازار رشت',
        emoji: '🧺',
        bgColor: Color(0xFFCDEEE0),
        borderColor: Color(0xFF1B6B4A),
        sellCoins: 0,
      ),
      MergeItemDef(
        chain: ItemChain.sides,
        level: 1,
        name: 'سبزی ریحون',
        emoji: '🌿',
        bgColor: Color(0xFFE3F7EC),
        borderColor: Color(0xFF40916C),
        sellCoins: 2,
      ),
      MergeItemDef(
        chain: ItemChain.sides,
        level: 2,
        name: 'گوجه کبابی',
        emoji: '🍅',
        bgColor: Color(0xFFFFE3DF),
        borderColor: Color(0xFFD64545),
        sellCoins: 5,
      ),
      MergeItemDef(
        chain: ItemChain.sides,
        level: 3,
        name: 'زیتون پرورده',
        emoji: '🫒',
        bgColor: Color(0xFFDCEFD8),
        borderColor: Color(0xFF386641),
        sellCoins: 12,
      ),
      MergeItemDef(
        chain: ItemChain.sides,
        level: 4,
        name: 'کته محلی',
        emoji: '🍚',
        bgColor: Color(0xFFFFF3D6),
        borderColor: Color(0xFFC68B2C),
        sellCoins: 25,
      ),
      MergeItemDef(
        chain: ItemChain.sides,
        level: 5,
        name: 'باقالی‌قاتوق',
        emoji: '🍲',
        bgColor: Color(0xFFD7F0D3),
        borderColor: Color(0xFF2D6A4F),
        sellCoins: 55,
      ),
      MergeItemDef(
        chain: ItemChain.sides,
        level: 6,
        name: 'سفره کامل گیلانی',
        emoji: '✨',
        bgColor: Color(0xFFFFE599),
        borderColor: Color(0xFF1B6B4A),
        sellCoins: 130,
      ),
    ],
    ItemChain.drinks: [
      MergeItemDef(
        chain: ItemChain.drinks,
        level: 0,
        name: 'یخچال سنتی',
        emoji: '🧊',
        bgColor: Color(0xFFD0ECFA),
        borderColor: Color(0xFF1D6FA5),
        sellCoins: 0,
      ),
      MergeItemDef(
        chain: ItemChain.drinks,
        level: 1,
        name: 'آب خنک',
        emoji: '💧',
        bgColor: Color(0xFFE6F5FD),
        borderColor: Color(0xFF4EA8DE),
        sellCoins: 2,
      ),
      MergeItemDef(
        chain: ItemChain.drinks,
        level: 2,
        name: 'دوغ محلی',
        emoji: '🥛',
        bgColor: Color(0xFFF2F8FC),
        borderColor: Color(0xFF457B9D),
        sellCoins: 5,
      ),
      MergeItemDef(
        chain: ItemChain.drinks,
        level: 3,
        name: 'شربت بهارنارنج',
        emoji: '🍊',
        bgColor: Color(0xFFFFECD1),
        borderColor: Color(0xFFE07A22),
        sellCoins: 14,
      ),
      MergeItemDef(
        chain: ItemChain.drinks,
        level: 4,
        name: 'پارچ دوغ نعنایی',
        emoji: '🏺',
        bgColor: Color(0xFFD8F3DC),
        borderColor: Color(0xFF2B9348),
        sellCoins: 30,
      ),
      MergeItemDef(
        chain: ItemChain.drinks,
        level: 5,
        name: 'سینی چای لاهیجان',
        emoji: '🫖',
        bgColor: Color(0xFFFDE2C4),
        borderColor: Color(0xFF9C4221),
        sellCoins: 70,
      ),
    ],
  };

  static MergeItemDef get(ItemChain chain, int level) {
    final list = chains[chain]!;
    final safeLevel = level.clamp(0, list.length - 1);
    return list[safeLevel];
  }

  static int maxLevel(ItemChain chain) => chains[chain]!.length - 1;
}

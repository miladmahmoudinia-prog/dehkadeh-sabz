import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/customer_order.dart';
import '../models/merge_item.dart';

class GameController extends ChangeNotifier {
  static const int rows = 7;
  static const int cols = 5;
  static const int boardSize = rows * cols;
  static const int maxEnergy = 100;
  static const int energyRegenSeconds = 25;
  static const String _storageKey = 'mashrajab_save_v1';

  final Random _rng = Random();
  Timer? _energyTimer;

  List<BoardItem?> board = List<BoardItem?>.filled(boardSize, null);
  List<CustomerOrder> orders = [];
  Set<String> discoveredKeys = {};

  int coins = 40;
  int energy = 100;
  int level = 1;
  int xp = 0;
  int ordersCompleted = 0;
  int secondsUntilNextEnergy = energyRegenSeconds;
  int? selectedIndex;
  int? lastMergedIndex;
  int mergeEffectTick = 0;
  int rewardTick = 0;
  String lastRewardText = '';
  int? pendingLevelUp;
  bool soundEnabled = true;

  String mashRajabQuote = 'خوش اومدی برار! بزن روی منقل تا کبابارو راه بندازیم!';

  int _idCounter = 1;

  static const List<String> _mergeQuotes = [
    'به به! چه بویی پیچید تو بازار رشت!',
    'ایول برار! دست‌پختت معرکه شده!',
    'آفرین! زغالا حسابی گُر گرفتن!',
    'این شد یه کارِ درجه‌یکِ مَش‌رجبی!',
    'ببین چه رنگ و لعابی گرفت!',
  ];

  static const List<String> _orderQuotes = [
    'نوش جون مشتری! سکه رو بگیر برار!',
    'به به! مشتری با لبخند رفت، دمت گرم!',
    'اینم از این سفارش! صف مشتری‌ها داره طولانی می‌شه!',
    'آفرین! آوازهٔ کبابی مَش‌رجب همهٔ گیلان رو گرفته!',
  ];

  static const List<(String, String)> _customers = [
    ('آقا صمد', '🧔🏻'),
    ('خاله ربابه', '👵🏻'),
    ('عمو فرهاد', '👨🏻‍🦱'),
    ('نرگس خانم', '👩🏻'),
    ('داش حامد', '🧑🏻'),
    ('مهندس راد', '👨🏻‍💼'),
  ];

  int get xpToNextLevel => level * 60;

  GameController() {
    _init();
  }

  String _itemKey(ItemChain chain, int itemLevel) => '${chain.index}_$itemLevel';

  bool isDiscovered(ItemChain chain, int itemLevel) =>
      discoveredKeys.contains(_itemKey(chain, itemLevel));

  void _markDiscovered(ItemChain chain, int itemLevel) {
    if (itemLevel <= 0) return;
    discoveredKeys.add(_itemKey(chain, itemLevel));
  }

  void _feedback({bool heavy = false, bool medium = false}) {
    if (!soundEnabled) return;
    if (heavy) {
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.click);
    } else if (medium) {
      HapticFeedback.mediumImpact();
      SystemSound.play(SystemSoundType.click);
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void toggleSound() {
    soundEnabled = !soundEnabled;
    _saveState();
    notifyListeners();
  }

  void clearPendingLevelUp() {
    pendingLevelUp = null;
    notifyListeners();
  }

  bool isItemNeededForOrders(BoardItem item) {
    if (item.isGenerator) return false;
    for (final order in orders) {
      for (final req in order.requirements) {
        if (req.chain == item.chain && req.level == item.level) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _init() async {
    final loaded = await _loadState();
    if (!loaded) {
      _setupInitialBoard();
    }
    // Ensure everything currently on board is marked discovered
    for (final item in board) {
      if (item != null && !item.isGenerator) {
        _markDiscovered(item.chain, item.level);
      }
    }
    _startEnergyTimer();
    notifyListeners();
  }

  void _setupInitialBoard() {
    board = List<BoardItem?>.filled(boardSize, null);
    discoveredKeys.clear();
    // Top row generators
    board[0] = _createItem(ItemChain.kebab, 0);
    board[2] = _createItem(ItemChain.sides, 0);
    board[4] = _createItem(ItemChain.drinks, 0);

    // Starter items so player can immediately merge!
    board[6] = _createItem(ItemChain.kebab, 1);
    board[7] = _createItem(ItemChain.kebab, 1);
    board[11] = _createItem(ItemChain.sides, 1);
    board[12] = _createItem(ItemChain.sides, 1);
    board[16] = _createItem(ItemChain.drinks, 1);

    for (final item in board) {
      if (item != null && !item.isGenerator) {
        _markDiscovered(item.chain, item.level);
      }
    }

    orders = [
      _generateOrder(easy: true),
      _generateOrder(easy: true),
      _generateOrder(easy: false),
    ];
  }

  BoardItem _createItem(ItemChain chain, int itemLevel) {
    _idCounter++;
    return BoardItem(
      id: 'item_${DateTime.now().microsecondsSinceEpoch}_$_idCounter',
      chain: chain,
      level: itemLevel,
    );
  }

  void _startEnergyTimer() {
    _energyTimer?.cancel();
    _energyTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (energy < maxEnergy) {
        secondsUntilNextEnergy--;
        if (secondsUntilNextEnergy <= 0) {
          energy = (energy + 1).clamp(0, maxEnergy);
          secondsUntilNextEnergy = energyRegenSeconds;
          _saveState();
        }
        notifyListeners();
      } else {
        secondsUntilNextEnergy = energyRegenSeconds;
      }
    });
  }

  void onCellTap(int index) {
    final item = board[index];
    if (item == null) {
      selectedIndex = null;
      notifyListeners();
      return;
    }

    if (item.isGenerator) {
      selectedIndex = index;
      _spawnFromGenerator(index, item.chain);
      return;
    }

    selectedIndex = index;
    _feedback();
    notifyListeners();
  }

  void _spawnFromGenerator(int generatorIndex, ItemChain chain) {
    if (energy <= 0) {
      mashRajabQuote = 'انرژی تموم شد برار! یه کم صبر کن یا از فروشگاه انرژی بگیر!';
      notifyListeners();
      return;
    }

    final emptyIdx = _findNearestEmptyCell(generatorIndex);
    if (emptyIdx == -1) {
      mashRajabQuote = 'تخته پر شده! دو تا آیتم شبیه هم رو بکش روی هم تا ادغام بشن!';
      notifyListeners();
      return;
    }

    energy--;
    final spawnLevel = (_rng.nextDouble() < 0.14 && level >= 2) ? 2 : 1;
    board[emptyIdx] = _createItem(chain, spawnLevel);
    _markDiscovered(chain, spawnLevel);
    lastMergedIndex = emptyIdx;
    mergeEffectTick++;
    _feedback();
    _saveState();
    notifyListeners();
  }

  int _findNearestEmptyCell(int origin) {
    final originRow = origin ~/ cols;
    final originCol = origin % cols;
    int bestIndex = -1;
    int bestDist = 9999;

    for (int i = 0; i < boardSize; i++) {
      if (board[i] != null) continue;
      final r = i ~/ cols;
      final c = i % cols;
      final dist = (r - originRow).abs() + (c - originCol).abs();
      if (dist < bestDist) {
        bestDist = dist;
        bestIndex = i;
      }
    }
    return bestIndex;
  }

  bool canMerge(int fromIndex, int toIndex) {
    if (fromIndex == toIndex) return false;
    final a = board[fromIndex];
    final b = board[toIndex];
    if (a == null || b == null) return false;
    if (a.isGenerator || b.isGenerator) return false;
    return a.chain == b.chain && a.level == b.level && a.canUpgrade;
  }

  void moveOrMerge(int fromIndex, int toIndex) {
    if (fromIndex == toIndex) return;
    final fromItem = board[fromIndex];
    if (fromItem == null) return;

    final toItem = board[toIndex];

    if (toItem == null) {
      board[toIndex] = fromItem;
      board[fromIndex] = null;
      selectedIndex = toIndex;
      lastMergedIndex = null;
      _feedback();
    } else if (canMerge(fromIndex, toIndex)) {
      final nextLevel = fromItem.level + 1;
      final isNewDiscovery = !isDiscovered(fromItem.chain, nextLevel);
      board[toIndex] = _createItem(fromItem.chain, nextLevel);
      board[fromIndex] = null;
      _markDiscovered(fromItem.chain, nextLevel);
      selectedIndex = toIndex;
      lastMergedIndex = toIndex;
      mergeEffectTick++;
      _addXp(nextLevel * 4);
      _feedback(medium: true);
      if (isNewDiscovery) {
        final newDef = ItemCatalog.get(fromItem.chain, nextLevel);
        mashRajabQuote = 'کشف جدید! «${newDef.name}» به کتابچه اضافه شد! ✨';
        lastRewardText = 'کشف جدید: ${newDef.emoji} ${newDef.name}';
        rewardTick++;
      } else {
        mashRajabQuote = _mergeQuotes[_rng.nextInt(_mergeQuotes.length)];
      }
    } else {
      // Swap items
      board[toIndex] = fromItem;
      board[fromIndex] = toItem;
      selectedIndex = toIndex;
      lastMergedIndex = null;
      _feedback();
    }

    _saveState();
    notifyListeners();
  }

  void sellSelectedItem() {
    final idx = selectedIndex;
    if (idx == null) return;
    final item = board[idx];
    if (item == null || item.isGenerator) return;

    final value = item.def.sellCoins;
    coins += value;
    board[idx] = null;
    selectedIndex = null;
    mashRajabQuote = '${item.def.name} رو فروختی و $value سکه گرفتی!';
    lastRewardText = '+$value 🪙';
    rewardTick++;
    _feedback(medium: true);
    _saveState();
    notifyListeners();
  }

  bool canFulfillOrder(CustomerOrder order) {
    final availableCounts = <String, int>{};
    for (final item in board) {
      if (item == null || item.isGenerator) continue;
      final key = '${item.chain.index}_${item.level}';
      availableCounts[key] = (availableCounts[key] ?? 0) + 1;
    }

    final neededCounts = <String, int>{};
    for (final req in order.requirements) {
      final key = '${req.chain.index}_${req.level}';
      neededCounts[key] = (neededCounts[key] ?? 0) + 1;
    }

    for (final entry in neededCounts.entries) {
      if ((availableCounts[entry.key] ?? 0) < entry.value) {
        return false;
      }
    }
    return true;
  }

  void fulfillOrder(CustomerOrder order) {
    if (!canFulfillOrder(order)) return;

    for (final req in order.requirements) {
      final idx = board.indexWhere(
        (item) =>
            item != null &&
            !item.isGenerator &&
            item.chain == req.chain &&
            item.level == req.level,
      );
      if (idx != -1) {
        board[idx] = null;
        if (selectedIndex == idx) selectedIndex = null;
      }
    }

    coins += order.rewardCoins;
    ordersCompleted++;
    _addXp(order.rewardXp);
    mashRajabQuote = _orderQuotes[_rng.nextInt(_orderQuotes.length)];
    lastRewardText = '+${order.rewardCoins} 🪙   +${order.rewardXp} ⭐';
    rewardTick++;
    _feedback(heavy: true);

    final orderIndex = orders.indexWhere((o) => o.id == order.id);
    if (orderIndex != -1) {
      orders[orderIndex] = _generateOrder(easy: ordersCompleted < 3);
    }

    _saveState();
    notifyListeners();
  }

  void _addXp(int amount) {
    xp += amount;
    while (xp >= xpToNextLevel) {
      xp -= xpToNextLevel;
      level++;
      energy = maxEnergy;
      coins += 25;
      pendingLevelUp = level;
      mashRajabQuote = 'تبریک! رفتی سطح $level! انرژی پر شد و ۲۵ سکه جایزه گرفتی!';
    }
  }

  bool buyEnergyPack() {
    if (coins < 20 || energy >= maxEnergy) return false;
    coins -= 20;
    energy = (energy + 50).clamp(0, maxEnergy);
    mashRajabQuote = '۵۰ تا انرژی تازه گرفتی! بزن بریم پای منقل!';
    lastRewardText = '+50 ⚡';
    rewardTick++;
    _feedback(medium: true);
    _saveState();
    notifyListeners();
    return true;
  }

  bool buyFullEnergyPack() {
    if (coins < 35 || energy >= maxEnergy) return false;
    coins -= 35;
    energy = maxEnergy;
    mashRajabQuote = 'انرژی فولِ فول شد برار! بازار رشت منتظر کباباته!';
    lastRewardText = 'انرژی پُر شد ⚡';
    rewardTick++;
    _feedback(heavy: true);
    _saveState();
    notifyListeners();
    return true;
  }

  bool refreshOrders() {
    if (coins < 10) return false;
    coins -= 10;
    orders = [
      _generateOrder(easy: ordersCompleted < 3),
      _generateOrder(easy: false),
      _generateOrder(easy: false),
    ];
    mashRajabQuote = 'مشتری‌های جدید اومدن! ببین چی سفارش دادن!';
    _feedback(medium: true);
    _saveState();
    notifyListeners();
    return true;
  }

  CustomerOrder _generateOrder({required bool easy}) {
    final customer = _customers[_rng.nextInt(_customers.length)];
    final reqCount = easy ? 1 : (_rng.nextBool() ? 2 : 1);
    final reqs = <OrderRequirement>[];
    int totalCoins = 0;
    int totalXp = 0;

    for (int i = 0; i < reqCount; i++) {
      final chain = ItemChain.values[_rng.nextInt(ItemChain.values.length)];
      final maxChainLvl = ItemCatalog.maxLevel(chain);
      final maxAllowed = (easy ? 3 : (level + 2)).clamp(2, maxChainLvl);
      final minAllowed = easy ? 2 : 2;
      final reqLevel = minAllowed + _rng.nextInt(maxAllowed - minAllowed + 1);

      final req = OrderRequirement(chain: chain, level: reqLevel);
      reqs.add(req);
      totalCoins += req.def.sellCoins * 2 + 8;
      totalXp += reqLevel * 8;
    }

    _idCounter++;
    return CustomerOrder(
      id: 'ord_${DateTime.now().microsecondsSinceEpoch}_$_idCounter',
      customerName: customer.$1,
      customerEmoji: customer.$2,
      requirements: reqs,
      rewardCoins: totalCoins,
      rewardXp: totalXp,
    );
  }

  Future<void> resetGame() async {
    coins = 40;
    energy = 100;
    level = 1;
    xp = 0;
    ordersCompleted = 0;
    selectedIndex = null;
    lastMergedIndex = null;
    pendingLevelUp = null;
    mashRajabQuote = 'دوباره شروع کردیم برار! بزن روی منقل!';
    _setupInitialBoard();
    await _saveState();
    notifyListeners();
  }

  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'coins': coins,
        'energy': energy,
        'level': level,
        'xp': xp,
        'ordersCompleted': ordersCompleted,
        'soundEnabled': soundEnabled,
        'discovered': discoveredKeys.toList(),
        'board': board.map((e) => e?.toJson()).toList(),
        'orders': orders.map((e) => e.toJson()).toList(),
      };
      await prefs.setString(_storageKey, jsonEncode(data));
    } catch (_) {
      // Ignore storage errors silently
    }
  }

  Future<bool> _loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return false;

      final data = jsonDecode(raw) as Map<String, dynamic>;
      coins = (data['coins'] as int?) ?? 40;
      energy = (data['energy'] as int?) ?? 100;
      level = (data['level'] as int?) ?? 1;
      xp = (data['xp'] as int?) ?? 0;
      ordersCompleted = (data['ordersCompleted'] as int?) ?? 0;
      soundEnabled = (data['soundEnabled'] as bool?) ?? true;

      final rawDiscovered = data['discovered'] as List<dynamic>?;
      if (rawDiscovered != null) {
        discoveredKeys = rawDiscovered.map((e) => e.toString()).toSet();
      }

      final rawBoard = data['board'] as List<dynamic>?;
      if (rawBoard != null && rawBoard.length == boardSize) {
        board = rawBoard
            .map((e) => e == null
                ? null
                : BoardItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        return false;
      }

      final rawOrders = data['orders'] as List<dynamic>?;
      if (rawOrders != null && rawOrders.isNotEmpty) {
        orders = rawOrders
            .map((e) => CustomerOrder.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        orders = [_generateOrder(easy: true), _generateOrder(easy: false)];
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _energyTimer?.cancel();
    super.dispose();
  }
}
